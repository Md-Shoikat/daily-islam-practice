import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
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

  testWidgets('play button only for steps that have audio', (tester) async {
    await tester.runAsync(setUpRepo);
    AudioService.instance.available = {'namaz_niyyat'};
    await tester.pumpWidget(
      const DailyIslamApp(
        home: NamazStepsScreen(waqt: Waqt.fajr, partIndex: 1),
      ),
    );
    expect(find.byKey(const Key('play-namaz_niyyat')), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-step')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('play-namaz_jaynamaz_dua')), findsNothing);
  });
}
