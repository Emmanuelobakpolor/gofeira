const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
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

/// "Sat"
String weekdayShort(DateTime date) => _weekdays[date.weekday - 1];

/// "Oct"
String monthShort(DateTime date) => _months[date.month - 1];

/// "Sat 24 Oct"
String shortDate(DateTime date) =>
    '${weekdayShort(date)} ${date.day} ${monthShort(date)}';

/// Midnight at the start of [date].
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The next [count] days starting today.
List<DateTime> upcomingDays(int count, {DateTime? from}) {
  final today = dateOnly(from ?? DateTime.now());
  return [for (var i = 0; i < count; i++) today.add(Duration(days: i))];
}

/// 14 -> "2 PM", 12 -> "12 PM", 8 -> "8 AM".
String hourLabel(int hour) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h ${hour < 12 ? 'AM' : 'PM'}';
}
