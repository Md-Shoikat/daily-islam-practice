import '../models/wazifa.dart';
import '../utils/dates.dart';

/// How a calendar day is coloured (design 03).
enum DayStatus {
  /// Every active wazifa met its daily goal.
  complete,

  /// Something was read, but not every goal was met.
  partial,

  /// There were goals but nothing was read.
  notRead,

  /// No wazifa had a goal that day (e.g. before any started). Drawn plain.
  none,

  /// After today. Drawn plain.
  future,
}

/// Calendar rules from `docs/design-spec.md` (03), as pure functions over a
/// list of wazifas (already filtered by the selected chip).
class CalendarStats {
  CalendarStats(this.wazifas, {DateTime? today})
      : today = dateOnly(today ?? DateTime.now());

  final List<Wazifa> wazifas;
  final DateTime today;

  DayStatus statusOf(DateTime day) {
    final d = dateOnly(day);
    if (d.isAfter(today)) return DayStatus.future;
    final active = wazifas.where((w) => w.isActiveOn(d)).toList();
    if (active.isEmpty) return DayStatus.none;
    if (active.every((w) => w.metGoalOn(d))) return DayStatus.complete;
    final readSomething = wazifas.any((w) => w.countOn(d) > 0);
    return readSomething ? DayStatus.partial : DayStatus.notRead;
  }

  /// Complete days in today's month, up to and including today.
  int completeDaysThisMonth() {
    var n = 0;
    for (var day = 1; day <= today.day; day++) {
      final d = DateTime.utc(today.year, today.month, day);
      if (statusOf(d) == DayStatus.complete) n++;
    }
    return n;
  }

  /// Days of today's month so far (including today).
  int get daysSoFarThisMonth => today.day;

  /// Consecutive complete days ending today. If today is not complete yet,
  /// counting starts from yesterday so an unfinished day doesn't break it.
  int currentStreak() {
    var day = today;
    if (statusOf(day) != DayStatus.complete) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    // Bounded by the longest possible period, to be safe.
    for (var i = 0; i < 4000; i++) {
      if (statusOf(day) != DayStatus.complete) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

/// Column (0–6) of [day] in a week that starts on Saturday.
int saturdayFirstColumn(DateTime day) => (day.weekday + 1) % 7;
