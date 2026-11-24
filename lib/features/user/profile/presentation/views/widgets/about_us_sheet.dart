import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhabayih_lmamlaka/core/api/server_strings.dart';
import 'package:dhabayih_lmamlaka/core/di/injection.dart';
import 'package:dhabayih_lmamlaka/core/utils/whatsapp_helper.dart';

class _AboutServiceEntry {
  final String iconKey;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;

  const _AboutServiceEntry({
    required this.iconKey,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
  });
}

class _AboutUsContent {
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final String descriptionAr;
  final String descriptionEn;
  final List<_AboutServiceEntry> services;

  const _AboutUsContent({
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.services,
  });

  static const _AboutUsContent defaults = _AboutUsContent(
    titleAr: 'عن ذبائح المملكة',
    titleEn: 'About Dhabayih Al-Mamlaka',
    subtitleAr: 'أصالة الذبيحة السعودية بأعلى معايير الجودة',
    subtitleEn: 'Authentic Saudi livestock with premium quality standards',
    descriptionAr:
        'شركة ذبائح المملكة متخصصة في توفير أجود أنواع الذبائح البلدية الطازجة (النعيمي، الحري، النجدي، العارضي، الحاشي، والعجل البلدي) بالإضافة إلى قسم المشاوي واللحوم الطازجة، تحت إشراف أطباء بيطريين مختصين وبأعلى معايير الذبح الشرعي والنظافة.',
    descriptionEn:
        'Dhabayih Al-Mamlaka specializes in providing the finest fresh local livestock (Naimi, Harri, Najdi, Ardi, Camel, and Veal) as well as premium marinated BBQ and fresh cuts, under veterinary supervision and strict Sharia slaughter standards.',
    services: [
      _AboutServiceEntry(
        iconKey: 'verified',
        titleAr: 'ذبح شرعي يومي بإشراف بيطري',
        titleEn: 'Daily Sharia Slaughter & Veterinary Inspection',
        subtitleAr: 'اختيار دقيق لأفضل المواشي البلدية يومياً.',
        subtitleEn: 'Carefully selected local livestock inspected daily.',
      ),
      _AboutServiceEntry(
        iconKey: 'cut',
        titleAr: 'تقطيع وتفصيل حسب طلبك',
        titleEn: 'Custom Professional Cutting',
        subtitleAr: 'تفصيل ثلاجة، مفطح، أرباع، كبسة، مندي، وشواء.',
        subtitleEn: 'Fridge cuts, Mufattah, quarters, Kabsa, Mandi, and BBQ.',
      ),
      _AboutServiceEntry(
        iconKey: 'packaging',
        titleAr: 'تغليف فاخر وسحب هواء (فاكيوم)',
        titleEn: 'Luxury Vacuum Packaging',
        subtitleAr: 'تغليف صحي يحفظ الطراوة والجودة لأطول فترة.',
        subtitleEn: 'Hygienic vacuum-sealed packaging preserving freshness.',
      ),
      _AboutServiceEntry(
        iconKey: 'delivery',
        titleAr: 'توصيل مبرد سريع لباب منزلك',
        titleEn: 'Fast Refrigerated Delivery',
        subtitleAr: 'أسطول سيارات مبردة أو استلام مباشر من الفروع.',
        subtitleEn: 'Refrigerated fleet delivery or direct branch pickup.',
      ),
    ],
  );
}

class AboutUsSheet {
  static Future<void> show(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _AboutUsSheetBody(),
    );
  }
}

class _AboutUsSheetBody extends StatefulWidget {
  const _AboutUsSheetBody();

  @override
  State<_AboutUsSheetBody> createState() => _AboutUsSheetBodyState();
}

class _AboutUsSheetBodyState extends State<_AboutUsSheetBody> {
  static _AboutUsContent? _cachedContent;
  _AboutUsContent _content = _cachedContent ?? _AboutUsContent.defaults;

  @override
  void initState() {
    super.initState();
    _loadAboutContent();
  }

