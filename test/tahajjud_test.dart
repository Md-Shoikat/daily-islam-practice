import 'package:daily_islam_practice/data/cities.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/models/alarm_settings.dart';
import 'package:daily_islam_practice/screens/namaz/other_prayer_screen.dart';
import 'package:daily_islam_practice/services/alarm_scheduler.dart';
import 'package:daily_islam_practice/services/prayer_times_service.dart';
import 'package:daily_islam_practice/services/settings_repository.dart';
import 'package:daily_islam_practice/utils/bangla.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'helpers/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(ensureTimeZones);
  final dhaka = cityById('dhaka');

  test('settings default: 8 rakats, alarm off, 1 hour before Fajr', () async {
    await setUpRepo();
    final t = SettingsRepository.instance.tahajjud;
    expect(t.rakats, 8);
    expect(t.alarmEnabled, isFalse);
    expect(t.minutesBeforeFajr, 60);
  });

  test('no Tahajjud alarms while off', () {
    expect(
      planTahajjud(
        now: DateTime.utc(2026, 12, 10),
        city: dhaka,
        setting: const TahajjudSettings(),
      ),
      isEmpty,
    );
  });

  test('7 alarms, one hour before each Fajr, future only', () {
    // 00:00 in Dhaka on 10 Dec 2026.
    final now = tz.TZDateTime(appLocation, 2026, 12, 10);
    const setting = TahajjudSettings(alarmEnabled: true);
    final plan = planTahajjud(now: now, city: dhaka, setting: setting);
    expect(plan, hasLength(7));
    final fajr = prayerTimesFor(DateTime.utc(2026, 12, 10), dhaka).fajr;
    expect(plan.first.time, fajr.subtract(const Duration(hours: 1)));
    expect(plan.first.id, tahajjudIdBase);
    expect(plan.map((p) => p.id).toSet(), hasLength(7));
    expect(plan.every((p) => p.id >= tahajjudIdBase), isTrue);

    // After tonight's alarm time the first one is tomorrow's.
    final later = tz.TZDateTime(appLocation, 2026, 12, 10, 6);
    final next = planTahajjud(now: later, city: dhaka, setting: setting);
    expect(next, hasLength(7));
    expect(next.first.fajr.day, 11);

    final custom = planTahajjud(
      now: now,
      city: dhaka,
      setting: setting.copyWith(minutesBeforeFajr: 30),
    );
    expect(custom.first.time, fajr.subtract(const Duration(minutes: 30)));
  });

  test('notification text and minute labels', () {
    final fajr = prayerTimesFor(DateTime.utc(2026, 12, 10), dhaka).fajr;
    final t = PlannedTahajjud(
      id: tahajjudIdBase,
      time: fajr.subtract(const Duration(hours: 1)),
      fajr: fajr,
      minutesBefore: 60,
    );
    expect(AlarmScheduler.tahajjudTitle, 'তাহাজ্জুদের সময়');
    expect(
      AlarmScheduler.tahajjudBody(t),
      'ফজরের ১ ঘণ্টা আগে · ফজর শুরু ${bnTime(fajr)}',
    );
    expect(bnMinutes(30), '৩০ মিনিট');
    expect(bnMinutes(60), '১ ঘণ্টা');
    expect(bnMinutes(90), '১ ঘণ্টা ৩০ মিনিট');
  });

  testWidgets('pick rakats, start the guide, set the alarm', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(
      const DailyIslamApp(
        home: OtherPrayerScreen(prayer: OtherPrayer.tahajjud),
      ),
    );
    final settings = SettingsRepository.instance;

    for (final n in tahajjudRakatChoices) {
      expect(find.byKey(Key('tahajjud-rakat-$n')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('tahajjud-rakat-4')));
    await settle(tester);
    expect(settings.tahajjud.rakats, 4);

    await tester.tap(find.byKey(const Key('tahajjud-alarm-switch')));
    await settle(tester);
    expect(settings.tahajjud.alarmEnabled, isTrue);
    await tester.tap(find.byKey(const Key('tahajjud-offset-30')));
    await settle(tester);
    expect(settings.tahajjud.minutesBeforeFajr, 30);

    await tester.tap(find.byKey(const Key('start-guide')));
    await tester.pumpAndSettle();
    expect(find.text('তাহাজ্জুদ · ৪ রাকাত'), findsOneWidget);
    expect(find.textContaining('সেট ১ / ২'), findsOneWidget);
  });
}
