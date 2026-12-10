import 'package:daily_islam_practice/models/wazifa.dart';
import 'package:daily_islam_practice/services/calendar_stats.dart';
import 'package:flutter_test/flutter_test.dart';

Wazifa w(String id, Map<String, int> counts) => Wazifa(
      id: id,
      name: id,
      targetCount: 100,
      periodDays: 10, // goal 10/day if kept up
      startDate: DateTime.utc(2026, 12, 1),
      createdAt: DateTime(2026),
      dailyCounts: counts,
    );

void main() {
  final today = DateTime.utc(2026, 12, 5);

  test('week starts on Saturday', () {
    expect(saturdayFirstColumn(DateTime.utc(2026, 12, 5)), 0); // Sat
    expect(saturdayFirstColumn(DateTime.utc(2026, 12, 6)), 1); // Sun
    expect(saturdayFirstColumn(DateTime.utc(2026, 12, 11)), 6); // Fri
  });

  test('complete / partial / not read / none / future', () {
    final a = w('a', {'2026-12-01': 10, '2026-12-02': 10, '2026-12-03': 4});
    final b = w('b', {'2026-12-01': 10, '2026-12-02': 3});
    final s = CalendarStats([a, b], today: today);
    expect(s.statusOf(DateTime.utc(2026, 12, 1)), DayStatus.complete);
    expect(s.statusOf(DateTime.utc(2026, 12, 2)), DayStatus.partial);
    expect(s.statusOf(DateTime.utc(2026, 12, 3)), DayStatus.partial);
    expect(s.statusOf(DateTime.utc(2026, 12, 4)), DayStatus.notRead);
    expect(s.statusOf(DateTime.utc(2026, 11, 30)), DayStatus.none);
    expect(s.statusOf(DateTime.utc(2026, 12, 6)), DayStatus.future);
  });

  test('filtering to one wazifa changes the status', () {
    final a = w('a', {'2026-12-02': 12}); // goal 100 ÷ 9 → 12
    final b = w('b', {'2026-12-02': 3});
    final day = DateTime.utc(2026, 12, 2);
    expect(CalendarStats([a, b], today: today).statusOf(day),
        DayStatus.partial);
    expect(CalendarStats([a], today: today).statusOf(day), DayStatus.complete);
  });

  test('month count and streak', () {
    final a = w('a', {
      '2026-12-01': 10,
      // Dec 2 missed
      '2026-12-03': 12,
      '2026-12-04': 12,
      '2026-12-05': 2, // today, in progress
    });
    final s = CalendarStats([a], today: today);
    expect(s.completeDaysThisMonth(), 3);
    expect(s.daysSoFarThisMonth, 5);
    // Today not complete yet → streak from yesterday: Dec 4, Dec 3.
    expect(s.currentStreak(), 2);
  });

  test('streak includes today once it is complete', () {
    final a = w('a', {'2026-12-04': 15, '2026-12-05': 15}); // goals 15, 15
    expect(CalendarStats([a], today: today).currentStreak(), 2);
  });
}
