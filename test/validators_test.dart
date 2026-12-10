import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/wazifa/wazifa_form_screen.dart';
import 'package:daily_islam_practice/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('validateName', () {
    test('required', () {
      expect(validateName(''), 'নাম লিখুন');
      expect(validateName('   '), 'নাম লিখুন');
    });
    test('max 40 user-visible characters', () {
      expect(validateName('ক' * 40), isNull);
      expect(validateName('ক' * 41), isNotNull);
      // A conjunct (ক্ষ = 3 code points) counts as one character.
      expect(validateName('ক্ষ' * 40), isNull);
    });
  });

  group('validateTarget', () {
    test('range 1 to 1,000,000', () {
      expect(validateTarget('1'), isNull);
      expect(validateTarget('১০০০০০০'), isNull);
      expect(validateTarget('0'), isNotNull);
      expect(validateTarget('1000001'), isNotNull);
    });
    test('needs a number', () {
      expect(validateTarget(''), 'লক্ষ্য লিখুন');
      expect(validateTarget('abc'), 'লক্ষ্য শুধু সংখ্যায় লিখুন');
    });
  });

  group('validatePeriod', () {
    test('range 1 to 365', () {
      expect(validatePeriod('১'), isNull);
      expect(validatePeriod('365'), isNull);
      expect(validatePeriod('0'), isNotNull);
      expect(validatePeriod('366'), isNotNull);
    });
  });

  group('validateArabic', () {
    test('optional', () {
      expect(validateArabic(''), isNull);
    });
    test('accepts Arabic letters, harakat and spaces', () {
      expect(validateArabic('أَسْتَغْفِرُ اللّٰهَ'), isNull);
      expect(validateArabic('لَا إِلٰهَ إِلَّا اللّٰهُ'), isNull);
      expect(validateArabic('سُبْحَانَ رَبِّيَ الْأَعْلَىٰ'), isNull);
    });
    test('rejects other scripts, digits and punctuation', () {
      const msg = 'শুধু আরবি অক্ষর লিখুন';
      expect(validateArabic('Allah'), msg);
      expect(validateArabic('আল্লাহ'), msg);
      expect(validateArabic('الله 1'), msg);
      expect(validateArabic('الله ١'), msg);
      expect(validateArabic('الله!'), msg);
    });
  });

  testWidgets('form shows Bangla errors under each field', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const DailyIslamApp(home: WazifaFormScreen()),
    );
    await tester.enterText(find.byKey(const Key('field-arabic')), 'abc');
    await tester.enterText(find.byKey(const Key('field-target')), '0');
    await tester.enterText(find.byKey(const Key('field-days')), '400');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();

    expect(find.text('নাম লিখুন'), findsOneWidget);
    expect(find.text('শুধু আরবি অক্ষর লিখুন'), findsOneWidget);
    expect(find.text('লক্ষ্য ১ থেকে ১০,০০,০০০ এর মধ্যে হতে হবে'),
        findsOneWidget);
    expect(find.text('দিন ১ থেকে ৩৬৫ এর মধ্যে হতে হবে'), findsOneWidget);
  });
}
