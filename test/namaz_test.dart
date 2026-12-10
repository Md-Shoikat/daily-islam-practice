import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/services/prayer_repository.dart';
import 'package:daily_islam_practice/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  group('namaz content', () {
    test('16 steps with unique ids, numbered in order', () {
      expect(namazSteps, hasLength(16));
      expect(namazSteps.map((s) => s.id).toSet(), hasLength(16));
      for (var i = 0; i < 16; i++) {
        expect(namazSteps[i].number, i + 1);
      }
    });

    test('Hanafi rakat totals', () {
      expect(waqtInfo(Waqt.fajr).totalRakats, 4);
      expect(waqtInfo(Waqt.dhuhr).totalRakats, 12);
      expect(waqtInfo(Waqt.asr).totalRakats, 8);
      expect(waqtInfo(Waqt.maghrib).totalRakats, 7);
      expect(waqtInfo(Waqt.isha).totalRakats, 17);
      expect(waqtInfo(Waqt.maghrib).fardRakats, 3);
    });

    test('step 2 is marked optional', () {
      expect(namazSteps[1].badge, 'ঐচ্ছিক — আলেমের মত নিন');
    });
  });

  test('prayer repository stores per day', () async {
    await setUpRepo();
    final repo = PrayerRepository.instance;
    final day = DateTime.utc(2026, 12, 10);
    await repo.toggle(day, Waqt.fajr);
    await repo.toggle(day, Waqt.isha);
    expect(repo.readOn(day), {Waqt.fajr, Waqt.isha});
    expect(repo.countOn(DateTime.utc(2026, 12, 9)), 0);
    await repo.toggle(day, Waqt.fajr);
    expect(repo.readOn(day), {Waqt.isha});
  });

  testWidgets('namaz tab: tick a prayer, open detail and step guide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));

    expect(find.text('০ / ৫ ওয়াক্ত'), findsOneWidget);
    expect(find.text('এই সপ্তাহ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prayer-check-fajr')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('১ / ৫ ওয়াক্ত'), findsOneWidget);
    expect(find.textContaining('আলহামদুলিল্লাহ, পড়া হয়েছে'), findsOneWidget);
    expect(PrayerRepository.instance.isRead(today(), Waqt.fajr), isTrue);

    // Row tap (not the checkbox) opens the detail.
    await tester.tap(find.text('ফজর'));
    await tester.pumpAndSettle();
    expect(find.text('ফজরের নামাজ'), findsOneWidget);
    expect(find.text('মোট ৪ রাকাত — এই ক্রমে পড়ুন'), findsOneWidget);
    expect(find.text('মুয়াক্কাদা · আগে'), findsOneWidget);
    expect(find.text('পড়া হয়েছে ✓'), findsOneWidget);
    expect(find.text(draftNote), findsOneWidget);
    expect(find.byKey(const Key('open-steps')), findsNothing);
    expect(find.text('নিয়ম দেখুন ›'), findsNWidgets(2));
    // "নামাজের পরের আমল" sits above the rakat cards.
    expect(
      tester.getTopLeft(find.byKey(const Key('after-prayer-amal'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('rakat-part-0'))).dy),
    );

    // Tap the fard card (2nd part of Fajr).
    await tester.tap(find.byKey(const Key('rakat-part-1')));
    await tester.pumpAndSettle();
    expect(find.text('ফজর · ফরজ ২ রাকাত'), findsOneWidget);
    expect(find.text('ধাপ ১ / ১৬'), findsOneWidget);
    expect(find.text(draftNote), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-step')));
    await tester.pumpAndSettle();
    expect(find.text('ধাপ ২ / ১৬'), findsOneWidget);
    expect(find.text('ঐচ্ছিক — আলেমের মত নিন'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prev-step')));
    await tester.pumpAndSettle();
    expect(find.text('ধাপ ১ / ১৬'), findsOneWidget);
  });
}
