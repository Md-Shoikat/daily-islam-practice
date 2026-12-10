import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/wazifa/tasbih_counter_screen.dart';
import 'package:daily_islam_practice/screens/wazifa/wazifa_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('home shows header, summary and wazifa card', (tester) async {
    final repo = await tester.runAsync(setUpRepo);
    await tester.runAsync(() => repo!.save(sampleWazifa()));
    await tester.pumpWidget(const DailyIslamApp(home: WazifaListScreen()));

    expect(find.text('আজকের ওজিফা'), findsOneWidget);
    expect(find.text('+ নতুন'), findsOneWidget);
    expect(find.text('আজকের মোট অগ্রগতি'), findsOneWidget);
    expect(find.text('০ / ১০ বার'), findsOneWidget); // 300 ÷ 30
    expect(find.text('১টির মধ্যে ০টি ওজিফা আজ সম্পূর্ণ'), findsOneWidget);
    expect(find.text('আস্তাগফিরুল্লাহ'), findsOneWidget);
    expect(find.text('আজ পড়তে হবে ১০ বার'), findsOneWidget);
    expect(find.text('৩০ দিন বাকি'), findsOneWidget);
  });

  testWidgets('counter counts, undoes and celebrates', (tester) async {
    final repo = await tester.runAsync(setUpRepo);
    await tester.runAsync(
      () => repo!.save(sampleWazifa(target: 3, days: 1)),
    );
    await tester.pumpWidget(
      const DailyIslamApp(home: TasbihCounterScreen(wazifaId: 'w1')),
    );
    expect(find.text('আজকের লক্ষ্য ৩'), findsOneWidget);
    expect(find.text('অর্থ: আমি আল্লাহর কাছে ক্ষমা চাই'), findsOneWidget);

    Future<void> tapAndSettle(Key key) async {
      await tester.tap(find.byKey(key));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }

    await tapAndSettle(const Key('tasbih-circle'));
    await tapAndSettle(const Key('tasbih-circle'));
    expect(find.text('২'), findsOneWidget);
    expect(find.text('বৃত্তে ট্যাপ করুন · আজ আরও ১ বার'), findsOneWidget);

    await tapAndSettle(const Key('undo'));
    expect(find.text('১'), findsOneWidget);

    await tapAndSettle(const Key('tasbih-circle'));
    await tapAndSettle(const Key('tasbih-circle'));
    expect(find.text('৩'), findsOneWidget);
    expect(find.text('আলহামদুলিল্লাহ! পুরো ওজিফা সম্পন্ন হয়েছে'),
        findsOneWidget);
    expect(repo!.getById('w1')!.totalDone, 3);
  });

  testWidgets('home renders in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final repo = await tester.runAsync(setUpRepo);
    await tester.runAsync(() => repo!.save(sampleWazifa()));
    await tester.pumpWidget(const DailyIslamApp(home: WazifaListScreen()));
    expect(tester.takeException(), isNull);
    expect(find.text('আজকের ওজিফা'), findsOneWidget);
  });
}
