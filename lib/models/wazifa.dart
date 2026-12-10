import '../utils/dates.dart';

/// A dhikr/wazifa the user has committed to: [targetCount] recitations over
/// [periodDays] days starting on [startDate].
///
/// Counts are stored per calendar day in [dailyCounts] (`yyyy-MM-dd` → count)
/// so other screens (e.g. the calendar) can read the history.
class Wazifa {
  Wazifa({
    required this.id,
    required this.name,
    this.arabicText,
    this.meaning,
    required this.targetCount,
    required this.periodDays,
    required DateTime startDate,
    required this.createdAt,
    Map<String, int>? dailyCounts,
  })  : startDate = dateOnly(startDate),
        dailyCounts = dailyCounts ?? {};

  final String id;
  final String name;
  final String? arabicText;
  final String? meaning;
  final int targetCount;
  final int periodDays;
  final DateTime startDate;
  final DateTime createdAt;
  final Map<String, int> dailyCounts;

  /// Last day of the period (inclusive).
  DateTime get endDate => startDate.add(Duration(days: periodDays - 1));

  int get totalDone => dailyCounts.values.fold(0, (a, b) => a + b);

  int get remaining => (targetCount - totalDone).clamp(0, targetCount);

  bool get isCompleted => totalDone >= targetCount;

  double get progress =>
      targetCount == 0 ? 0 : (totalDone / targetCount).clamp(0.0, 1.0);

  int countOn(DateTime day) => dailyCounts[dateKey(day)] ?? 0;

  bool hasStarted(DateTime day) => daysBetween(startDate, day) >= 0;

  bool isOver(DateTime day) => daysBetween(endDate, day) > 0;

  /// Days left in the period, counting [day] itself.
  int daysLeft(DateTime day) {
    if (!hasStarted(day)) return periodDays;
    if (isOver(day)) return 0;
    return daysBetween(day, endDate) + 1;
  }

  /// Sum of counts on days strictly before [day].
  int doneBefore(DateTime day) {
    final key = dateKey(day);
    var sum = 0;
    dailyCounts.forEach((k, v) {
      if (k.compareTo(key) < 0) sum += v; // yyyy-MM-dd sorts chronologically
    });
    return sum;
  }

  /// How many recitations are needed on [day] to finish on time:
  /// what was still remaining at the start of [day] ÷ days left, rounded up.
  ///
  /// Only days before [day] count, so the goal stays fixed for the whole day
  /// instead of shrinking with every tap, and past days can be evaluated
  /// as they were on that day (for the calendar).
  int dailyGoal(DateTime day) {
    final remainingAtDayStart =
        (targetCount - doneBefore(day)).clamp(0, targetCount);
    final days = daysLeft(day);
    if (days <= 0) return remainingAtDayStart;
    return (remainingAtDayStart / days).ceil();
  }

  /// Whether this wazifa had a goal to meet on [day]: within its period and
  /// not already finished before that day.
  bool isActiveOn(DateTime day) =>
      hasStarted(day) && !isOver(day) && dailyGoal(day) > 0;

  /// Whether the daily goal for [day] was met.
  bool metGoalOn(DateTime day) => countOn(day) >= dailyGoal(day);

  Wazifa copyWith({
    String? name,
    String? arabicText,
    bool clearArabicText = false,
    String? meaning,
    bool clearMeaning = false,
    int? targetCount,
    int? periodDays,
    DateTime? startDate,
    Map<String, int>? dailyCounts,
  }) =>
      Wazifa(
        id: id,
        name: name ?? this.name,
        arabicText: clearArabicText ? null : (arabicText ?? this.arabicText),
        meaning: clearMeaning ? null : (meaning ?? this.meaning),
        targetCount: targetCount ?? this.targetCount,
        periodDays: periodDays ?? this.periodDays,
        startDate: startDate ?? this.startDate,
        createdAt: createdAt,
        dailyCounts: dailyCounts ?? Map.of(this.dailyCounts),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'arabicText': arabicText,
        'meaning': meaning,
        'targetCount': targetCount,
        'periodDays': periodDays,
        'startDate': dateKey(startDate),
        'createdAt': createdAt.millisecondsSinceEpoch,
        'dailyCounts': Map<String, int>.of(dailyCounts),
      };

  /// Hive returns `Map<dynamic, dynamic>`, so every field is cast explicitly.
  factory Wazifa.fromMap(Map<dynamic, dynamic> map) {
    final rawCounts = (map['dailyCounts'] as Map?) ?? const {};
    return Wazifa(
      id: map['id'] as String,
      name: map['name'] as String,
      arabicText: map['arabicText'] as String?,
      meaning: map['meaning'] as String?,
      targetCount: map['targetCount'] as int,
      periodDays: map['periodDays'] as int,
      startDate: parseDateKey(map['startDate'] as String),
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      dailyCounts: {
        for (final e in rawCounts.entries) e.key as String: e.value as int,
      },
    );
  }
}
