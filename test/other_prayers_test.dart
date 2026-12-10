import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_steps_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  tasbihCounterTests();

  group('content', () {
    test('five other prayers in order', () {
      expect(otherPrayers.map((o) => o.name), [
        'তাহাজ্জুদ',
        'ইস্তিখারা',
        'সালাতুল হাজত',
        'সালাতুত তাসবীহ',
        'কাযা নামাজ',
      ]);
      expect(otherPrayerInfo(OtherPrayer.qaza).warning, makruhQazaWarning);
      expect(otherPrayerInfo(OtherPrayer.hajat).warning, makruhNaflWarning);
    });

    test('items the doc marks "আলেমের মত নিন" carry the note', () {
      expect(
        otherPrayerInfo(OtherPrayer.hajat).duaBadge,
        contains(askAlimBadge),
      );
      expect(otherPrayerInfo(OtherPrayer.tasbih).badge, contains(askAlimBadge));
      expect(otherPrayerInfo(OtherPrayer.istikhara).duaBadge, isNull);
    });

    test('istikhara and hajat: 2 nafl rakats then the dua', () {
      final ist = otherPrayerSteps(OtherPrayer.istikhara);
      expect(ist.first.note, contains('আমি দুই রাকাত ইস্তিখারার নামাজ'));
      expect(ist.last.id, 'dua_istikhara');
      expect(ist[ist.length - 2].id, 'namaz_salam');
      expect(ist.last.rakatLabel, '২য় রাকাত · নামাজের পর');

      final hajat = otherPrayerSteps(OtherPrayer.hajat);
      expect(hajat.last.id, 'dua_hajat');
      expect(hajat.last.badge, contains(askAlimBadge));
    });

    test('tahajjud is a 2-rakat nafl set ending with own-language dua', () {
      final s = otherPrayerSteps(OtherPrayer.tahajjud);
      expect(s, hasLength(24));
      expect(s.last.id, 'namaz_salam');
      expect(s.last.note, contains('নিজের ভাষায় দোয়া'));
    });

    test('salatut tasbih: 4 rakats, 7 positions, 75 per rakat', () {
      final s = otherPrayerSteps(OtherPrayer.tasbih);
      for (var r = 1; r <= 4; r++) {
        final counted = s.where((e) => e.rakat == r && e.tasbihTarget != null);
        expect(counted, hasLength(7), reason: 'rakat $r');
        expect(
          counted.fold<int>(0, (t, e) => t + e.tasbihTarget!),
          75,
          reason: 'rakat $r',
        );
        expect(counted.first.tasbihTarget, 15);
      }
      // Rakat 1 and 3 start with sana; the 15 come after it.
      final sana = [
        for (final e in s)
          if (e.id == 'namaz_sana') e.rakat,
      ];
      expect(sana, [1, 3]);
      final i = s.indexWhere((e) => e.rakat == 2 && e.tasbihTarget == 15);
      expect(s[i + 1].id, 'namaz_bismillah');
      // Without the flag no step carries a target.
      expect(
        otherPrayerSteps(OtherPrayer.hajat)
            .where((e) => e.tasbihTarget != null),
        isEmpty,
      );
    });

    test('qaza guides use fard / witr rules and the qaza niyyat', () {
      expect(
        qazaNiyyatText(qazaInfo(QazaPrayer.fajr)),
        'আমার জিম্মায় থাকা প্রথম ফজরের কাযা নামাজ আদায় করছি।',
      );
      final dhuhr = qazaSteps(QazaPrayer.dhuhr);
      expect(dhuhr, hasLength(39));
      expect(dhuhr.first.note, contains('যোহরের কাযা'));
      final witr = qazaSteps(QazaPrayer.witr);
      expect(witr.where((e) => e.id == 'namaz_dua_qunut'), hasLength(1));
      expect(qazaForWaqt(Waqt.maghrib), QazaPrayer.maghrib);
    });
  });

  testWidgets('namaz tab lists other prayers; detail opens the guide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));

    expect(find.text('অন্যান্য নামাজ'), findsOneWidget);
    for (final o in OtherPrayer.values) {
      expect(find.byKey(Key('other-${o.name}')), findsOneWidget);
    }

    await tester.tap(find.byKey(const Key('other-hajat')));
    await tester.pumpAndSettle();
    expect(find.text('সালাতুল হাজত'), findsOneWidget);
    expect(find.text(draftNote), findsOneWidget);
    expect(find.byKey(const Key('makruh-warning')), findsOneWidget);
    expect(find.byKey(const Key('dua-badge')), findsOneWidget);
    expect(find.byKey(const Key('play-dua_hajat')), findsOneWidget);

    await tester.tap(find.byKey(const Key('start-guide')));
    await tester.pumpAndSettle();
    expect(find.text('সালাতুল হাজত · ২ রাকাত'), findsOneWidget);
    expect(find.text('ধাপ ১ / ২৫'), findsOneWidget);
  });

  testWidgets('sets: last step moves to the next 2 rakats', (tester) async {
    await tester.runAsync(setUpRepo);
    final steps = otherPrayerSteps(OtherPrayer.tahajjud);
    await tester.pumpWidget(
      DailyIslamApp(
        home: NamazStepsScreen(
          title: 'তাহাজ্জুদ · ৪ রাকাত',
          steps: steps,
          sets: 2,
          initialStep: steps.length - 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('পরের ২ রাকাত'), findsOneWidget);
    expect(find.textContaining('সেট ১ / ২'), findsOneWidget);
    await tester.tap(find.byKey(const Key('next-step')));
    await tester.pumpAndSettle();
    expect(find.text('ধাপ ১ / ২৪'), findsOneWidget);
    expect(find.textContaining('সেট ২ / ২'), findsOneWidget);

    final last = find.byKey(const Key('next-step'));
    expect(find.text('পরের ধাপ'), findsOneWidget);
    expect(last, findsOneWidget);
  });
}

void tasbihCounterTests() {
  testWidgets('salatut tasbih: count per position, vibrate, rakat total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate' && call.arguments == null) {
          haptics.add('vibrate');
        }
        return null;
      },
    );
    final steps = otherPrayerSteps(OtherPrayer.tasbih);
    final first = steps.indexWhere((s) => s.tasbihTarget == 15);
    final second = steps.indexWhere((s) => s.tasbihTarget == 10);
    await tester.pumpWidget(
      DailyIslamApp(
        home: NamazStepsScreen(
          title: 'সালাতুত তাসবীহ · ৪ রাকাত',
          steps: steps,
          initialStep: first,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('০ / ১৫ বার'), findsOneWidget);
    expect(find.text('এই রাকাতে মোট: ০ / ৭৫'), findsOneWidget);

    final counter = find.byKey(const Key('tasbih-step-counter'));
    for (var i = 0; i < 16; i++) {
      await tester.tap(counter);
      await tester.pump();
    }
    expect(find.text('১৫ / ১৫ বার'), findsOneWidget);
    expect(find.text('এই রাকাতে মোট: ১৫ / ৭৫'), findsOneWidget);
    expect(haptics, ['vibrate']);

    // Next position starts again from 0; the rakat total carries on.
    for (var i = first; i < second; i++) {
      await tester.tap(find.byKey(const Key('next-step')));
      await tester.pumpAndSettle();
    }
    expect(find.text('০ / ১০ বার'), findsOneWidget);
    await tester.tap(counter);
    await tester.tap(counter);
    await tester.pump();
    expect(find.text('২ / ১০ বার'), findsOneWidget);
    expect(find.text('এই রাকাতে মোট: ১৭ / ৭৫'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tasbih-step-reset')));
    await tester.pump();
    expect(find.text('০ / ১০ বার'), findsOneWidget);
    expect(find.text('এই রাকাতে মোট: ১৫ / ৭৫'), findsOneWidget);
  });
}
