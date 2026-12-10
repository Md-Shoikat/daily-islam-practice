import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/calendar/calendar_screen.dart';
import 'package:daily_islam_practice/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('calendar shows chips, month, legend and stats',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final key = dateKey(today());
    final repo = await tester.runAsync(setUpRepo);
    await tester.runAsync(() async {
      // Goal 10/day; today complete for "a", nothing for "b".
      await repo!.save(sampleWazifa(id: 'a', name: 'ক', counts: {key: 10}));
      await repo.save(sampleWazifa(id: 'b', name: 'খ'));
    });
    await tester.pumpWidget(const DailyIslamApp(home: CalendarScreen()));

    expect(find.text('সব ওজিফা'), findsOneWidget);
    expect(find.text('শনি'), findsOneWidget);
    expect(find.text('এই মাসে সম্পূর্ণ'), findsOneWidget);
    // Both wazifas: today is only partial → 0 complete, streak 0.
    expect(find.text('০ দিন'), findsOneWidget);

    // Filter to "ক": today complete → streak 1.
    await tester.tap(find.text('ক'));
    await tester.pump();
    expect(find.text('১ দিন'), findsOneWidget);

    BoxDecoration deco() => tester
        .widget<Container>(find.byKey(Key('day-$key')))
        .decoration! as BoxDecoration;
    expect(deco().color, const Color(0xFF1E7A55)); // green/700
  });
}
