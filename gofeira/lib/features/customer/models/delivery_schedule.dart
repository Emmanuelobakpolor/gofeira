import '../../../core/utils/dates.dart';

/// A two-hour delivery slot, e.g. 12–2 PM.
class TimeWindow {
  const TimeWindow(this.startHour, this.endHour);

  final int startHour;
  final int endHour;

  static const all = [
    TimeWindow(8, 10),
    TimeWindow(10, 12),
    TimeWindow(12, 14),
    TimeWindow(14, 16),
    TimeWindow(16, 18),
    TimeWindow(18, 20),
  ];

  /// "8–10 AM", "10 AM–12 PM", "12–2 PM".
  String get label {
    final start = hourLabel(startHour);
    final end = hourLabel(endHour);
    final sameHalf = (startHour < 12) == (endHour < 12);
    return sameHalf ? '${start.split(' ').first}–$end' : '$start–$end';
  }

  @override
  bool operator ==(Object other) =>
      other is TimeWindow &&
      other.startHour == startHour &&
      other.endHour == endHour;

  @override
  int get hashCode => Object.hash(startHour, endHour);
}

/// A chosen delivery day and window. When none is chosen, delivery is
/// "as soon as possible".
class DeliverySchedule {
  const DeliverySchedule({required this.day, required this.window});

  final DateTime day;
  final TimeWindow window;

  /// "Sat 24 Oct, 12–2 PM"
  String get label => '${shortDate(day)}, ${window.label}';
}
