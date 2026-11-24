import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String notificationSoundName = 'notification_sound';
  static const String iosNotificationSoundFile = 'notification_sound.caf';

  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel_v3', // id (bumped to v3 to force custom notification_sound.mp3 on Android)
    'High Importance Notifications', // name
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.high,
    playSound: true,
    sound: RawResourceAndroidNotificationSound(notificationSoundName),
  );

  static const AndroidNotificationChannel adminOrderChannel = AndroidNotificationChannel(
    'admin_orders_channel_v3', // id (bumped to v3 to force custom sound on Android)
    'طلبات الأدمن الفورية (Admin Orders)', // name
    description: 'قناة تنبيهات الطلبات الجديدة وتحديثاتها لإدارة المتجر',
    importance: Importance.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound(notificationSoundName),
    enableVibration: true,
  );

  // Broadcast stream for in-app live order alerts
  final StreamController<Map<String, dynamic>> _adminOrderAlertController =
      StreamController<Map<String, dynamic>>.broadcast();

  // Recent notification dedup cache (key -> timestamp) to prevent duplicate popups
  final Map<String, DateTime> _recentNotificationKeys = {};

  Stream<Map<String, dynamic>> get adminOrderAlertStream =>
      _adminOrderAlertController.stream;

  void emitAdminOrderAlert(Map<String, dynamic> data) {
    if (!_adminOrderAlertController.isClosed) {
      _adminOrderAlertController.add(data);
    }
  }

  Future<void> init() async {
    // Android initialization (monochrome transparent status-bar icon)
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@drawable/ic_stat_notification');

    // iOS initialization
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle foreground notification tap here
      },
    );

    // Create standard & admin channels on the device
    final androidImpl = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    // Delete legacy v1/v2 channels so Android uses fresh v3 channels with custom sound
    await androidImpl?.deleteNotificationChannel(channelId: 'high_importance_channel');
    await androidImpl?.deleteNotificationChannel(channelId: 'high_importance_channel_v2');
    await androidImpl?.deleteNotificationChannel(channelId: 'admin_orders_channel');
    await androidImpl?.deleteNotificationChannel(channelId: 'admin_orders_channel_v2');
    await androidImpl?.createNotificationChannel(channel);
    await androidImpl?.createNotificationChannel(adminOrderChannel);

    // Update iOS foreground notification presentation options
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  /// Subscribe admin device to order notifications
  Future<void> subscribeToAdminTopics() async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic('admin_orders');
      await FirebaseMessaging.instance.subscribeToTopic('orders');
      await FirebaseMessaging.instance.subscribeToTopic('all');
    } catch (_) {}
  }

  Future<String?> _downloadAndSaveFile(String url, String fileName) async {
    try {
      final Directory tempDir = Directory.systemTemp;
      final String filePath = '${tempDir.path}/$fileName';
      final response = await Dio().get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final File file = File(filePath);
      await file.writeAsBytes(response.data);
      return filePath;
    } catch (_) {
      return null;
    }
  }

  Future<void> showNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    // Check if this message is an admin order alert
    final bool isAdminOrder = message.data['type'] == 'new_order' ||
        message.data['type'] == 'order_status' ||
        message.from?.contains('admin_orders') == true;

    if (isAdminOrder) {
      emitAdminOrderAlert({
        'title': notification?.title ?? 'طلب جديد وارد! 🥩',
        'body': notification?.body ?? 'وصل طلب جديد في انتظار المراجعة والتجهيز.',
        'order_id': message.data['order_id'],
        'data': message.data,
      });
    }

    if (notification != null) {
      // Deduplicate identical notifications arriving within 10 seconds
      final String dedupKey = (message.data['notification_id']?.toString().isNotEmpty == true)
          ? 'id:${message.data['notification_id']}'
          : (message.messageId?.isNotEmpty == true
              ? 'mid:${message.messageId}'
              : 'tb:${notification.title}|${notification.body}');
      final DateTime now = DateTime.now();
      _recentNotificationKeys.removeWhere(
        (_, ts) => now.difference(ts).inSeconds > 15,
      );
      if (_recentNotificationKeys.containsKey(dedupKey)) {
        return;
      }
      _recentNotificationKeys[dedupKey] = now;

      String? bigPicturePath;
      String? customIconPath;
      BigPictureStyleInformation? bigPictureStyleInformation;

      // Extract Big Picture URL and optional Small Logo/Thumbnail URL
      final String? imageUrl = android?.imageUrl ??
          (message.data['image_url']?.toString()) ??
          (message.data['image']?.toString());
      final String? iconUrl = message.data['icon_url']?.toString();

      if (iconUrl != null && iconUrl.isNotEmpty) {
        customIconPath = await _downloadAndSaveFile(
          iconUrl,
          'notif_icon_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      // Use real PNG app logo (ic_notification_logo) so Android 8+ BitmapFactory always decodes it
      final AndroidBitmap<Object> largeIconBitmap = customIconPath != null
          ? FilePathAndroidBitmap(customIconPath)
          : const DrawableResourceAndroidBitmap('ic_notification_logo');

      if (imageUrl != null && imageUrl.isNotEmpty) {
        bigPicturePath = await _downloadAndSaveFile(
          imageUrl,
          'notif_big_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        if (bigPicturePath != null) {
          bigPictureStyleInformation = BigPictureStyleInformation(
            FilePathAndroidBitmap(bigPicturePath),
            largeIcon: largeIconBitmap,
            hideExpandedLargeIcon: false,
            contentTitle: notification.title,
            summaryText: notification.body,
          );
        }
      }

      // Parse actions from data payload if available
      List<AndroidNotificationAction>? actions;
      final actionLabel = message.data['action_label']?.toString();
      if (actionLabel != null && actionLabel.trim().isNotEmpty) {
        actions = [
          AndroidNotificationAction(
            message.data['deep_link']?.toString() ?? 'open',
            actionLabel.trim(),
            showsUserInterface: true,
          ),
        ];
      } else if (message.data.containsKey('action')) {
        actions = [
          AndroidNotificationAction(
            message.data['action'] as String,
            'عرض',
            showsUserInterface: true,
          ),
        ];
      }

      final currentChannel = isAdminOrder ? adminOrderChannel : channel;
      final int stableId =
          int.tryParse(message.data['notification_id']?.toString() ?? '') ??
              notification.hashCode;

      flutterLocalNotificationsPlugin.show(
        id: stableId,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            currentChannel.id,
            currentChannel.name,
            channelDescription: currentChannel.description,
            icon: '@drawable/ic_stat_notification',
            largeIcon: largeIconBitmap,
            color: const Color(0xFFB23B32), // Dhabayih Lmamlaka Brand Red
            styleInformation: bigPictureStyleInformation ??
                BigTextStyleInformation(
                  notification.body ?? '',
                  contentTitle: notification.title,
                ),
            actions: actions,
            importance: currentChannel.importance,
            priority: Priority.max,
            enableVibration: true,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound(notificationSoundName),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: iosNotificationSoundFile,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }

  /// Manually trigger a simulated local admin order notification for testing / instant feedback
  Future<void> triggerSimulatedAdminOrder({
    String orderNumber = 'ORD-2026-9999',
    double total = 1850.0,
    String customerName = 'عميل جديد (تجريبي)',
    String? title,
    String? body,
  }) async {
    final effectiveTitle = title ?? '🔔 طلب جديد وارد: $orderNumber';
    final effectiveBody =
        body ?? 'قام العميل ($customerName) بطلب جديد بقيمة $total ر.س';

    emitAdminOrderAlert({
      'title': effectiveTitle,
      'body': effectiveBody,
      'order_number': orderNumber,
      'total': total,
      'customer_name': customerName,
    });

    flutterLocalNotificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: effectiveTitle,
      body: effectiveBody,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          adminOrderChannel.id,
          adminOrderChannel.name,
          channelDescription: adminOrderChannel.description,
          icon: '@drawable/ic_stat_notification',
          largeIcon: const DrawableResourceAndroidBitmap('ic_notification_logo'),
          color: const Color(0xFFB23B32), // Dhabayih Lmamlaka Brand Red
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          sound: const RawResourceAndroidNotificationSound(notificationSoundName),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: iosNotificationSoundFile,
        ),
      ),
    );
  }
}

