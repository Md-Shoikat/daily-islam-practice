import 'package:daily_islam_practice/data/duas.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/dua/dua_detail_screen.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_steps_screen.dart';
import 'package:daily_islam_practice/services/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  tearDown(() => AudioService.instance.available = {});

  test('ids come only from assets/audio/<id>.mp3', () {
    expect(
      AudioService.idsFromAssets([
        'assets/audio/README.md',
        'assets/audio/namaz_sana.mp3',
        'assets/audio/dua_subhanallah.mp3',
        'assets/audio/sub/x.mp3',
        'assets/fonts/Amiri-Regular.ttf',
      ]),
      {'namaz_sana', 'dua_subhanallah'},
    );
  });

  test('init reads the real bundle without crashing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AudioService.instance.init();
    // The repo ships no mp3 files yet.
    expect(AudioService.instance.hasAudio('namaz_niyyat'), isFalse);
  });

  double opacityOf(WidgetTester tester, String id) {
    final o = find.ancestor(
      of: find.byKey(Key('play-$id')),
      matching: find.byType(Opacity),
    );
    return o.evaluate().isEmpty ? 1 : tester.widget<Opacity>(o.first).opacity;
  }

  testWidgets('play button is always shown; dimmed without audio', (
    tester,
  ) async {
    await tester.runAsync(setUpRepo);
    AudioService.instance.available = {'namaz_niyyat'};
    await tester.pumpWidget(
      DailyIslamApp(
        home: NamazStepsScreen.forWaqt(waqt: Waqt.fajr, partIndex: 1),
      ),
    );
    expect(find.byKey(const Key('play-namaz_niyyat')), findsOneWidget);
    expect(opacityOf(tester, 'namaz_niyyat'), 1);

    await tester.tap(find.byKey(const Key('next-step')));
    await tester.pumpAndSettle();
    final missing = find.byKey(const Key('play-namaz_jaynamaz_dua'));
    expect(missing, findsOneWidget);
    expect(opacityOf(tester, 'namaz_jaynamaz_dua'), lessThan(1));

    await tester.tap(missing);
    await tester.pump();
    expect(find.text('এই অংশের অডিও শীঘ্রই আসছে'), findsOneWidget);
  });

  testWidgets('dua detail shows the dimmed button too', (tester) async {
    await tester.runAsync(setUpRepo);
    AudioService.instance.available = {};
    final dua = duas.first;
    await tester.pumpWidget(DailyIslamApp(home: DuaDetailScreen(dua: dua)));
    final button = find.byKey(Key('play-${dua.id}'));
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(find.text('এই অংশের অডিও শীঘ্রই আসছে'), findsOneWidget);
  });

  test('repeated steps reuse one audio id', () {
    final info = waqtInfo(Waqt.dhuhr);
    final steps = stepsFor(info, info.parts[1]);
    expect(steps.where((s) => s.id == 'namaz_fatiha'), hasLength(4));
    expect(steps.where((s) => s.id == 'namaz_sijda'), hasLength(8));
  });
}
