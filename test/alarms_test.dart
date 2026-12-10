import 'package:daily_islam_practice/data/cities.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/models/alarm_settings.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/services/alarm_scheduler.dart';
import 'package:daily_islam_practice/services/prayer_times_service.dart';
import 'package:daily_islam_practice/services/settings_repository.dart';
import 'package:daily_islam_practice/utils/bangla.dart';
import 'package:daily_islam_practice/utils/dates.dart';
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

  test('settings defaults: Dhaka, all alarms off, default sound', () async {
    await setUpRepo();
    final s = SettingsRepository.instance;
    expect(s.city.name, 'ঢাকা');
    expect(s.alarms.values.every((a) => !a.enabled), isTrue);
    expect(s.alarmSound, AlarmSound.standard);
    await s.setAlarm(
      Waqt.asr,
      const WaqtAlarm(enabled: true, mode: AlarmMode.tenMinAfter),
    );
    expect(s.alarmFor(Waqt.asr).mode, AlarmMode.tenMinAfter);
  });

  test('notification text', () {
    final t = prayerTimesFor(DateTime.utc(2026, 12, 10), cityById('dhaka'));
    final a = PlannedAlarm(
      id: 1,
      waqt: Waqt.fajr,
      mode: AlarmMode.twentyMinBeforeEnd,
      time: t.sunrise.subtract(const Duration(minutes: 20)),
      waqtStart: t.fajr,
      waqtEnd: t.sunrise,
    );
    expect(AlarmScheduler.alarmTitle(a), 'ফজরের নামাজের সময়');
    expect(
      AlarmScheduler.alarmBody(a),
      'ফজরের ওয়াক্ত ২০ মিনিট পর শেষ হবে (${bnTime(t.sunrise)})',
    );
  });

  testWidgets('namaz rows show start times; bell toggles the alarm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));

    final times = prayerTimesFor(today(), cityById('dhaka'));
    expect(find.text('ঢাকা · আজকের সময়সূচি'), findsOneWidget);
    expect(find.textContaining(bnTime(times.fajr)), findsOneWidget);
    expect(find.byTooltip('অ্যালার্ম বন্ধ'), findsNWidgets(5));

    await tester.tap(find.byKey(const Key('bell-asr')));
    await settle(tester);
    expect(SettingsRepository.instance.alarmFor(Waqt.asr).enabled, isTrue);
    expect(find.byTooltip('অ্যালার্ম চালু'), findsOneWidget);

    // Changing the city updates the times.
    await tester.tap(find.byKey(const Key('prayer-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('city-sylhet')));
    await settle(tester);
    await tester.tap(find.byTooltip('ফিরে যান'));
    await tester.pumpAndSettle();
    expect(find.text('সিলেট · আজকের সময়সূচি'), findsOneWidget);
  });

  testWidgets('waqt detail: start time, alarm switch and mode', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));
    await tester.tap(find.text('মাগরিব'));
    await tester.pumpAndSettle();

    final times = prayerTimesFor(today(), cityById('dhaka'));
    expect(
      tester.widget<Text>(find.byKey(const Key('waqt-start'))).data,
      bnTime(times.maghrib),
    );
    expect(find.text('অ্যালার্ম'), findsOneWidget);

    await tester.tap(find.byKey(const Key('alarm-switch')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('alarm-mode-twentyMinBeforeEnd')));
    await settle(tester);

    final a = SettingsRepository.instance.alarmFor(Waqt.maghrib);
    expect(a.enabled, isTrue);
    expect(a.mode, AlarmMode.twentyMinBeforeEnd);
    // Mode chip shows Isha start − 20 min.
    expect(
      find.text(
        bnTime(
          tz.TZDateTime.from(
            times.isha,
            appLocation,
          ).subtract(const Duration(minutes: 20)),
        ),
      ),
      findsOneWidget,
    );
  });
}
