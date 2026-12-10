import 'package:daily_islam_practice/models/wazifa.dart';
import 'package:daily_islam_practice/utils/bangla.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Bangla helpers', () {
    test('bn converts digits', () {
      expect(bn(1234567890), '১২৩৪৫৬৭৮৯০');
    });

    test('bnNum groups South Asian style', () {
      expect(bnNum(999), '৯৯৯');
      expect(bnNum(10000), '১০,০০০');
      expect(bnNum(1234567), '১২,৩৪,৫৬৭');
    });

    test('parseBnInt accepts Bangla and ASCII digits', () {
      expect(parseBnInt('১০০০০'), 10000);
      expect(parseBnInt(' 30 '), 30);
      expect(parseBnInt('১০,০০০'), 10000);
      expect(parseBnInt('abc'), isNull);
    });
  });

  group('Wazifa', () {
    Wazifa make({Map<String, int>? counts}) => Wazifa(
          id: '1',
          name: 'আস্তাগফিরুল্লাহ',
          targetCount: 10000,
          periodDays: 30,
          startDate: DateTime.utc(2026, 12, 1),
          createdAt: DateTime(2026, 12, 1),
          dailyCounts: counts,
        );

    test('days left counts today and ends on the last day', () {
      final w = make();
      expect(w.daysLeft(DateTime.utc(2026, 12, 1)), 30);
      expect(w.daysLeft(DateTime.utc(2026, 12, 30)), 1);
      expect(w.daysLeft(DateTime.utc(2026, 12, 31)), 0);
      expect(w.daysLeft(DateTime.utc(2026, 11, 20)), 30);
    });

    test('daily goal is remaining ÷ days left, rounded up', () {
      expect(make().dailyGoal(DateTime.utc(2026, 12, 1)), 334); // 10000/30
      final w = make(counts: {'2026-12-01': 5000});
      // 5000 left over 29 days → 172.4 → 173
      expect(w.dailyGoal(DateTime.utc(2026, 12, 2)), 173);
    });

    test('daily goal stays fixed while counting today', () {
      final day = DateTime.utc(2026, 12, 1);
      final before = make().dailyGoal(day);
      final after = make(counts: {'2026-12-01': 200}).dailyGoal(day);
      expect(after, before);
    });

    test('goal for a past day ignores counts from later days', () {
      final w = make(counts: {'2026-12-01': 334, '2026-12-02': 9666});
      final dec1 = DateTime.utc(2026, 12, 1);
      expect(w.dailyGoal(dec1), 334);
      expect(w.metGoalOn(dec1), isTrue);
      expect(w.isActiveOn(dec1), isTrue);
      // Finished before Dec 3 → no goal that day.
      expect(w.isActiveOn(DateTime.utc(2026, 12, 3)), isFalse);
    });

    test('map round-trip keeps all fields', () {
      final w = make(counts: {'2026-12-01': 12});
      final copy = Wazifa.fromMap(Map<dynamic, dynamic>.of(w.toMap()));
      expect(copy.name, w.name);
      expect(copy.startDate, w.startDate);
      expect(copy.dailyCounts, {'2026-12-01': 12});
      expect(copy.totalDone, 12);
    });
  });
}
