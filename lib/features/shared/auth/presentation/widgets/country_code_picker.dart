import 'package:flutter/material.dart';

class CountryDialCode {
  final String iso;
  final String dialCode;
  final String nameAr;
  final String nameEn;
  final int minDigits;
  final int maxDigits;

  const CountryDialCode({
    required this.iso,
    required this.dialCode,
    required this.nameAr,
    required this.nameEn,
    this.minDigits = 8,
    this.maxDigits = 11,
  });

  static const List<CountryDialCode> supported = [
    CountryDialCode(iso: 'SA', dialCode: '+966', nameAr: 'السعودية', nameEn: 'Saudi Arabia', minDigits: 9, maxDigits: 10),
    CountryDialCode(iso: 'AE', dialCode: '+971', nameAr: 'الإمارات', nameEn: 'UAE', minDigits: 9, maxDigits: 10),
    CountryDialCode(iso: 'KW', dialCode: '+965', nameAr: 'الكويت', nameEn: 'Kuwait', minDigits: 8, maxDigits: 8),
    CountryDialCode(iso: 'QA', dialCode: '+974', nameAr: 'قطر', nameEn: 'Qatar', minDigits: 8, maxDigits: 8),
    CountryDialCode(iso: 'BH', dialCode: '+973', nameAr: 'البحرين', nameEn: 'Bahrain', minDigits: 8, maxDigits: 8),
    CountryDialCode(iso: 'OM', dialCode: '+968', nameAr: 'عُمان', nameEn: 'Oman', minDigits: 8, maxDigits: 8),
    CountryDialCode(iso: 'EG', dialCode: '+20', nameAr: 'مصر', nameEn: 'Egypt', minDigits: 10, maxDigits: 11),
    CountryDialCode(iso: 'JO', dialCode: '+962', nameAr: 'الأردن', nameEn: 'Jordan', minDigits: 9, maxDigits: 10),
  ];

  /// Formats local input digits with this country's dial code into E.164 (e.g. +966501234567).
  String? formatE164(String rawInput) {
    final cleaned = rawInput.replaceAll(RegExp(r'[\s\-\(\)\.]+'), '').trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('+')) {
      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(cleaned) ? cleaned : null;
    }
    var digits = cleaned;
    if (digits.startsWith('00')) {
      final intl = '+${digits.substring(2)}';
      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(intl) ? intl : null;
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
    if (dialCode == '+966') {
      if (!RegExp(r'^5\d{8}$').hasMatch(digits)) return null;
      return '+966$digits';
    }
    if (digits.length < minDigits - 1 || digits.length > maxDigits) return null;
    return '$dialCode$digits';
  }
}

class CountryDialCodeButton extends StatelessWidget {
  final CountryDialCode selected;
  final bool isArabic;
  final ValueChanged<CountryDialCode> onChanged;

  const CountryDialCodeButton({
    super.key,
    required this.selected,
    required this.isArabic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => _showPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selected.iso,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: cs.primary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              selected.dialCode,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isArabic ? 'اختر الدولة' : 'Select Country',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: CountryDialCode.supported.length,
                separatorBuilder: (_, idx) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final c = CountryDialCode.supported[idx];
                  final isSel = c.dialCode == selected.dialCode;
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: cs.primary.withValues(alpha: isSel ? 0.18 : 0.08),
                      child: Text(
                        c.iso,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.primary),
                      ),
                    ),
                    title: Text(isArabic ? c.nameAr : c.nameEn),
                    trailing: Text(
                      c.dialCode,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSel ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      onChanged(c);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
