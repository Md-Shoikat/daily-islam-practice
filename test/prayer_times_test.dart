import 'package:daily_islam_practice/data/cities.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/models/alarm_settings.dart';
import 'package:daily_islam_practice/services/prayer_times_service.dart';
import 'package:daily_islam_practice/utils/bangla.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

int minutes(DateTime t) => t.hour * 60 + t.minute;

void main() {
  setUpAll(ensureTimeZones);
  final dhaka = cityById('dhaka');

  test('Dhaka, 10 Dec 2026: order and plausible times (Asia/Dhaka)', () {
    final t = prayerTimesFor(DateTime.utc(2026, 12, 10), dhaka);
    // ignore: avoid_print
    print(
      [
        for (final w in Waqt.values) '${w.name} ${bnTime(t.startOf(w))}',
        'sunrise ${bnTime(t.sunrise)}',
      ].join(', '),
    );
    expect(t.fajr.location.name, 'Asia/Dhaka');
    expect(t.fajr.isBefore(t.sunrise), isTrue);
    expect(t.sunrise.isBefore(t.dhuhr), isTrue);
    expect(t.dhuhr.isBefore(t.asr), isTrue);
    expect(t.asr.isBefore(t.maghrib), isTrue);
    expect(t.maghrib.isBefore(t.isha), isTrue);
    expect(t.isha.isBefore(t.nextFajr), isTrue);
    expect(t.fajr.day, 10);
    // Published Dhaka timetables for mid-December are roughly:
    expect(minutes(t.fajr), inInclusiveRange(4 * 60 + 50, 5 * 60 + 20));
    expect(minutes(t.sunrise), inInclusiveRange(6 * 60 + 15, 6 * 60 + 45));
    expect(minutes(t.dhuhr), inInclusiveRange(11 * 60 + 40, 12 * 60 + 5));
    expect(minutes(t.asr), inInclusiveRange(15 * 60 + 20, 15 * 60 + 50));
    expect(minutes(t.maghrib), inInclusiveRange(17 * 60, 17 * 60 + 25));
    expect(minutes(t.isha), inInclusiveRange(18 * 60 + 20, 18 * 60 + 50));
  });

  test('waqt ends', () {
    final t = prayerTimesFor(DateTime.utc(2026, 12, 10), dhaka);
    expect(t.endOf(Waqt.fajr), t.sunrise);
    expect(t.endOf(Waqt.dhuhr), t.asr);
    expect(t.endOf(Waqt.asr), t.maghrib);
    expect(t.endOf(Waqt.maghrib), t.isha);
    expect(t.endOf(Waqt.isha), t.nextFajr);
  });

  test('alarm modes', () {
    final t = prayerTimesFor(DateTime.utc(2026, 12, 10), dhaka);
    expect(alarmTimeFor(AlarmMode.atStart, t, Waqt.asr), t.asr);
    expect(
      alarmTimeFor(AlarmMode.tenMinAfter, t, Waqt.asr),
      t.asr.add(const Duration(minutes: 10)),
    );
    expect(
      alarmTimeFor(AlarmMode.twentyMinBeforeEnd, t, Waqt.asr),
      t.maghrib.subtract(const Duration(minutes: 20)),
    );
  });

  test('plan covers 7 days, only enabled waqts, only future times', () {
    // 10 Dec 2026, 12:00 Dhaka: Fajr and Dhuhr (≈11:50) already passed.
    final now = tz.TZDateTime(appLocation, 2026, 12, 10, 12);
    final plan = planAlarms(
      now: now,
      city: dhaka,
      alarms: {
        Waqt.fajr: const WaqtAlarm(enabled: true),
        Waqt.dhuhr: const WaqtAlarm(enabled: true),
        Waqt.asr: const WaqtAlarm(enabled: false),
        Waqt.maghrib: const WaqtAlarm(
          enabled: true,
          mode: AlarmMode.twentyMinBeforeEnd,
        ),
      },
    );
    // Today: maghrib only. Next 6 days: fajr, dhuhr, maghrib.
    expect(plan, hasLength(1 + 6 * 3));
    expect(plan.first.waqt, Waqt.maghrib);
    expect(plan.every((a) => a.time.isAfter(now)), isTrue);
    expect(plan.map((a) => a.id).toSet(), hasLength(plan.length));
    expect(plan.last.time.day, 16);
  });

  test('bnTime', () {
    expect(bnTime(DateTime(2026, 1, 1, 5, 8)), 'ভোর ৫:০৮');
    expect(bnTime(DateTime(2026, 1, 1, 12, 0)), 'দুপুর ১২:০০');
    expect(bnTime(DateTime(2026, 1, 1, 17, 13)), 'সন্ধ্যা ৫:১৩');
    expect(bnTime(DateTime(2026, 1, 1, 0, 30)), 'রাত ১২:৩০');
  });
}