  Future<void> _loadAboutContent() async {
    try {
      if (!getIt.isRegistered<Dio>()) return;
      final response = await getIt<Dio>().get(ServerStrings.publicSettings);
      final dynamic raw = response.data['data'] ?? response.data;
      if (raw is! Map) return;
      final dynamic rawAbout = raw['about_us'];
      if (rawAbout is! Map) return;

      final List<_AboutServiceEntry> parsedServices = [];
      if (rawAbout['services'] is List) {
        for (final item in (rawAbout['services'] as List)) {
          if (item is Map) {
            final tAr = (item['title_ar'] ?? '').toString().trim();
            final tEn = (item['title_en'] ?? '').toString().trim();
            if (tAr.isEmpty && tEn.isEmpty) continue;
            parsedServices.add(
              _AboutServiceEntry(
                iconKey: (item['icon'] ?? 'verified').toString().trim(),
                titleAr: tAr,
                titleEn: tEn.isEmpty ? tAr : tEn,
                subtitleAr: (item['subtitle_ar'] ?? '').toString().trim(),
                subtitleEn: (item['subtitle_en'] ?? '').toString().trim(),
              ),
            );
          }
        }
      }

      final updated = _AboutUsContent(
        titleAr: (rawAbout['title_ar'] ?? _AboutUsContent.defaults.titleAr).toString(),
        titleEn: (rawAbout['title_en'] ?? _AboutUsContent.defaults.titleEn).toString(),
        subtitleAr: (rawAbout['subtitle_ar'] ?? _AboutUsContent.defaults.subtitleAr).toString(),
        subtitleEn: (rawAbout['subtitle_en'] ?? _AboutUsContent.defaults.subtitleEn).toString(),
        descriptionAr: (rawAbout['description_ar'] ?? _AboutUsContent.defaults.descriptionAr).toString(),
        descriptionEn: (rawAbout['description_en'] ?? _AboutUsContent.defaults.descriptionEn).toString(),
        services: parsedServices.isNotEmpty ? parsedServices : _AboutUsContent.defaults.services,
      );

      _cachedContent = updated;
      if (mounted) {
        setState(() => _content = updated);
      }
    } catch (_) {
      // Fallback to cached/default content silently
    }
  }

