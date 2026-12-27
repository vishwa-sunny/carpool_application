/// Time and calendar helpers for Commute IQ.
///
/// Demo college schedules and streak calendar days use Asia/Kolkata (IST, UTC+05:30).
class CommuteTime {
  CommuteTime._();

  static const String timezoneLabel = 'Asia/Kolkata (IST, UTC+05:30)';
  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  static const List<String> allDays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  static const Map<String, String> dayLabels = {
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };

  static const Map<String, String> dayShortLabels = {
    'monday': 'Mon',
    'tuesday': 'Tue',
    'wednesday': 'Wed',
    'thursday': 'Thu',
    'friday': 'Fri',
    'saturday': 'Sat',
    'sunday': 'Sun',
  };

  static String normalizeDay(String raw) {
    final lower = raw.trim().toLowerCase();
    for (final day in allDays) {
      if (lower == day || (lower.length >= 3 && lower == day.substring(0, 3))) {
        return day;
      }
    }
    return lower;
  }

  static List<String> normalizeDays(Iterable<String> rawDays) {
    final unique = <String>{};
    for (final d in rawDays) {
      final norm = normalizeDay(d);
      if (allDays.contains(norm)) unique.add(norm);
    }
    return allDays.where(unique.contains).toList();
  }

  static String displayDay(String raw) => dayLabels[normalizeDay(raw)] ?? raw;
  static String shortDay(String raw) => dayShortLabels[normalizeDay(raw)] ?? raw;

  static String joinDays(List<String> days) {
    if (days.isEmpty) return 'None';
    final labels = days.map(displayDay).toList();
    if (labels.length == 1) return labels.first;
    if (labels.length == 2) return '${labels[0]} and ${labels[1]}';
    return '${labels.sublist(0, labels.length - 1).join(', ')} and ${labels.last}';
  }

  static String formatMinutes(int minutesFromMidnight) {
    final clamped = minutesFromMidnight.clamp(0, 1439);
    final hour24 = clamped ~/ 60;
    final minute = clamped % 60;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 == 0
        ? 12
        : hour24 > 12
            ? hour24 - 12
            : hour24;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  static DateTime nowInIst([DateTime? utcNow]) =>
      (utcNow ?? DateTime.now()).toUtc().add(istOffset);

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseIsoDate(String raw) {
    final parts = raw.trim().split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  static String todayIstDateString([DateTime? utcNow]) {
    final ist = nowInIst(utcNow);
    return formatIsoDate(DateTime.utc(ist.year, ist.month, ist.day));
  }

  static String daysAgoIstDateString(int daysAgo, [DateTime? utcNow]) {
    final ist = nowInIst(utcNow);
    final today = DateTime.utc(ist.year, ist.month, ist.day);
    return formatIsoDate(today.subtract(Duration(days: daysAgo)));
  }

  static String upcomingDateForDay(String dayName, [DateTime? utcNow]) {
    final norm = normalizeDay(dayName);
    final targetWeekday = allDays.indexOf(norm) + 1;
    final ist = nowInIst(utcNow);
    final today = DateTime.utc(ist.year, ist.month, ist.day);
    if (targetWeekday <= 0) return formatIsoDate(today);
    var delta = targetWeekday - today.weekday;
    if (delta < 0) delta += 7;
    return formatIsoDate(today.add(Duration(days: delta)));
  }
}
