import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhabayih_lmamlaka/core/utils/whatsapp_helper.dart';

class AboutUsSheet {
  static Future<void> show(BuildContext context) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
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
                            isAr ? 'عن ذبائح المملكة' : 'About Dhabayih Al-Mamlaka',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            isAr ? 'أصالة الذبيحة السعودية بأعلى معايير الجودة' : 'Authentic Saudi livestock with premium quality standards',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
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
                    isAr
                        ? 'شركة ذبائح المملكة متخصصة في توفير أجود أنواع الذبائح البلدية الطازجة (النعيمي، الحري، النجدي، العارضي، الحاشي، والعجل البلدي) بالإضافة إلى قسم المشاوي واللحوم الطازجة، تحت إشراف أطباء بيطريين مختصين وبأعلى معايير الذبح الشرعي والنظافة.'
                        : 'Dhabayih Al-Mamlaka specializes in providing the finest fresh local livestock (Naimi, Harri, Najdi, Ardi, Camel, and Veal) as well as premium marinated BBQ and fresh cuts, under veterinary supervision and strict Sharia slaughter standards.',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isAr ? 'خدماتنا المميزة' : 'Our Services',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _serviceItem(
                  context,
                  icon: Icons.verified_rounded,
                  title: isAr ? 'ذبح شرعي يومي بإشراف بيطري' : 'Daily Sharia Slaughter & Veterinary Inspection',
                  subtitle: isAr ? 'اختيار دقيق لأفضل المواشي البلدية يومياً.' : 'Carefully selected local livestock inspected daily.',
                ),
                _serviceItem(
                  context,
                  icon: Icons.content_cut_rounded,
                  title: isAr ? 'تقطيع وتفصيل حسب طلبك' : 'Custom Professional Cutting',
                  subtitle: isAr ? 'تفصيل ثلاجة، مفطح، أرباع، كبسة، مندي، وشواء.' : 'Fridge cuts, Mufattah, quarters, Kabsa, Mandi, and BBQ.',
                ),
                _serviceItem(
                  context,
                  icon: Icons.inventory_2_outlined,
                  title: isAr ? 'تغليف فاخر وسحب هواء (فاكيوم)' : 'Luxury Vacuum Packaging',
                  subtitle: isAr ? 'تغليف صحي يحفظ الطراوة والجودة لأطول فترة.' : 'Hygienic vacuum-sealed packaging preserving freshness.',
                ),
                _serviceItem(
                  context,
                  icon: Icons.local_shipping_outlined,
                  title: isAr ? 'توصيل مبرد سريع لباب منزلك' : 'Fast Refrigerated Delivery',
                  subtitle: isAr ? 'أسطول سيارات مبردة أو استلام مباشر من الفروع.' : 'Refrigerated fleet delivery or direct branch pickup.',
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
      ),
    );
  }

  static Widget _serviceItem(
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

class SocialMediaRow extends StatelessWidget {
  const SocialMediaRow({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      (Icons.chat_rounded, const Color(0xFF25D366), 'WhatsApp', () => WhatsAppHelper.launchSupportChat()),
      (Icons.camera_alt_rounded, const Color(0xFFE1306C), 'Instagram', () => _openUrl('https://instagram.com/zbayhalmmlkh')),
      (Icons.notifications_active_rounded, const Color(0xFFFFC107), 'Snapchat', () => _openUrl('https://snapchat.com/add/zbayhalmmlkh')),
      (Icons.music_note_rounded, cs.onSurface, 'TikTok', () => _openUrl('https://tiktok.com/@zbayhalmmlkh')),
      (Icons.public_rounded, const Color(0xFF1DA1F2), 'X', () => _openUrl('https://x.com/zbayhalmmlkh')),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: items.map((item) {
        return Tooltip(
          message: item.$3,
          child: InkWell(
            onTap: item.$4,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: item.$2.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: item.$2.withValues(alpha: 0.3)),
              ),
              child: Icon(item.$1, color: item.$2, size: 22),
            ),
          ),
        );
      }).toList(),
    );
  }
}
