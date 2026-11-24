import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_iconly_plus/flutter_iconly_plus.dart';
import 'package:dhabayih_lmamlaka/core/di/injection.dart';
import 'package:dhabayih_lmamlaka/core/routes/routes.dart';
import 'package:dhabayih_lmamlaka/core/theme/colors.dart';
import 'package:dhabayih_lmamlaka/features/admin/domain/entities/admin_entities.dart';
import 'package:dhabayih_lmamlaka/features/admin/domain/repositories/admin_repository.dart';

/// Full-screen notifications page for customers (replaces legacy bottom sheet).
class UserNotificationsSheet extends StatefulWidget {
  const UserNotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => const UserNotificationsSheet(),
      ),
    );
  }

  @override
  State<UserNotificationsSheet> createState() => _UserNotificationsSheetState();
}

class _UserNotificationsSheetState extends State<UserNotificationsSheet> {
  final AdminRepository _repository = getIt<AdminRepository>();
  List<AdminNotificationEntity> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _activeFilter = 'all'; // all, order, offer

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _repository.getNotifications();
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.error.message;
        });
      },
      (notifications) {
        setState(() {
          _isLoading = false;
          _notifications = notifications;
        });
      },
    );
  }

  Future<void> _markAllRead() async {
    await _repository.markNotificationsRead(markAll: true);
    if (!mounted) return;
    setState(() {
      _notifications = _notifications
          .map(
            (n) => AdminNotificationEntity(
              id: n.id,
              title: n.title,
              body: n.body,
              imageUrl: n.imageUrl,
              notificationType: n.notificationType,
              priority: n.priority,
              deepLink: n.deepLink,
              status: n.status,
              sentAt: n.sentAt,
              readAt: n.readAt ?? DateTime.now().toIso8601String(),
              orderId: n.orderId,
            ),
          )
          .toList();
    });
  }

  Future<void> _markSingleRead(AdminNotificationEntity item) async {
    if (item.readAt != null) return;
    setState(() {
      _notifications = _notifications
          .map(
            (n) => n.id == item.id
                ? AdminNotificationEntity(
                    id: n.id,
                    title: n.title,
                    body: n.body,
                    imageUrl: n.imageUrl,
                    notificationType: n.notificationType,
                    priority: n.priority,
                    deepLink: n.deepLink,
                    status: n.status,
                    sentAt: n.sentAt,
                    readAt: DateTime.now().toIso8601String(),
                    orderId: n.orderId,
                  )
                : n,
          )
          .toList();
    });
    try {
      await _repository.markNotificationsRead(id: item.id);
    } catch (_) {}
  }

  bool _isOrderItem(AdminNotificationEntity n) =>
      n.notificationType == 'order' || n.orderId != null;

  bool _isOfferItem(AdminNotificationEntity n) =>
      n.notificationType == 'offer' ||
      n.notificationType == 'promo' ||
      n.notificationType == 'discount';

  int get _unreadCount =>
      _notifications.where((n) => n.readAt == null).length;

  List<AdminNotificationEntity> get _filteredNotifications {
    if (_activeFilter == 'order') {
      return _notifications.where(_isOrderItem).toList();
    }
    if (_activeFilter == 'offer') {
      return _notifications.where(_isOfferItem).toList();
    }
    return _notifications;
  }

  String _formatTimestamp(String? raw, bool isAr) {
    if (raw == null || raw.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;

    final local = parsed.isUtc ? parsed.toLocal() : parsed;
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inMinutes >= 0 && diff.inMinutes < 1) {
      return isAr ? 'الآن' : 'Just now';
    }
    if (diff.inMinutes >= 1 && diff.inMinutes < 60) {
      return isAr
          ? 'منذ ${diff.inMinutes} دقيقة'
          : '${diff.inMinutes}m ago';
    }
    if (diff.inHours >= 1 && diff.inHours < 24 && local.day == now.day) {
      return isAr
          ? 'منذ ${diff.inHours} ساعة'
          : '${diff.inHours}h ago';
    }

    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = isAr
        ? (local.hour < 12 ? 'ص' : 'م')
        : (local.hour < 12 ? 'AM' : 'PM');
    final timeStr = '$hour12:$minute $period';

    final yesterday = now.subtract(const Duration(days: 1));
    if (local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day) {
      return isAr ? 'أمس · $timeStr' : 'Yesterday · $timeStr';
    }

    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d/$m/${local.year} · $timeStr';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final unread = _unreadCount;
    final orderCount = _notifications.where(_isOrderItem).length;
    final offerCount = _notifications.where(_isOfferItem).length;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isAr ? 'الإشعارات' : 'Notifications',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 19,
                color: cs.onSurface,
              ),
            ),
            if (unread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (unread > 0)
            TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all_rounded, size: 16),
              label: Text(
                isAr ? 'قراءة الكل' : 'Mark all',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(
                bottom: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    isAr ? 'الكل' : 'All',
                    'all',
                    _notifications.length,
                    isDark,
                    cs,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    isAr ? 'الطلبات' : 'Orders',
                    'order',
                    orderCount,
                    isDark,
                    cs,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    isAr ? 'العروض والخصومات' : 'Offers',
                    'offer',
                    offerCount,
                    isDark,
                    cs,
                  ),
                ],
              ),
            ),
          ),

          // Body
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _errorMessage != null
                    ? _buildErrorState(isAr)
                    : _filteredNotifications.isEmpty
                        ? _buildEmptyState(isDark, isAr, cs)
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: _fetchNotifications,
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                              itemCount: _filteredNotifications.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _filteredNotifications[index];
                                return _buildNotificationCard(
                                  context,
                                  item,
                                  isDark,
                                  isAr,
                                  cs,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    int count,
    bool isDark,
    ColorScheme cs,
  ) {
    final isSelected = _activeFilter == value;
    return InkWell(
      onTap: () => setState(() => _activeFilter = value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : cs.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : cs.onSurface,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.22)
                      : cs.onSurface.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    AdminNotificationEntity item,
    bool isDark,
    bool isAr,
    ColorScheme cs,
  ) {
    final isUnread = item.readAt == null;
    final isOrder = _isOrderItem(item);
    final isOffer = _isOfferItem(item);

    IconData iconData = IconlyBold.notification;
    Color iconColor = AppColors.primary;
    if (isOrder) {
      iconData = IconlyBold.bag;
      iconColor = const Color(0xFF2563EB);
    } else if (isOffer) {
      iconData = IconlyBold.discount;
      iconColor = const Color(0xFFD97706);
    }

    final formattedTime = _formatTimestamp(item.sentAt, isAr);
    final hasImage = item.imageUrl != null && item.imageUrl!.trim().isNotEmpty;

    return Material(
      color: isUnread
          ? (isDark
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.primary.withValues(alpha: 0.045))
          : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          _markSingleRead(item);
          _showRichNotificationDetail(context, item, isAr, cs, formattedTime);
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : cs.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: (isOrder || isOffer)
                        ? Icon(iconData, color: iconColor, size: 21)
                        : Image.asset(
                            'assets/images/app_logo.webp',
                            width: 34,
                            height: 34,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                Icon(iconData, color: iconColor, size: 21),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: isUnread
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 14,
                                  color: cs.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.priority == 'urgent' ||
                                item.priority == 'high') ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.priority == 'urgent'
                                      ? (isAr ? 'عاجل' : 'Urgent')
                                      : (isAr ? 'مهم' : 'Important'),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.body,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onSurfaceVariant,
                            height: 1.45,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (formattedTime.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: cs.onSurfaceVariant.withValues(alpha: 0.65),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formattedTime,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (hasImage) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      item.imageUrl!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showRichNotificationDetail(
    BuildContext context,
    AdminNotificationEntity item,
    bool isAr,
    ColorScheme cs,
    String formattedTime,
  ) {
    final hasImage = item.imageUrl != null && item.imageUrl!.trim().isNotEmpty;
    final hasDeepLink = item.deepLink != null && item.deepLink!.trim().isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/app_logo.webp',
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        IconlyBold.notification,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        if (formattedTime.isNotEmpty)
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
              if (hasImage) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    item.imageUrl!.trim(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                item.body,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: cs.onSurface,
                ),
              ),
              if (item.orderId != null || hasDeepLink) ...[
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    Navigator.of(context).pop();
                    if (item.orderId != null) {
                      context.push(Routes.orderDetails, extra: item.orderId);
                    } else if (hasDeepLink) {
                      final dl = item.deepLink!.trim();
                      if (dl.startsWith('/')) {
                        context.push(dl);
                      }
                    }
                  },
                  child: Text(
                    item.orderId != null
                        ? (isAr ? 'عرض تفاصيل الطلب' : 'View Order Details')
                        : (isAr ? 'عرض التفاصيل' : 'Open'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, bool isAr, ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                IconlyLight.notification,
                size: 46,
                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isAr ? 'لا توجد إشعارات حالياً' : 'No notifications yet',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAr
                  ? 'سنخبرك فور وصول أي تحديث جديد لطلباتك وعروض ذبائح المملكة الحصرية'
                  : 'We will notify you when your orders or exclusive offers update',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isAr) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 44),
            const SizedBox(height: 12),
            Text(
              _errorMessage ??
                  (isAr ? 'تعذر تحميل الإشعارات' : 'Failed to load notifications'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _fetchNotifications,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
