import 'dart:io';

import 'package:daily_islam_practice/data/duas.dart';
import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:daily_islam_practice/main.dart';
import 'package:daily_islam_practice/screens/dua/dua_detail_screen.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_screen.dart';
import 'package:daily_islam_practice/screens/namaz/namaz_steps_screen.dart';
import 'package:daily_islam_practice/services/audio_service.dart';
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
        'assets/audio/dua_subhanallah_female.mp3',
        'assets/audio/sub/x.mp3',
        'assets/fonts/Amiri-Regular.ttf',
      ]),
      {'namaz_sana', 'dua_subhanallah_female'},
    );
  });

  test('init reads the real bundle without crashing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AudioService.instance.init();
    final audio = AudioService.instance;
    expect(audio.hasAudio('namaz_fatiha'), isTrue);
    expect(audio.hasAudio('namaz_fatiha_female'), isTrue);
    expect(audio.hasAudio('namaz_niyyat'), isFalse);
  });

  test('every bundled file is a known id in one of the two voices', () {
    final ids = {
      for (final w in Waqt.values)
        for (final part in waqtInfo(w).parts)
          for (final s in stepsFor(waqtInfo(w), part)) s.id,
      for (final d in duas) d.id,
      for (final o in otherPrayers)
        if (o.duaId != null) o.duaId!,
    };
    final files = AudioService.idsFromAssets(
      Directory('assets/audio')
          .listSync()
          .map((f) => 'assets/audio/${f.uri.pathSegments.last}'),
    );
    for (final f in files) {
      final id = f.endsWith('_female') ? f.substring(0, f.length - 7) : f;
      expect(ids, contains(id), reason: '$f.mp3 matches no id');
    }
    // Every Dua tab dua has both voices.
    for (final d in duas) {
      expect(files, containsAll([d.id, '${d.id}_female']), reason: d.id);
    }
  });

  testWidgets('settings has no voice option', (tester) async {
    await tester.runAsync(setUpRepo);
    await tester.pumpWidget(const DailyIslamApp(home: NamazScreen()));
    await tester.tap(find.byKey(const Key('prayer-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('city-dhaka')), findsOneWidget);
    expect(find.text('কণ্ঠ'), findsNothing);
  });

  testWidgets('two buttons: পুরুষ and মহিলা; playing one stops the other', (
    tester,
  ) async {
    await tester.runAsync(setUpRepo);
    final audio = AudioService.instance;
    audio.available = {'namaz_sana', 'namaz_sana_female'};
    // No audio plugin in tests: only track which file would play.
    audio.dryRun = true;
    addTearDown(() => audio.dryRun = false);
    await tester.pumpWidget(
      DailyIslamApp(
        home: Scaffold(
          body: Center(child: AudioPlayButton(id: 'namaz_sana')),
        ),
      ),
    );
    expect(find.text('পুরুষ'), findsOneWidget);
    expect(find.text('মহিলা'), findsOneWidget);

    await tester.tap(find.byKey(const Key('play-namaz_sana_female')));
    await tester.pump();
    expect(audio.lastRequestedFile, 'namaz_sana_female');
    expect(audio.playingId.value, 'namaz_sana_female');
    expect(find.byIcon(Icons.pause), findsOneWidget);

    await tester.tap(find.byKey(const Key('play-namaz_sana')));
    await tester.pump();
    expect(audio.playingId.value, 'namaz_sana');
    expect(find.byIcon(Icons.pause), findsOneWidget);

    await tester.tap(find.byKey(const Key('play-namaz_sana')));
    await tester.pump();
    expect(audio.playingId.value, isNull);
    expect(find.byIcon(Icons.pause), findsNothing);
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

  testWidgets('each recitation line has its own পুরুষ/মহিলা buttons', (
    tester,
  ) async {
    await tester.runAsync(setUpRepo);
    AudioService.instance.available = {
      'namaz_takbir',
      'namaz_takbir_female',
      'namaz_jalsa',
    };
    final info = waqtInfo(Waqt.fajr);
    final jalsa = stepsFor(
      info,
      info.parts[1],
    ).firstWhere((s) => s.id == 'namaz_jalsa');
    await tester.pumpWidget(
      DailyIslamApp(
        home: Scaffold(
          body: SingleChildScrollView(child: StepCard(step: jalsa)),
        ),
      ),
    );
    // Rising takbir, রাব্বিগফিরলী, takbir into the second sijda.
    expect(find.byKey(const Key('play-namaz_takbir')), findsNWidgets(2));
    expect(find.byKey(const Key('play-namaz_takbir_female')), findsNWidgets(2));
    expect(find.byKey(const Key('play-namaz_jalsa')), findsOneWidget);
    expect(find.text('পুরুষ'), findsNWidgets(3));
    expect(opacityOf(tester, 'namaz_jalsa'), 1);
    expect(opacityOf(tester, 'namaz_jalsa_female'), lessThan(1));
  });

  test('repeated steps reuse one audio id', () {
    final info = waqtInfo(Waqt.dhuhr);
    final steps = stepsFor(info, info.parts[1]);
    expect(steps.where((s) => s.id == 'namaz_fatiha'), hasLength(4));
    expect(steps.where((s) => s.id == 'namaz_sijda'), hasLength(8));
  });
}
