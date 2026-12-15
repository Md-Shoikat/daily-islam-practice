import 'package:daily_islam_practice/data/namaz_content.dart';
import 'package:flutter_test/flutter_test.dart';

List<NamazStep> _steps(Waqt w, int part) =>
    stepsFor(waqtInfo(w), waqtInfo(w).parts[part]);

/// Rakats in which a step with [id] appears (outside the sittings).
List<int> _rakatsWith(List<NamazStep> steps, String id) => [
  for (final s in steps)
    if (s.id == id && !s.rakatLabel.contains('বৈঠক')) s.rakat,
];

List<String> _sitting(List<NamazStep> steps, String name) => [
  for (final s in steps)
    if (s.rakatLabel.endsWith(name)) s.id,
];

const _end = [
  'namaz_tashahhud',
  'namaz_durood',
  'namaz_dua_masura',
  'namaz_salam',
];

void main() {
  test('parts carry the right kind', () {
    expect(waqtInfo(Waqt.fajr).parts[1].kind, PrayerKind.fard);
    expect(waqtInfo(Waqt.dhuhr).parts[0].kind, PrayerKind.sunnatMuakkadah);
    expect(waqtInfo(Waqt.asr).parts[0].kind, PrayerKind.sunnatGhairMuakkadah);
    expect(waqtInfo(Waqt.isha).parts[4].kind, PrayerKind.witr);
    expect(waqtInfo(Waqt.isha).parts[4].title, 'বিতর');
  });

  test('niyyat text is built from the part', () {
    final isha = waqtInfo(Waqt.isha);
    expect(
      niyyatText(isha, isha.parts[0]),
      'আমি এশার চার রাকাত সুন্নত নামাজ আল্লাহর জন্য কিবলামুখী হয়ে আদায় '
      'করছি।',
    );
    final steps = _steps(Waqt.fajr, 1);
    expect(steps.first.title, 'নিয়ত');
    expect(steps.first.note, contains('আমি ফজরের দুই রাকাত ফরজ নামাজ'));
  });

  test('fard 2 (Fajr)', () {
    final s = _steps(Waqt.fajr, 1);
    expect(s.map((e) => e.id), [
      'namaz_niyyat',
      'namaz_jaynamaz_dua',
      'namaz_takbir',
      'namaz_sana',
      'namaz_auzu_bismillah',
      'namaz_fatiha',
      'namaz_surah',
      'namaz_ruku',
      'namaz_ruku_rising',
      'namaz_sijda',
      'namaz_jalsa',
      'namaz_sijda',
      'namaz_bismillah',
      'namaz_fatiha',
      'namaz_surah',
      'namaz_ruku',
      'namaz_ruku_rising',
      'namaz_sijda',
      'namaz_jalsa',
      'namaz_sijda',
      ..._end,
    ]);
    expect([for (final e in s) e.number], List.generate(24, (i) => i + 1));
    expect(s[1].badge, optionalBadge);
    expect(s[13].rakatLabel, '২য় রাকাত');
    expect(_sitting(s, 'প্রথম বৈঠক'), isEmpty);
  });

  test('fard 3 (Maghrib): surah only in rakat 1-2, short first sitting', () {
    final s = _steps(Waqt.maghrib, 0);
    expect(s, hasLength(32));
    expect(_rakatsWith(s, 'namaz_surah'), [1, 2]);
    expect(_rakatsWith(s, 'namaz_fatiha'), [1, 2, 3]);
    expect(_rakatsWith(s, 'namaz_sana'), [1]);
    expect(_sitting(s, 'প্রথম বৈঠক'), ['namaz_tashahhud']);
    expect(s.sublist(s.length - 4).map((e) => e.id), _end);
    expect(s.last.rakatLabel, '৩য় রাকাত · শেষ বৈঠক');
  });

  test('fard 4 (Dhuhr)', () {
    final s = _steps(Waqt.dhuhr, 1);
    expect(s, hasLength(39));
    expect(_rakatsWith(s, 'namaz_surah'), [1, 2]);
    expect(_rakatsWith(s, 'namaz_bismillah'), [2, 3, 4]);
    expect(_sitting(s, 'প্রথম বৈঠক'), ['namaz_tashahhud']);
    final fatiha4 = s.lastWhere((e) => e.id == 'namaz_fatiha');
    expect(fatiha4.rakat, 4);
    expect(fatiha4.note, contains('অন্য সূরা নেই'));
  });

  test('sunnat muakkadah 4 (before Dhuhr)', () {
    final s = _steps(Waqt.dhuhr, 0);
    expect(s, hasLength(41));
    expect(_rakatsWith(s, 'namaz_surah'), [1, 2, 3, 4]);
    expect(_rakatsWith(s, 'namaz_sana'), [1]);
    expect(_sitting(s, 'প্রথম বৈঠক'), ['namaz_tashahhud']);
  });

  test('sunnat ghair muakkadah 4 (before Asr)', () {
    final s = _steps(Waqt.asr, 0);
    expect(s, hasLength(44));
    expect(_rakatsWith(s, 'namaz_surah'), [1, 2, 3, 4]);
    expect(_rakatsWith(s, 'namaz_sana'), [1, 3]);
    expect(_rakatsWith(s, 'namaz_auzu_bismillah'), [1, 3]);
    expect(_rakatsWith(s, 'namaz_bismillah'), [2, 4]);
    expect(_sitting(s, 'প্রথম বৈঠক'), [
      'namaz_tashahhud',
      'namaz_durood',
      'namaz_dua_masura',
    ]);
    expect(_sitting(s, 'শেষ বৈঠক'), _end);
  });

  test('witr 3: takbir + Dua Qunut in rakat 3 before ruku', () {
    final s = _steps(Waqt.isha, 4);
    expect(s, hasLength(35));
    expect(_rakatsWith(s, 'namaz_surah'), [1, 2, 3]);
    expect(_sitting(s, 'প্রথম বৈঠক'), ['namaz_tashahhud']);
    final qunut = s.indexWhere((e) => e.id == 'namaz_dua_qunut');
    expect(s[qunut].rakat, 3);
    expect(s[qunut].rakatLabel, '৩য় রাকাত');
    expect(s.sublist(qunut - 3, qunut + 2).map((e) => e.id), [
      'namaz_fatiha',
      'namaz_surah',
      'namaz_takbir',
      'namaz_dua_qunut',
      'namaz_ruku',
    ]);
    expect(s[qunut].recitations.single.arabic, startsWith('اللّٰهُمَّ إِنَّا'));
    // Only the witr has qunut.
    expect(
      _steps(Waqt.isha, 1).where((e) => e.id == 'namaz_dua_qunut'),
      isEmpty,
    );
  });

  test('every transition takbir is a labelled recitation line', () {
    final info = waqtInfo(Waqt.fajr);
    final steps = stepsFor(info, info.parts[1]);
    NamazStep step(String title) => steps.firstWhere((s) => s.title == title);
    // Labels of the takbir lines, in order, for a step.
    List<String?> takbirs(String title) => [
      for (final r in step(title).recitations)
        if (r.arabic == 'اللّٰهُ أَكْبَرُ') r.label,
    ];
    final ruku = step('রুকু').recitations;
    expect(ruku.first.label, 'রুকুতে যাওয়ার সময়');
    expect(ruku.first.audioId, 'namaz_takbir');
    final rising = step('রুকু থেকে ওঠা').recitations;
    expect(rising, hasLength(3));
    expect(rising.last.label, 'সিজদায় যাওয়ার সময়');
    final jalsa = step('দুই সিজদার মাঝে বসা').recitations;
    expect(jalsa.first.label, 'সিজদা থেকে উঠে বসার সময়');
    expect(jalsa.last.label, 'দ্বিতীয় সিজদায় যাওয়ার সময়');
    expect(takbirs('দ্বিতীয় সিজদা'), ['ওঠার সময়']);
    expect(step('দ্বিতীয় সিজদা').recitations.last.label, 'ওঠার সময়');

    final transitionTakbirs = [
      ruku.first,
      rising.last,
      jalsa.first,
      jalsa.last,
      step('দ্বিতীয় সিজদা').recitations.last,
    ];
    for (final takbir in transitionTakbirs) {
      expect(takbir.arabic, 'اللّٰهُ أَكْبَرُ');
      expect(takbir.pronunciation, 'আল্লাহু আকবার।');
      expect(takbir.meaning, 'আল্লাহ সবচেয়ে মহান।');
      expect(takbir.audioId, 'namaz_takbir');
    }

    // Takbir recitations declare their shared audio id; other lines fall
    // back to the step id.
    for (final s in steps) {
      for (final r in s.recitations) {
        if (r.arabic == 'اللّٰهُ أَكْبَرُ') {
          expect(r.audioId, 'namaz_takbir', reason: s.title);
        } else {
          expect(r.audioId, isNull, reason: s.title);
        }
      }
    }

    // The notes no longer repeat a takbir that is shown as a line.
    for (final title in [
      'রুকু',
      'রুকু থেকে ওঠা',
      'সিজদা',
      'দুই সিজদার মাঝে বসা',
      'দ্বিতীয় সিজদা',
    ]) {
      expect(step(title).note ?? '', isNot(contains('আল্লাহু আকবার')));
    }
  });

  test('every part of every waqt builds a guide ending in salam', () {
    for (final info in waqts) {
      for (final part in info.parts) {
        final s = stepsFor(info, part);
        expect(s.last.id, 'namaz_salam');
        expect(s.last.rakat, part.count);
      }
    }
  });
}
