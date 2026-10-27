import 'package:cell_it/core/localization/app_locale.dart';

class DateFormatter {
  static String formatTimeAgo(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      return timeAgo(DateTime.parse(dateString).toLocal());
    } catch (e) {
      return '';
    }
  }

  /// "3d ago" style relative time in the active language.
  static String timeAgo(DateTime date) {
    final tr = AppLocale.tr;
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 365) return tr.timeYearsAgo((diff.inDays / 365).floor());
    if (diff.inDays > 30) return tr.timeMonthsAgo((diff.inDays / 30).floor());
    if (diff.inDays > 0) return tr.timeDaysAgo(diff.inDays);
    if (diff.inHours > 0) return tr.timeHoursAgo(diff.inHours);
    if (diff.inMinutes > 0) return tr.timeMinutesAgo(diff.inMinutes);
    return tr.justNow;
  }
}