  IconData _resolveIcon(String key) {
    switch (key) {
      case 'cut':
        return Icons.content_cut_rounded;
      case 'packaging':
        return Icons.inventory_2_outlined;
      case 'delivery':
        return Icons.local_shipping_outlined;
      case 'shield':
        return Icons.shield_outlined;
      case 'star':
        return Icons.star_outline_rounded;
      case 'award':
        return Icons.workspace_premium_outlined;
      case 'clock':
        return Icons.schedule_rounded;
      case 'verified':
      default:
        return Icons.verified_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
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
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.storefront_rounded, color: cs.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? _content.titleAr : _content.titleEn,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          isAr ? _content.subtitleAr : _content.subtitleEn,
                          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
                ),
                child: Text(
                  isAr ? _content.descriptionAr : _content.descriptionEn,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isAr ? 'خدماتنا المميزة' : 'Our Services',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ..._content.services.map(
                (srv) => _serviceItem(
                  context,
                  icon: _resolveIcon(srv.iconKey),
                  title: isAr ? srv.titleAr : srv.titleEn,
                  subtitle: isAr ? srv.subtitleAr : srv.subtitleEn,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isAr ? 'تابعنا على منصات التواصل' : 'Follow Us on Social Media',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const SocialMediaRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialPlatformEntry {
  final String key;
  final String label;
  final String url;
  final bool enabled;

  const _SocialPlatformEntry({
    required this.key,
    required this.label,
    required this.url,
    required this.enabled,
  });
}

class SocialMediaRow extends StatefulWidget {
  const SocialMediaRow({super.key});

  @override
  State<SocialMediaRow> createState() => _SocialMediaRowState();
}

class _SocialMediaRowState extends State<SocialMediaRow> {
  static List<_SocialPlatformEntry>? _cachedEntries;
  static bool _cachedWhatsappEnabled = true;

  List<_SocialPlatformEntry> _entries = _cachedEntries ?? _defaultEntries();
  bool _whatsappEnabled = _cachedWhatsappEnabled;

  static List<_SocialPlatformEntry> _defaultEntries() => const [
        _SocialPlatformEntry(
          key: 'instagram',
          label: 'Instagram',
          url: 'https://instagram.com/zbayhalmmlkh',
          enabled: true,
        ),
        _SocialPlatformEntry(
          key: 'snapchat',
          label: 'Snapchat',
          url: 'https://snapchat.com/add/zbayhalmmlkh',
          enabled: true,
        ),
        _SocialPlatformEntry(
          key: 'tiktok',
          label: 'TikTok',
          url: 'https://tiktok.com/@zbayhalmmlkh',
          enabled: true,
        ),
        _SocialPlatformEntry(
          key: 'x',
          label: 'X',
          url: 'https://x.com/zbayhalmmlkh',
          enabled: true,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _loadSocialSettings();
  }

  Future<void> _loadSocialSettings() async {
    try {
      if (!getIt.isRegistered<Dio>()) return;
      final response = await getIt<Dio>().get(ServerStrings.publicSettings);
      final dynamic raw = response.data['data'] ?? response.data;
      if (raw is! Map) return;

      final waEnabled = raw['whatsapp'] is Map
          ? (raw['whatsapp']['enabled'] as bool? ?? true)
          : true;

      final rawSocial = raw['social_links'];
      final parsed = <_SocialPlatformEntry>[];
      if (rawSocial is Map) {
        const order = [
          ('instagram', 'Instagram'),
          ('snapchat', 'Snapchat'),
          ('tiktok', 'TikTok'),
          ('x', 'X'),
          ('facebook', 'Facebook'),
          ('website', 'Website'),
        ];
        for (final (key, label) in order) {
          final item = rawSocial[key];
          if (item is Map) {
            final enabled = item['enabled'] == true;
            final url = (item['url'] ?? '').toString().trim();
            if (enabled && url.isNotEmpty) {
              parsed.add(
                _SocialPlatformEntry(
                  key: key,
                  label: label,
                  url: url,
                  enabled: true,
                ),
              );
            }
          }
        }
      }

      _cachedWhatsappEnabled = waEnabled;
      if (rawSocial is Map) {
        _cachedEntries = parsed;
      }

      if (mounted) {
        setState(() {
          _whatsappEnabled = waEnabled;
          if (rawSocial is Map) {
            _entries = parsed;
          }
        });
      }
    } catch (_) {
      // Keep default/cached social entries when offline
    }
  }

  Future<void> _openUrl(String url) async {
    final normalized =
        url.startsWith('http://') || url.startsWith('https://')
            ? url
            : 'https://$url';
    final uri = Uri.tryParse(normalized);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _svgForPlatform(String key) {
    switch (key) {
      case 'whatsapp':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M12.04 2C6.58 2 2.13 6.45 2.13 11.91C2.13 13.66 2.59 15.36 3.45 16.86L2.05 22L7.3 20.62C8.75 21.41 10.38 21.83 12.04 21.83C17.5 21.83 21.95 17.38 21.95 11.92C21.95 9.27 20.92 6.78 19.05 4.91C17.18 3.03 14.69 2 12.04 2ZM17.85 16.01C17.6 16.71 16.41 17.34 15.83 17.42C15.31 17.5 14.66 17.53 13.94 17.3C13.5 17.16 12.94 16.97 12.23 16.66C9.22 15.36 7.26 12.33 7.11 12.13C6.96 11.93 5.89 10.51 5.89 9.04C5.89 7.57 6.66 6.85 6.94 6.55C7.22 6.25 7.55 6.17 7.75 6.17C7.95 6.17 8.15 6.17 8.33 6.18C8.52 6.19 8.77 6.11 9.02 6.71C9.27 7.32 9.88 8.81 9.95 8.96C10.03 9.11 10.08 9.29 9.98 9.49C9.88 9.69 9.83 9.81 9.68 9.99C9.53 10.17 9.36 10.39 9.23 10.52C9.08 10.67 8.92 10.83 9.1 11.13C9.28 11.43 9.89 12.43 10.8 13.24C11.97 14.28 12.95 14.6 13.25 14.75C13.55 14.9 13.73 14.88 13.91 14.67C14.09 14.46 14.68 13.77 14.88 13.46C15.08 13.16 15.29 13.21 15.56 13.31C15.84 13.41 17.32 14.14 17.62 14.29C17.92 14.44 18.12 14.52 18.2 14.65C18.28 14.78 18.28 15.4 17.85 16.01Z"/></svg>''';
      case 'instagram':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z"/></svg>''';
      case 'snapchat':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M12.206.793c.99 0 4.347.276 5.93 3.821.529 1.193.403 3.219.299 4.847l-.003.06c-.012.18-.022.345-.03.51.075.045.203.09.401.09.3-.016.659-.12 1.033-.301.165-.088.344-.104.464-.104.182 0 .359.029.509.09.45.149.734.479.734.838.015.449-.39.839-1.213 1.168-.089.029-.209.075-.344.119-.45.135-1.139.36-1.333.81-.09.224-.061.524.12.868l.015.015c.06.136 1.526 3.475 4.791 4.014.255.044.435.27.42.509 0 .075-.015.149-.045.225-.24.569-1.273.988-3.146 1.271-.059.091-.12.375-.164.57-.029.179-.074.36-.134.553-.076.271-.27.405-.555.405h-.03c-.135 0-.313-.031-.538-.074-.36-.075-.765-.135-1.273-.135-.3 0-.599.015-.913.074-.6.104-1.123.464-1.723.884-.853.599-1.826 1.288-3.294 1.288-.06 0-.119-.015-.18-.015h-.149c-1.468 0-2.427-.675-3.279-1.288-.599-.42-1.107-.779-1.707-.884-.314-.045-.629-.074-.928-.074-.54 0-.958.089-1.272.149-.211.043-.391.074-.54.074-.374 0-.523-.224-.583-.42-.061-.192-.09-.389-.135-.567-.046-.181-.105-.494-.166-.57-1.918-.222-2.95-.642-3.189-1.226-.031-.063-.052-.15-.055-.225-.015-.243.165-.465.42-.509 3.264-.54 4.73-3.879 4.791-4.02l.016-.029c.18-.345.224-.645.119-.869-.195-.434-.884-.658-1.332-.809-.121-.029-.24-.074-.346-.119-1.107-.435-1.257-.93-1.197-1.273.09-.479.674-.793 1.168-.793.146 0 .27.029.383.074.42.194.789.3 1.104.3.234 0 .384-.06.465-.105l-.046-.569c-.098-1.626-.225-3.651.307-4.837C7.392 1.077 10.739.807 11.727.807l.419-.015h.06z"/></svg>''';
      case 'tiktok':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M19.59 6.69a4.83 4.83 0 0 1-3.77-4.25V2h-3.45v13.67a2.89 2.89 0 0 1-5.2 1.74 2.89 2.89 0 0 1 2.31-4.64 2.93 2.93 0 0 1 .88.13V9.4a6.84 6.84 0 0 0-1-.05A6.33 6.33 0 0 0 5 20.1a6.34 6.34 0 0 0 10.86-4.43v-7a8.16 8.16 0 0 0 4.77 1.52v-3.4a4.85 4.85 0 0 1-1-.1z"/></svg>''';
      case 'x':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>''';
      case 'facebook':
        return '''<svg viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z"/></svg>''';
      default:
        return '''<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg>''';
    }
  }

  BoxDecoration _circleDecoration(String key, bool isDark) {
    switch (key) {
      case 'instagram':
        return BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              Color(0xFFFEDA75),
              Color(0xFFFA7E1E),
              Color(0xFFD62976),
              Color(0xFF962FBF),
              Color(0xFF4F5BD5),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD62976).withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case 'whatsapp':
        return BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF25D366),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF25D366).withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case 'snapchat':
        return BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFFFC00),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD4C900).withValues(alpha: 0.32),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case 'tiktok':
        return BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? const Color(0xFF262626) : const Color(0xFF111111),
          border: isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.18))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case 'x':
        return BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? const Color(0xFF22252A) : const Color(0xFF0F1419),
          border: isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.18))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case 'facebook':
        return BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1877F2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1877F2).withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
      default:
        return BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0E7490),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0E7490).withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        );
    }
  }

  Color _iconColor(String key) {
    if (key == 'snapchat') return const Color(0xFF111111);
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttons = <({String key, String label, VoidCallback onTap})>[
      if (_whatsappEnabled)
        (
          key: 'whatsapp',
          label: 'WhatsApp',
          onTap: () => WhatsAppHelper.launchSupportChat(),
        ),
      for (final entry in _entries)
        if (entry.enabled && entry.url.isNotEmpty)
          (
            key: entry.key,
            label: entry.label,
            onTap: () => _openUrl(entry.url),
          ),
    ];

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 12,
      children: buttons.map((item) {
        final iconColor = _iconColor(item.key);
        return Tooltip(
          message: item.label,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: item.onTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: _circleDecoration(item.key, isDark),
                child: SvgPicture.string(
                  _svgForPlatform(item.key),
                  width: 21,
                  height: 21,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
