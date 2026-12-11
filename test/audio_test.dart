import 'package:daily_islam_practice/data/duas.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/dua/dua_detail_screen.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_steps_screen.dart';
import 'package:daily_islam_practice/services/audio_service.dart';
import 'package:daily_islam_practice/services/settings_repository.dart';
import 'package:daily_islam_practice/models/voice.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/widgets/audio_play_button.dart';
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
    final audio = AudioService.instance;
    // Both voices are bundled for e.g. Fatiha; niyyat has no recitation.
    expect(audio.fileFor('namaz_fatiha', Voice.male), 'namaz_fatiha');
    expect(audio.fileFor('namaz_fatiha', Voice.female), 'namaz_fatiha_female');
    expect(audio.hasAudio('namaz_niyyat'), isFalse);
  });

  test('voice: chosen file, else the other voice, else none', () {
    final audio = AudioService.instance;
    audio.available = {'a', 'b_female', 'c', 'c_female'};
    expect(audio.fileFor('c', Voice.male), 'c');
    expect(audio.fileFor('c', Voice.female), 'c_female');
    expect(audio.fileFor('a', Voice.female), 'a');
    expect(audio.fileFor('b', Voice.male), 'b_female');
    expect(audio.fileFor('d', Voice.male), isNull);
    expect(audio.hasAudio('b'), isTrue);
    expect(audio.hasAudio('d'), isFalse);
    expect(AudioService.idsFromAssets(['assets/audio/x_female.mp3']), {
      'x_female',
    });
  });

  test('voice setting: default পুরুষ, saved', () async {
    await setUpRepo();
    final s = SettingsRepository.instance;
    expect(s.voice, Voice.male);
    await s.setVoice(Voice.female);
    expect(s.voice, Voice.female);
  });

  testWidgets('settings: pick মহিলা; play uses the female file', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpRepo);
    AudioService.instance.available = {'namaz_sana', 'namaz_sana_female'};
    // No audio plugin in tests: only resolve which file would play.
    AudioService.instance.dryRun = true;
    addTearDown(() => AudioService.instance.dryRun = false);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));
    await tester.tap(find.byKey(const Key('prayer-settings')));
    await tester.pumpAndSettle();
    expect(find.text('কণ্ঠ'), findsOneWidget);
    expect(find.byKey(const Key('city-dhaka')), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.byKey(const Key('voice-male'))).selected,
      isTrue,
    );
    await tester.tap(find.byKey(const Key('voice-female')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(SettingsRepository.instance.voice, Voice.female);

    // Fresh tree (the settings route would otherwise stay on top).
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      DailyIslamApp(
        home: Scaffold(
          body: Center(child: AudioPlayButton(id: 'namaz_sana')),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('play-namaz_sana')));
    await tester.pump();
    expect(AudioService.instance.lastRequestedFile, 'namaz_sana_female');
    await AudioService.instance.stop();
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
