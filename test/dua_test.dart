import 'package:daily_islam_practice/data/duas.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/dua/dua_list_screen.dart';
import 'package:daily_islam_practice/services/wazifa_repository.dart';
import 'package:daily_islam_practice/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  test('duas have unique ids and pass the wazifa validators', () {
    expect(duas.map((d) => d.id).toSet(), hasLength(duas.length));
    for (final d in duas) {
      expect(validateName(d.name), isNull, reason: d.id);
      expect(validateArabic(d.arabic), isNull, reason: d.id);
      expect(validateMeaning(d.meaning), isNull, reason: d.id);
      expect(d.hasFazilat, isFalse, reason: 'fazilat must stay empty');
    }
  });

  testWidgets('dua detail adds a pre-filled wazifa', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: DuaListScreen()));

    expect(find.text('আস্তাগফিরুল্লাহ'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dua-dua_astaghfirullah')));
    await tester.pumpAndSettle();

    expect(find.text('উচ্চারণ'), findsOneWidget);
    expect(find.text('আমি আল্লাহর কাছে ক্ষমা চাই।'), findsOneWidget);
    expect(find.byKey(const Key('fazilat')), findsNothing);

    await tester.tap(find.byKey(const Key('add-as-wazifa')));
    await tester.pumpAndSettle();
    expect(find.text('নতুন ওজিফা'), findsOneWidget);
    final arabicField = tester.widget<TextFormField>(
      find.byKey(const Key('field-arabic')),
    );
    expect(arabicField.controller!.text, 'أَسْتَغْفِرُ اللّٰهَ');

    await tester.enterText(find.byKey(const Key('field-target')), '১০০');
    await tester.enterText(find.byKey(const Key('field-days')), '১০');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('ওজিফা হিসেবে যোগ হয়েছে'), findsOneWidget);
    final saved = WazifaRepository.instance.getAll().single;
    expect(saved.name, 'আস্তাগফিরুল্লাহ');
    expect(saved.arabicText, 'أَسْتَغْفِرُ اللّٰهَ');
    expect(saved.meaning, 'আমি আল্লাহর কাছে ক্ষমা চাই।');
    expect(saved.targetCount, 100);
  });
}
