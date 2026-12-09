class NoticeTime implements Comparable<NoticeTime> {
  const NoticeTime({required this.hour, required this.minute, this.second = 0})
    : assert(hour >= 0 && hour <= 23, 'hour must be between 0 and 23'),
      assert(minute >= 0 && minute <= 59, 'minute must be between 0 and 59'),
      assert(second >= 0 && second <= 59, 'second must be between 0 and 59');

  /// Parses `HH:mm` or `HH:mm:ss`.
  ///
  /// Throws a [FormatException] when the input is not a valid time.
  factory NoticeTime.parse(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2 && parts.length != 3) {
      throw FormatException('Expected HH:mm or HH:mm:ss', raw);
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    final second = parts.length == 3 ? int.tryParse(parts[2]) : 0;

    if (hour == null || minute == null || second == null) {
      throw FormatException('Time parts must be numeric', raw);
    }
    if (hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59 ||
        second < 0 ||
        second > 59) {
      throw FormatException('Time part out of range', raw);
    }

    return NoticeTime(hour: hour, minute: minute, second: second);
  }

  final int hour;
  final int minute;
  final int second;

  int get minutesSinceMidnight => hour * 60 + minute;

  @override
  int compareTo(NoticeTime other) {
    final minuteComparison = minutesSinceMidnight.compareTo(
      other.minutesSinceMidnight,
    );
    if (minuteComparison != 0) {
      return minuteComparison;
    }
    return second.compareTo(other.second);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NoticeTime &&
            other.hour == hour &&
            other.minute == minute &&
            other.second == second;
  }

  @override
  int get hashCode => Object.hash(hour, minute, second);

  @override
  String toString() {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    final ss = second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}
