/// Formats order/activity timestamps into friendly human-readable relative
/// Arabic / English strings (e.g. "اليوم · 12:57 م", "أمس · 08:15 م", "منذ يومين · 03:30 م").
/// Note: Official ZATCA tax invoices should keep their exact raw/official timestamp.
class SmartDateFormatter {
  SmartDateFormatter._();

  static const List<String> _arMonths = [
    '',
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _enMonths = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatOrderDate(String? raw, {required bool isAr}) {
    if (raw == null || raw.trim().isEmpty) return '';
    final cleaned = raw.trim().replaceAll(' ', 'T');
    final parsed = DateTime.tryParse(cleaned);
    if (parsed == null) return raw;

    final local = parsed.isUtc ? parsed.toLocal() : parsed;
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(local.year, local.month, local.day);
    final dayDiff = today.difference(targetDay).inDays;

    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = isAr
        ? (local.hour < 12 ? 'ص' : 'م')
        : (local.hour < 12 ? 'AM' : 'PM');
    final timeStr = '$hour12:$minute $period';

    if (dayDiff == 0) {
      return isAr ? 'اليوم · $timeStr' : 'Today · $timeStr';
    }
    if (dayDiff == 1) {
      return isAr ? 'أمس · $timeStr' : 'Yesterday · $timeStr';
    }
    if (dayDiff == 2) {
      return isAr ? 'منذ يومين · $timeStr' : '2 days ago · $timeStr';
    }
    if (dayDiff >= 3 && dayDiff <= 6) {
      return isAr ? 'منذ $dayDiff أيام · $timeStr' : '$dayDiff days ago · $timeStr';
    }

    final monthName = isAr ? _arMonths[local.month] : _enMonths[local.month];
    return isAr
        ? '${local.day} $monthName ${local.year} · $timeStr'
        : '$monthName ${local.day}, ${local.year} · $timeStr';
  }
}
