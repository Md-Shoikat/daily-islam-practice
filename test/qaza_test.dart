import 'package:daily_islam_practice/data/cities.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/screens/namaz/other_prayer_screen.dart';
import 'package:daily_islam_practice/services/prayer_repository.dart';
import 'package:daily_islam_practice/services/prayer_times_service.dart';
import 'package:daily_islam_practice/services/qaza_repository.dart';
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

  test('estimate helper: days x 1 per prayer', () {
    expect(estimateMissedDays(years: 1), 365);
    expect(estimateMissedDays(months: 2), 60);
    expect(estimateMissedDays(years: 1, months: 2), 425);
  });

  group('repository', () {
    setUp(setUpRepo);

    test('owed, made up, undo, progress and history', () async {
      final q = QazaRepository.instance;
      final day = DateTime.utc(2026, 12, 10);
      expect(q.totalOwed, 0);
      expect(q.progress, 0);
      expect(await q.recordPrayed(QazaPrayer.fajr, day), isFalse);

      await q.addOwedToAll(10);
      await q.setOwed(QazaPrayer.witr, 4);
      expect(q.totalOwed, 54);

      expect(await q.recordPrayed(QazaPrayer.fajr, day), isTrue);
      await q.recordPrayed(QazaPrayer.fajr, day);
      await q.recordPrayed(QazaPrayer.isha, DateTime.utc(2026, 12, 9));
      expect(q.owed(QazaPrayer.fajr), 8);
      expect(q.totalDone, 3);
      expect(q.totalOwed, 51);
      expect(q.progress, closeTo(3 / 54, 1e-9));
      expect(q.prayedOn(day)[QazaPrayer.fajr], 2);
      expect(q.prayedCountOn(day), 2);
      expect(q.historyDays(), [day, DateTime.utc(2026, 12, 9)]);

      await q.undoPrayed(QazaPrayer.fajr, day);
      expect(q.owed(QazaPrayer.fajr), 9);
      expect(q.prayedOn(day)[QazaPrayer.fajr], 1);
      expect(q.totalDone, 2);
      // Nothing recorded for dhuhr that day: undo does nothing.
      await q.undoPrayed(QazaPrayer.dhuhr, day);
      expect(q.owed(QazaPrayer.dhuhr), 10);

      await q.setDailyGoal(3);
      expect(q.dailyGoal, 3);
    });

    test('add from the daily tracker only once per waqt and day', () async {
      final q = QazaRepository.instance;
      final day = DateTime.utc(2026, 12, 10);
      await q.addFromTracker(day, Waqt.maghrib);
      await q.addFromTracker(day, Waqt.maghrib);
      expect(q.owed(QazaPrayer.maghrib), 1);
      expect(q.wasAdded(day, Waqt.maghrib), isTrue);
      expect(q.wasAdded(day, Waqt.asr), isFalse);
    });
  });

  testWidgets('tracker: +১ with undo, estimate, goal, history', (tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    final q = QazaRepository.instance;
    await tester.runAsync(() => q.setOwed(QazaPrayer.fajr, 3));
    await tester.pumpWidget(
      const DailyIslamApp(home: OtherPrayerScreen(prayer: OtherPrayer.qaza)),
    );
    expect(find.byKey(const Key('makruh-warning')), findsOneWidget);
    expect(find.text('৩ ওয়াক্ত'), findsOneWidget);
    expect(find.text('বাকি ৩'), findsOneWidget);
    expect(find.text('এখনো কোনো কাযা আদায়ের হিসাব নেই।'), findsOneWidget);

    await tester.tap(find.byKey(const Key('qaza-done-fajr')));
    await settle(tester);
    expect(find.text('বাকি ২'), findsOneWidget);
    expect(find.text('ফজরের কাযা ১টি আদায় হলো'), findsOneWidget);
    expect(find.byKey(Key('qaza-history-${dateKey(today())}')), findsOneWidget);

    await tester.tap(find.text('ফিরিয়ে নিন'));
    await settle(tester);
    expect(find.text('বাকি ৩'), findsOneWidget);
    expect(q.totalDone, 0);

    await tester.tap(find.byKey(const Key('qaza-estimate')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('qaza-years')), '১');
    await tester.pump();
    await tester.tap(find.byKey(const Key('qaza-estimate-add')));
    await settle(tester);
    expect(q.owed(QazaPrayer.fajr), 368);
    expect(q.owed(QazaPrayer.witr), 365);

    await tester.tap(find.byKey(const Key('qaza-goal')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('qaza-goal-field')), '২');
    await tester.tap(find.byKey(const Key('number-save')));
    await settle(tester);
    expect(find.text('আজ: ০ / ২ ওয়াক্ত'), findsOneWidget);

    await tester.tap(find.byKey(const Key('qaza-edit-dhuhr')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('qaza-owed-field')), '12');
    await tester.tap(find.byKey(const Key('number-save')));
    await settle(tester);
    expect(q.owed(QazaPrayer.dhuhr), 12);

    await tester.tap(find.byKey(const Key('qaza-guide-witr')));
    await tester.pumpAndSettle();
    expect(find.text('বিতরের কাযা · ৩ রাকাত'), findsOneWidget);
  });

  testWidgets('daily tracker offers qaza for waqts that have ended', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    final d = today();
    final night = tz.TZDateTime(appLocation, d.year, d.month, d.day, 23);
    await tester.runAsync(
      () => PrayerRepository.instance.setRead(d, Waqt.dhuhr, true),
    );
    await tester.pumpWidget(
      DailyIslamApp(home: NamazScreen(clock: () => night)),
    );

    // Fajr, Asr, Maghrib ended unread; Dhuhr was read; Isha hasn't ended.
    expect(find.byKey(const Key('add-qaza-fajr')), findsOneWidget);
    expect(find.byKey(const Key('add-qaza-dhuhr')), findsNothing);
    expect(find.byKey(const Key('add-qaza-asr')), findsOneWidget);
    expect(find.byKey(const Key('add-qaza-maghrib')), findsOneWidget);
    expect(find.byKey(const Key('add-qaza-isha')), findsNothing);
    // 3 rows + the banner for yesterday's Isha.
    expect(find.text('কাযা তালিকায় যোগ করুন'), findsNWidgets(4));

    await tester.tap(find.byKey(const Key('add-qaza-asr')));
    await settle(tester);
    expect(QazaRepository.instance.owed(QazaPrayer.asr), 1);
    expect(find.byKey(const Key('qaza-added-asr')), findsOneWidget);
    expect(find.byKey(const Key('add-qaza-asr')), findsNothing);
    expect(find.text('আসরের নামাজ কাযা তালিকায় যোগ হয়েছে'), findsOneWidget);

    // Early morning: nothing has ended yet.
    final early = tz.TZDateTime(appLocation, d.year, d.month, d.day, 3);
    await tester.pumpWidget(
      DailyIslamApp(home: NamazScreen(clock: () => early)),
    );
    await tester.pumpAndSettle();
    expect(find.text('কাযা তালিকায় যোগ করুন'), findsNothing);
    expect(find.byKey(const Key('missed-isha-banner')), findsNothing);
  });

  testWidgets("after Fajr: yesterday's unticked Isha, with optional witr", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    final d = today();
    final yesterday = d.subtract(const Duration(days: 1));
    final q = QazaRepository.instance;
    final fajr = prayerTimesFor(d, cityById('dhaka')).fajr;

    // Before today's Fajr, yesterday's Isha waqt is still running.
    final before = fajr.subtract(const Duration(minutes: 5));
    await tester.pumpWidget(
      DailyIslamApp(home: NamazScreen(clock: () => before)),
    );
    expect(find.byKey(const Key('missed-isha-banner')), findsNothing);

    // Fresh install (nothing ever ticked): no banner even after Fajr.
    final after = fajr.add(const Duration(minutes: 5));
    await tester.pumpWidget(
      DailyIslamApp(home: NamazScreen(clock: () => after)),
    );
    await tester.pumpAndSettle();
    expect(PrayerRepository.instance.hasAnyRecord, isFalse);
    expect(find.byKey(const Key('missed-isha-banner')), findsNothing);

    // Once something has been ticked (any day), the banner shows.
    await tester.runAsync(
      () => PrayerRepository.instance.setRead(
        d.subtract(const Duration(days: 3)),
        Waqt.fajr,
        true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('missed-isha-banner')), findsOneWidget);

    // Cancel adds nothing.
    await tester.tap(find.byKey(const Key('add-qaza-isha-yesterday')));
    await tester.pumpAndSettle();
    expect(find.text('বিতরও কি পড়া হয়নি?'), findsOneWidget);
    await tester.tap(find.text('বাতিল'));
    await settle(tester);
    expect(q.totalOwed, 0);

    await tester.tap(find.byKey(const Key('add-qaza-isha-yesterday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('qaza-witr-check')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('qaza-isha-add')));
    await settle(tester);
    expect(q.owed(QazaPrayer.isha), 1);
    expect(q.owed(QazaPrayer.witr), 1);
    expect(q.wasAdded(yesterday, Waqt.isha), isTrue);
    expect(
      find.text('এশার নামাজ ও বিতর কাযা তালিকায় যোগ হয়েছে'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('missed-isha-banner')), findsNothing);
  });

  testWidgets('Isha without witr; "পড়েছিলাম" hides the banner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    final d = today();
    final yesterday = d.subtract(const Duration(days: 1));
    final prayers = PrayerRepository.instance;
    final q = QazaRepository.instance;
    final noon = tz.TZDateTime(appLocation, d.year, d.month, d.day, 12);
    // The banner only shows once something has been ticked.
    await tester.runAsync(() => prayers.setRead(d, Waqt.fajr, true));
    await tester.pumpWidget(
      DailyIslamApp(home: NamazScreen(clock: () => noon)),
    );

    await tester.tap(find.byKey(const Key('isha-was-read')));
    await settle(tester);
    expect(prayers.isRead(yesterday, Waqt.isha), isTrue);
    expect(find.byKey(const Key('missed-isha-banner')), findsNothing);
    expect(q.totalOwed, 0);

    // Untick again, then add Isha alone (checkbox left off).
    await tester.runAsync(() => prayers.setRead(yesterday, Waqt.isha, false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-qaza-isha-yesterday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('qaza-isha-add')));
    await settle(tester);
    expect(q.owed(QazaPrayer.isha), 1);
    expect(q.owed(QazaPrayer.witr), 0);
    expect(find.text('এশার নামাজ কাযা তালিকায় যোগ হয়েছে'), findsOneWidget);
  });
}
