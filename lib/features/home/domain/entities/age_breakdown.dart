import 'package:equatable/equatable.dart';

class AgeBreakdown extends Equatable {
  const AgeBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  factory AgeBreakdown.between(DateTime birth, DateTime now) {
    final b = _wallClock(birth);
    final n = _wallClock(now);
    if (n.isBefore(b)) {
      throw ArgumentError.value(now, 'now', 'must not be before birth');
    }
    var totalMonths = (n.year - b.year) * 12 + (n.month - b.month);
    var anchor = _addMonths(b, totalMonths);
    if (anchor.isAfter(n)) {
      totalMonths--;
      anchor = _addMonths(b, totalMonths);
    }
    final rest = n.difference(anchor);
    return AgeBreakdown(
      years: totalMonths ~/ 12,
      months: totalMonths % 12,
      days: rest.inDays,
      hours: rest.inHours % 24,
      minutes: rest.inMinutes % 60,
      seconds: rest.inSeconds % 60,
    );
  }

  static DateTime _wallClock(DateTime t) =>
      DateTime.utc(t.year, t.month, t.day, t.hour, t.minute, t.second);

  static DateTime _addMonths(DateTime t, int months) {
    final monthIndex = t.month - 1 + months;
    final year = t.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    final day = t.day > lastDay ? lastDay : t.day;
    return DateTime.utc(year, month, day, t.hour, t.minute, t.second);
  }

  final int years;
  final int months;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;

  @override
  List<Object> get props => [years, months, days, hours, minutes, seconds];
}
