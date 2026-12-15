// ALL religious text for the Namaz screens lives in this one file so it can
// be reviewed and corrected in one place.
//
// Source: docs/namaz-content.md — DRAFT. An alim must verify the Arabic
// (harakat), the Bangla pronunciation and the rulings before release.
// Rakat counts follow the Hanafi madhab.
//
// Every step has a stable `id`. Audio for a step goes in
// assets/audio/<id>.mp3 (see assets/audio/README.md).

/// Shown on every screen that uses this content until it is verified.
const String draftNote = 'খসড়া — আলেম দ্বারা যাচাই চলছে';

// ---------------------------------------------------------------------------
// Waqts and rakat order (Hanafi)
// ---------------------------------------------------------------------------

enum Waqt { fajr, dhuhr, asr, maghrib, isha }

/// Kind of a rakat block; decides the step-guide rules.
enum PrayerKind { fard, sunnatMuakkadah, sunnatGhairMuakkadah, nafl, witr }

/// One block of rakats in a waqt, e.g. "সুন্নত ২ (মুয়াক্কাদা) · আগে".
class RakatPart {
  const RakatPart(this.count, this.kind, [this.subLabel]);

  final int count;
  final PrayerKind kind;

  /// e.g. "মুয়াক্কাদা · আগে". Null when there is nothing to add.
  final String? subLabel;

  /// সুন্নত / ফরজ / ওয়াজিব / নফল
  String get type => switch (kind) {
    PrayerKind.fard => 'ফরজ',
    PrayerKind.sunnatMuakkadah || PrayerKind.sunnatGhairMuakkadah => 'সুন্নত',
    PrayerKind.nafl => 'নফল',
    PrayerKind.witr => 'ওয়াজিব',
  };

  bool get isFard => kind == PrayerKind.fard;

  /// Name for headers and the niyyat: "বিতর" for the witr, otherwise [type].
  String get title => kind == PrayerKind.witr ? 'বিতর' : type;
}

class WaqtInfo {
  const WaqtInfo({
    required this.waqt,
    required this.name,
    required this.prayerTitle,
    required this.endsAt,
    required this.parts,
  });

  final Waqt waqt;

  /// "ফজর"
  final String name;

  /// "ফজরের নামাজ"
  final String prayerTitle;

  /// When the waqt ends, in words (shown until prayer times are calculated).
  final String endsAt;

  /// Rakat blocks in the order they are prayed.
  final List<RakatPart> parts;

  /// "ফজরের", "এশার" (from [prayerTitle]).
  String get possessive => prayerTitle.replaceFirst(' নামাজ', '');

  int get totalRakats => parts.fold(0, (s, p) => s + p.count);

  /// Rakats of the fard prayer.
  int get fardRakats => parts.firstWhere((p) => p.isFard).count;
}

const List<WaqtInfo> waqts = [
  WaqtInfo(
    waqt: Waqt.fajr,
    name: 'ফজর',
    prayerTitle: 'ফজরের নামাজ',
    endsAt: 'সূর্যোদয় পর্যন্ত',
    parts: [
      RakatPart(2, PrayerKind.sunnatMuakkadah, 'মুয়াক্কাদা · আগে'),
      RakatPart(2, PrayerKind.fard),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.dhuhr,
    name: 'যোহর',
    prayerTitle: 'যোহরের নামাজ',
    endsAt: 'আসরের ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(4, PrayerKind.sunnatMuakkadah, 'মুয়াক্কাদা · আগে'),
      RakatPart(4, PrayerKind.fard),
      RakatPart(2, PrayerKind.sunnatMuakkadah, 'মুয়াক্কাদা · পরে'),
      RakatPart(2, PrayerKind.nafl, 'পরে'),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.asr,
    name: 'আসর',
    prayerTitle: 'আসরের নামাজ',
    endsAt: 'সূর্যাস্ত পর্যন্ত',
    parts: [
      RakatPart(4, PrayerKind.sunnatGhairMuakkadah, 'গাইরে মুয়াক্কাদা · আগে'),
      RakatPart(4, PrayerKind.fard),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.maghrib,
    name: 'মাগরিব',
    prayerTitle: 'মাগরিবের নামাজ',
    endsAt: 'এশার ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(3, PrayerKind.fard),
      RakatPart(2, PrayerKind.sunnatMuakkadah, 'মুয়াক্কাদা · পরে'),
      RakatPart(2, PrayerKind.nafl, 'পরে'),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.isha,
    name: 'এশা',
    prayerTitle: 'এশার নামাজ',
    endsAt: 'ফজরের ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(4, PrayerKind.sunnatGhairMuakkadah, 'গাইরে মুয়াক্কাদা · আগে'),
      RakatPart(4, PrayerKind.fard),
      RakatPart(2, PrayerKind.sunnatMuakkadah, 'মুয়াক্কাদা · পরে'),
      RakatPart(2, PrayerKind.nafl, 'পরে'),
      RakatPart(3, PrayerKind.witr, 'বিতর'),
      RakatPart(2, PrayerKind.nafl, 'পরে'),
    ],
  ),
];

WaqtInfo waqtInfo(Waqt w) => waqts[w.index];

// ---------------------------------------------------------------------------
// Step-by-step guide, generated per part (waqt + kind + rakat count).
// Rules: docs/namaz-content.md "নামাজের ধরন অনুযায়ী পার্থক্য".
// ---------------------------------------------------------------------------

/// One recitation inside a step. [label] is used when a step has several
/// (e.g. rising from ruku: "ওঠার সময়" / "সোজা দাঁড়িয়ে").
class Recitation {
  const Recitation({
    this.label,
    required this.arabic,
    required this.pronunciation,
    required this.meaning,
    this.audioId,
  });

  final String? label;
  final String arabic;
  final String pronunciation;
  final String meaning;

  /// Audio file id for this line; null = the step's id ([NamazStep.id]).
  final String? audioId;
}

class NamazStep {
  const NamazStep({
    required this.id,
    required this.title,
    required this.posture,
    this.recitations = const [],
    this.note,
    this.badge,
    this.number = 0,
    this.rakat = 1,
    this.rakatLabel = '',
    this.tasbihTarget,
  });

  /// Audio id (`assets/audio/<id>.mp3`). Steps with the same text share an
  /// id, so e.g. every Fatiha step plays the same file.
  final String id;

  /// 1-based position in the generated guide.
  final int number;
  final String title;

  /// Posture chip, e.g. "দাঁড়িয়ে (কিয়াম)", "রুকু", "সিজদা", "বসা".
  final String posture;

  /// Which rakat this step belongs to (1-based).
  final int rakat;

  /// Shown in the guide header, e.g. "৩য় রাকাত" or "২য় রাকাত · প্রথম বৈঠক".
  final String rakatLabel;

  final List<Recitation> recitations;

  /// Guidance shown in the note box.
  final String? note;

  /// Warning badge, e.g. for optional steps.
  final String? badge;

  /// Salatut Tasbih: how many tasbih to count at this step (15 or 10).
  final int? tasbihTarget;

  NamazStep _placed({
    required int number,
    required int rakat,
    required String rakatLabel,
    String? note,
    int? tasbihTarget,
  }) => NamazStep(
    id: id,
    title: title,
    posture: posture,
    recitations: recitations,
    note: note ?? this.note,
    badge: badge,
    number: number,
    rakat: rakat,
    rakatLabel: rakatLabel,
    tasbihTarget: tasbihTarget ?? this.tasbihTarget,
  );
}

const String optionalBadge = 'ঐচ্ছিক — আলেমের মত নিন';

const String _takbirArabic = 'اللّٰهُ أَكْبَرُ';
const String _takbirPronunciation = 'আল্লাহু আকবার।';
const String _takbirMeaning = 'আল্লাহ সবচেয়ে মহান।';

const Recitation _takbir = Recitation(
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);

/// Takbir lines between postures, shown in the step they belong to. They
/// share the audio id `namaz_takbir`.
const Recitation _takbirToRuku = Recitation(
  label: 'রুকুতে যাওয়ার সময়',
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);
const Recitation _takbirToSijda = Recitation(
  label: 'সিজদায় যাওয়ার সময়',
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);
const Recitation _takbirRiseToSit = Recitation(
  label: 'সিজদা থেকে উঠে বসার সময়',
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);
const Recitation _takbirToSecondSijda = Recitation(
  label: 'দ্বিতীয় সিজদায় যাওয়ার সময়',
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);

/// Last line of the second sijda: rising to stand or to sit.
const Recitation _takbirRising = Recitation(
  label: 'ওঠার সময়',
  arabic: _takbirArabic,
  pronunciation: _takbirPronunciation,
  meaning: _takbirMeaning,
  audioId: 'namaz_takbir',
);

const Recitation _sajdaTasbih = Recitation(
  arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ',
  pronunciation: 'সুবহানা রাব্বিয়াল আ‘লা।',
  meaning: 'আমার সর্বোচ্চ রবের পবিত্রতা ঘোষণা করছি।',
);

const NamazStep _niyyat = NamazStep(
  id: 'namaz_niyyat',
  title: 'নিয়ত',
  posture: 'দাঁড়িয়ে',
);

const NamazStep _jaynamazDua = NamazStep(
  id: 'namaz_jaynamaz_dua',
  title: 'জায়নামাজের দোয়া',
  posture: 'দাঁড়িয়ে',
  badge: optionalBadge,
  note:
      'কুরআন ৬:৭৯। অনেক আলেমের মতে নামাজের আগের দোয়া হিসেবে এটি '
      'পড়া হাদিসে প্রমাণিত নয়।',
  recitations: [
    Recitation(
      arabic:
          'إِنِّي وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ '
          'وَالْأَرْضَ حَنِيفًا وَمَا أَنَا مِنَ الْمُشْرِكِينَ',
      pronunciation:
          'ইন্নী ওয়াজ্জাহতু ওয়াজহিয়া লিল্লাযী ফাতারাস '
          'সামাওয়াতি ওয়াল আরদা হানীফাওঁ ওয়ামা আনা মিনাল মুশরিকীন।',
      meaning:
          'আমি একনিষ্ঠভাবে তাঁর দিকে মুখ ফেরালাম, যিনি আসমান ও '
          'জমিন সৃষ্টি করেছেন; আর আমি মুশরিকদের অন্তর্ভুক্ত নই।',
    ),
  ],
);

const NamazStep _takbirTahrima = NamazStep(
  id: 'namaz_takbir',
  title: 'তাকবীরে তাহরীমা',
  posture: 'দাঁড়িয়ে',
  note: 'হাত কান পর্যন্ত তুলে বলুন, তারপর হাত বাঁধুন।',
  recitations: [_takbir],
);

const NamazStep _sana = NamazStep(
  id: 'namaz_sana',
  title: 'সানা',
  posture: 'দাঁড়িয়ে (কিয়াম)',
  note: 'হাত বেঁধে নিচু স্বরে পড়ুন।',
  recitations: [
    Recitation(
      arabic:
          'سُبْحَانَكَ اللّٰهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، '
          'وَتَعَالَىٰ جَدُّكَ، وَلَا إِلٰهَ غَيْرُكَ',
      pronunciation:
          'সুবহানাকাল্লাহুম্মা ওয়া বিহামদিকা, ওয়া '
          'তাবারাকাসমুকা, ওয়া তা‘আলা জাদ্দুকা, ওয়া লা ইলাহা গাইরুকা।',
      meaning:
          'হে আল্লাহ! আপনি পবিত্র, সকল প্রশংসা আপনার। আপনার নাম '
          'বরকতময়, আপনার মর্যাদা সুউচ্চ, আর আপনি ছাড়া কোনো উপাস্য নেই।',
    ),
  ],
);

const NamazStep _auzuBismillah = NamazStep(
  id: 'namaz_auzu_bismillah',
  title: 'আউযুবিল্লাহ ও বিসমিল্লাহ',
  posture: 'দাঁড়িয়ে',
  recitations: [
    Recitation(
      arabic:
          'أَعُوذُ بِاللّٰهِ مِنَ الشَّيْطَانِ الرَّجِيمِ ۝ '
          'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
      pronunciation:
          'আ‘উযু বিল্লাহি মিনাশ শাইত্বানির রাজীম। '
          'বিসমিল্লাহির রাহমানির রাহীম।',
      meaning:
          'বিতাড়িত শয়তান থেকে আল্লাহর আশ্রয় চাই। পরম করুণাময়, '
          'অতি দয়ালু আল্লাহর নামে।',
    ),
  ],
);

const NamazStep _bismillah = NamazStep(
  id: 'namaz_bismillah',
  title: 'বিসমিল্লাহ',
  posture: 'দাঁড়িয়ে',
  recitations: [
    Recitation(
      arabic: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
      pronunciation: 'বিসমিল্লাহির রাহমানির রাহীম।',
      meaning: 'পরম করুণাময়, অতি দয়ালু আল্লাহর নামে।',
    ),
  ],
);

const NamazStep _fatiha = NamazStep(
  id: 'namaz_fatiha',
  title: 'সূরা ফাতিহা',
  posture: 'দাঁড়িয়ে',
  recitations: [
    Recitation(
      arabic:
          'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمٰنِ '
          'الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ '
          'وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ '
          'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ '
          'عَلَيْهِمْ وَلَا الضَّالِّينَ',
      pronunciation:
          'আলহামদু লিল্লাহি রাব্বিল আলামীন। আর রাহমানির '
          'রাহীম। মালিকি ইয়াওমিদ্দীন। ইয়্যাকা না‘বুদু ওয়া ইয়্যাকা '
          'নাসতা‘ঈন। ইহদিনাস সিরাতাল মুসতাকীম। সিরাতাল্লাযীনা '
          'আন‘আমতা আলাইহিম, গাইরিল মাগদূবি আলাইহিম ওয়ালাদ দোয়াল্লীন। '
          '(আমীন)',
      meaning:
          'সকল প্রশংসা আল্লাহর, যিনি সৃষ্টিজগতের রব। পরম করুণাময়, '
          'অতি দয়ালু। বিচার দিনের মালিক। আমরা শুধু আপনারই ইবাদত করি '
          'এবং শুধু আপনারই সাহায্য চাই। আমাদের সরল পথ দেখান — তাদের পথ '
          'যাদের আপনি অনুগ্রহ করেছেন; তাদের নয় যারা গজবপ্রাপ্ত, আর '
          'তাদেরও নয় যারা পথভ্রষ্ট।',
    ),
  ],
);

const NamazStep _surah = NamazStep(
  id: 'namaz_surah',
  title: 'অন্য একটি সূরা',
  posture: 'দাঁড়িয়ে',
  note: 'যেমন সূরা ইখলাস।',
);

const NamazStep _qunutTakbir = NamazStep(
  id: 'namaz_takbir',
  title: 'কুনুতের তাকবীর',
  posture: 'দাঁড়িয়ে',
  note:
      'সূরার পর "আল্লাহু আকবার" বলে কান পর্যন্ত হাত তুলুন, তারপর আবার '
      'হাত বাঁধুন।',
  recitations: [_takbir],
);

const NamazStep _duaQunut = NamazStep(
  id: 'namaz_dua_qunut',
  title: 'দোয়া কুনুত',
  posture: 'দাঁড়িয়ে (কিয়াম)',
  note: 'হাত বাঁধা অবস্থায় পড়ুন; তারপর রুকুতে যান।',
  recitations: [
    Recitation(
      arabic:
          'اللّٰهُمَّ إِنَّا نَسْتَعِينُكَ وَنَسْتَغْفِرُكَ، وَنُؤْمِنُ بِكَ '
          'وَنَتَوَكَّلُ عَلَيْكَ، وَنُثْنِي عَلَيْكَ الْخَيْرَ، وَنَشْكُرُكَ '
          'وَلَا نَكْفُرُكَ، وَنَخْلَعُ وَنَتْرُكُ مَنْ يَفْجُرُكَ، اللّٰهُمَّ '
          'إِيَّاكَ نَعْبُدُ، وَلَكَ نُصَلِّي وَنَسْجُدُ، وَإِلَيْكَ نَسْعَىٰ '
          'وَنَحْفِدُ، وَنَرْجُو رَحْمَتَكَ، وَنَخْشَىٰ عَذَابَكَ، إِنَّ '
          'عَذَابَكَ بِالْكُفَّارِ مُلْحِقٌ',
      pronunciation:
          'আল্লাহুম্মা ইন্না নাসতা‘ঈনুকা ওয়া নাসতাগফিরুকা, ওয়া নু’মিনু '
          'বিকা ওয়া নাতাওয়াক্কালু আলাইকা, ওয়া নুসনী আলাইকাল খাইর, ওয়া '
          'নাশকুরুকা ওয়ালা নাকফুরুকা, ওয়া নাখলা‘উ ওয়া নাতরুকু মাইঁ '
          'ইয়াফজুরুক। আল্লাহুম্মা ইয়্যাকা না‘বুদু, ওয়া লাকা নুসাল্লী ওয়া '
          'নাসজুদু, ওয়া ইলাইকা নাস‘আ ওয়া নাহফিদু, ওয়া নারজূ রাহমাতাকা, '
          'ওয়া নাখশা আযাবাকা, ইন্না আযাবাকা বিল কুফফারি মুলহিক।',
      meaning:
          'হে আল্লাহ! আমরা আপনার সাহায্য চাই, আপনার কাছে ক্ষমা চাই, আপনার '
          'প্রতি ঈমান আনি ও আপনার উপর ভরসা করি, আপনার উত্তম প্রশংসা করি, '
          'আপনার কৃতজ্ঞতা প্রকাশ করি এবং অকৃতজ্ঞ হই না; যে আপনার অবাধ্য হয় '
          'তাকে আমরা ত্যাগ ও বর্জন করি। হে আল্লাহ! আমরা শুধু আপনারই ইবাদত '
          'করি, আপনার জন্যই নামাজ পড়ি ও সিজদা করি, আপনার দিকেই ছুটে যাই ও '
          'এগিয়ে যাই, আপনার রহমতের আশা করি এবং আপনার শাস্তিকে ভয় করি; '
          'নিশ্চয়ই আপনার শাস্তি কাফিরদের উপর আপতিত হবে।',
    ),
  ],
);

const NamazStep _ruku = NamazStep(
  id: 'namaz_ruku',
  title: 'রুকু',
  posture: 'রুকু',
  note: 'রুকুর তাসবীহ কমপক্ষে ৩ বার পড়ুন।',
  recitations: [
    _takbirToRuku,
    Recitation(
      arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      pronunciation: 'সুবহানা রাব্বিয়াল আযীম।',
      meaning: 'আমার মহান রবের পবিত্রতা ঘোষণা করছি।',
    ),
  ],
);

const NamazStep _rukuRising = NamazStep(
  id: 'namaz_ruku_rising',
  title: 'রুকু থেকে ওঠা',
  posture: 'দাঁড়িয়ে',
  recitations: [
    Recitation(
      label: 'ওঠার সময়',
      arabic: 'سَمِعَ اللّٰهُ لِمَنْ حَمِدَهُ',
      pronunciation: 'সামি‘আল্লাহু লিমান হামিদাহ।',
      meaning: 'যে আল্লাহর প্রশংসা করে, আল্লাহ তা শোনেন।',
    ),
    Recitation(
      label: 'সোজা দাঁড়িয়ে',
      arabic: 'رَبَّنَا لَكَ الْحَمْدُ',
      pronunciation: 'রাব্বানা লাকাল হামদ।',
      meaning: 'হে আমাদের রব, সকল প্রশংসা আপনার।',
    ),
    _takbirToSijda,
  ],
);

const NamazStep _sijda = NamazStep(
  id: 'namaz_sijda',
  title: 'সিজদা',
  posture: 'সিজদা',
  note:
      'কপাল, নাক, দুই হাত, দুই হাঁটু ও দুই পায়ের আঙুল মাটিতে রাখুন; '
      'কমপক্ষে ৩ বার পড়ুন।',
  recitations: [_sajdaTasbih],
);

const NamazStep _jalsa = NamazStep(
  id: 'namaz_jalsa',
  title: 'দুই সিজদার মাঝে বসা',
  posture: 'বসা',
  recitations: [
    _takbirRiseToSit,
    Recitation(
      arabic: 'رَبِّ اغْفِرْ لِي',
      pronunciation: 'রাব্বিগফিরলী।',
      meaning: 'হে আমার রব, আমাকে ক্ষমা করুন।',
    ),
    _takbirToSecondSijda,
  ],
);

/// Same tasbih as [_sijda], so it shares its audio id; the rising takbir
/// line has its own.
const NamazStep _secondSijda = NamazStep(
  id: 'namaz_sijda',
  title: 'দ্বিতীয় সিজদা',
  posture: 'সিজদা',
  recitations: [_sajdaTasbih, _takbirRising],
);

const NamazStep _tashahhud = NamazStep(
  id: 'namaz_tashahhud',
  title: 'তাশাহহুদ',
  posture: 'বসা',
  recitations: [
    Recitation(
      arabic:
          'التَّحِيَّاتُ لِلّٰهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، '
          'السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللّٰهِ '
          'وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ اللّٰهِ '
          'الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلٰهَ إِلَّا اللّٰهُ '
          'وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      pronunciation:
          'আত্তাহিয়্যাতু লিল্লাহি ওয়াস সালাওয়াতু ওয়াত '
          'তাইয়্যিবাতু, আসসালামু আলাইকা আইয়্যুহান নাবিয়্যু ওয়া '
          'রাহমাতুল্লাহি ওয়া বারাকাতুহ, আসসালামু আলাইনা ওয়া আলা '
          'ইবাদিল্লাহিস সালিহীন, আশহাদু আল্লা ইলাহা ইল্লাল্লাহু ওয়া '
          'আশহাদু আন্না মুহাম্মাদান আবদুহু ওয়া রাসূলুহ।',
      meaning:
          'সকল সম্মান, সকল ইবাদত ও সকল পবিত্র বিষয় আল্লাহর জন্য। '
          'হে নবী! আপনার উপর সালাম এবং আল্লাহর রহমত ও বরকত বর্ষিত হোক। '
          'সালাম আমাদের উপর এবং আল্লাহর নেক বান্দাদের উপর। আমি সাক্ষ্য '
          'দিচ্ছি যে আল্লাহ ছাড়া কোনো উপাস্য নেই, এবং সাক্ষ্য দিচ্ছি যে '
          'মুহাম্মদ ﷺ তাঁর বান্দা ও রাসূল।',
    ),
  ],
);

const NamazStep _durood = NamazStep(
  id: 'namaz_durood',
  title: 'দরুদে ইবরাহীম',
  posture: 'বসা',
  recitations: [
    Recitation(
      arabic:
          'اللّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ، '
          'كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ، '
          'إِنَّكَ حَمِيدٌ مَجِيدٌ، اللّٰهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ '
          'وَعَلَىٰ آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ '
          'وَعَلَىٰ آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
      pronunciation:
          'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিওঁ ওয়া আলা আলি '
          'মুহাম্মাদ, কামা সাল্লাইতা আলা ইবরাহীমা ওয়া আলা আলি ইবরাহীম, '
          'ইন্নাকা হামীদুম মাজীদ। আল্লাহুম্মা বারিক আলা মুহাম্মাদিওঁ ওয়া '
          'আলা আলি মুহাম্মাদ, কামা বারাকতা আলা ইবরাহীমা ওয়া আলা আলি '
          'ইবরাহীম, ইন্নাকা হামীদুম মাজীদ।',
      meaning:
          'হে আল্লাহ! মুহাম্মদ ও তাঁর পরিবারবর্গের উপর রহমত বর্ষণ '
          'করুন, যেমন ইবরাহীম ও তাঁর পরিবারবর্গের উপর রহমত বর্ষণ করেছেন; '
          'নিশ্চয়ই আপনি প্রশংসিত, মহিমান্বিত। হে আল্লাহ! মুহাম্মদ ও তাঁর '
          'পরিবারবর্গের উপর বরকত দিন, যেমন ইবরাহীম ও তাঁর পরিবারবর্গের '
          'উপর বরকত দিয়েছেন; নিশ্চয়ই আপনি প্রশংসিত, মহিমান্বিত।',
    ),
  ],
);

const NamazStep _duaMasura = NamazStep(
  id: 'namaz_dua_masura',
  title: 'দোয়া মাসুরা',
  posture: 'বসা',
  recitations: [
    Recitation(
      arabic:
          'اللّٰهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، '
          'وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ، فَاغْفِرْ لِي '
          'مَغْفِرَةً مِنْ عِنْدِكَ، وَارْحَمْنِي، إِنَّكَ أَنْتَ '
          'الْغَفُورُ الرَّحِيمُ',
      pronunciation:
          'আল্লাহুম্মা ইন্নী যালামতু নাফসী যুলমান কাসীরা, '
          'ওয়া লা ইয়াগফিরুয যুনূবা ইল্লা আনতা, ফাগফিরলী মাগফিরাতাম মিন '
          'ইনদিকা, ওয়ারহামনী, ইন্নাকা আনতাল গাফূরুর রাহীম।',
      meaning:
          'হে আল্লাহ! আমি নিজের উপর অনেক জুলুম করেছি, আর আপনি ছাড়া '
          'কেউ গুনাহ ক্ষমা করতে পারে না। তাই আপনার পক্ষ থেকে আমাকে ক্ষমা '
          'করুন এবং আমার উপর দয়া করুন; নিশ্চয়ই আপনি ক্ষমাশীল, পরম দয়ালু।',
    ),
  ],
);

const NamazStep _salam = NamazStep(
  id: 'namaz_salam',
  title: 'সালাম',
  posture: 'বসা',
  note: 'প্রথমে ডানে, তারপর বামে মুখ ফিরিয়ে বলুন।',
  recitations: [
    Recitation(
      arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ',
      pronunciation: 'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ।',
      meaning: 'আপনাদের উপর শান্তি ও আল্লাহর রহমত বর্ষিত হোক।',
    ),
  ],
);

const Map<int, String> _countWords = {2: 'দুই', 3: 'তিন', 4: 'চার'};
const List<String> _ordinals = ['১ম', '২য়', '৩য়', '৪র্থ'];

/// "৩য় রাকাত".
String rakatOrdinal(int rakat) => '${_ordinals[rakat - 1]} রাকাত';

/// "আমি এশার চার রাকাত সুন্নত নামাজ আল্লাহর জন্য কিবলামুখী হয়ে আদায় করছি।"
String niyyatText(WaqtInfo info, RakatPart part) =>
    'আমি ${info.possessive} ${_countWords[part.count]} রাকাত ${part.title} '
    'নামাজ আল্লাহর জন্য কিবলামুখী হয়ে আদায় করছি।';

/// Builds the step guide for one rakat block of a waqt (Hanafi).
List<NamazStep> stepsFor(WaqtInfo info, RakatPart part) =>
    buildSteps(part: part, niyyat: niyyatText(info, part));

/// The generator behind every step guide (Hanafi rules from
/// docs/namaz-content.md "নামাজের ধরন অনুযায়ী পার্থক্য").
///
/// [niyyat] is the example sentence shown on the niyyat step.
/// [salatutTasbih] adds the 7 tasbih positions of Salatut Tasbih.
/// [salamNote] replaces the note on the salam step; [afterSalam] steps are
/// appended after it (e.g. the Istikhara dua).
List<NamazStep> buildSteps({
  required RakatPart part,
  required String niyyat,
  bool salatutTasbih = false,
  String? salamNote,
  List<NamazStep> afterSalam = const [],
}) {
  final n = part.count;
  final kind = part.kind;
  // Sunnat ghair muakkadah and 4-rakat nafl: full first sitting, and rakat 3
  // starts again with sana.
  final fullFirstSitting =
      kind == PrayerKind.sunnatGhairMuakkadah || kind == PrayerKind.nafl;
  final sanaAgain = fullFirstSitting && n == 4;

  final steps = <NamazStep>[];
  void add(
    NamazStep s,
    int rakat, {
    String? sitting,
    String? note,
    int? tasbih,
  }) {
    steps.add(
      s._placed(
        number: steps.length + 1,
        rakat: rakat,
        rakatLabel: sitting == null
            ? rakatOrdinal(rakat)
            : '${rakatOrdinal(rakat)} · $sitting',
        note: note,
        tasbihTarget: salatutTasbih ? tasbih : null,
      ),
    );
  }

  /// Adds the Salatut Tasbih note to a step's own note.
  String? withTasbih(String? note, String where) => salatutTasbih
      ? [?note, '$where ১০ বার সালাতুত তাসবীহ পড়ুন।'].join(' ')
      : note;

  add(
    _niyyat,
    1,
    note:
        'নিয়ত মূলত মনে মনে করা; মুখে বলা জরুরি নয়। উদাহরণ: '
        '"$niyyat"',
  );
  add(_jaynamazDua, 1);
  add(_takbirTahrima, 1);

  for (var r = 1; r <= n; r++) {
    final restart = r == 1 || (r == 3 && sanaAgain);
    if (restart) {
      add(
        _sana,
        r,
        note: r == 1
            ? null
            : 'হাত বেঁধে নিচু স্বরে পড়ুন। এই নামাজে ৩য় রাকাত আবার সানা '
                  'দিয়ে শুরু হয়।',
      );
      if (salatutTasbih) {
        add(
          _salatTasbih15,
          r,
          note: 'সানার পর, ফাতিহার আগে ১৫ বার পড়ুন।',
          tasbih: 15,
        );
      }
      add(_auzuBismillah, r);
    } else {
      if (salatutTasbih) {
        add(
          _salatTasbih15,
          r,
          note: 'এই রাকাতে সানা নেই; ফাতিহার আগে ১৫ বার পড়ুন।',
          tasbih: 15,
        );
      }
      add(_bismillah, r);
    }
    final withSurah = kind != PrayerKind.fard || r <= 2;
    add(
      _fatiha,
      r,
      note: withSurah
          ? null
          : 'ফরজের ৩য়-৪র্থ রাকাতে ফাতিহার পর অন্য সূরা নেই; এরপর রুকুতে যান।',
    );
    if (withSurah) add(_surah, r);
    if (salatutTasbih) {
      add(
        _salatTasbih10,
        r,
        note: 'ফাতিহা ও সূরার পর, রুকুর আগে দাঁড়িয়ে ১০ বার পড়ুন।',
        tasbih: 10,
      );
    }
    if (kind == PrayerKind.witr && r == 3) {
      add(_qunutTakbir, r);
      add(_duaQunut, r);
    }
    add(_ruku, r, note: withTasbih(_ruku.note, 'রুকুর তাসবীহর পর'), tasbih: 10);
    add(_rukuRising, r, note: withTasbih(null, 'সোজা দাঁড়িয়ে'), tasbih: 10);
    add(
      _sijda,
      r,
      note: withTasbih(_sijda.note, 'সিজদার তাসবীহর পর'),
      tasbih: 10,
    );
    add(_jalsa, r, note: withTasbih(null, 'দুই সিজদার মাঝে বসে'), tasbih: 10);

    final String next;
    if (r == n) {
      next = 'এরপর শেষ বৈঠকে বসুন।';
    } else if (r == 2) {
      next = 'এরপর প্রথম বৈঠকে বসুন।';
    } else {
      next = 'এরপর ${rakatOrdinal(r + 1)}ের জন্য দাঁড়ান।';
    }
    add(
      _secondSijda,
      r,
      note: salatutTasbih
          ? 'কমপক্ষে ৩ বার সিজদার তাসবীহ, তারপর ১০ বার '
                'সালাতুত তাসবীহ পড়ুন। $next'
          : 'সিজদার তাসবীহ কমপক্ষে ৩ বার পড়ুন। $next',
      tasbih: 10,
    );

    // First sitting after rakat 2 of a 3- or 4-rakat prayer.
    if (r == 2 && n > 2) {
      const sitting = 'প্রথম বৈঠক';
      if (fullFirstSitting) {
        add(
          _tashahhud,
          r,
          sitting: sitting,
          note:
              'প্রথম বৈঠক: এই নামাজে তাশাহহুদের পর দরুদ ও দোয়া মাসুরাও '
              'পড়ুন।',
        );
        add(_durood, r, sitting: sitting);
        add(
          _duaMasura,
          r,
          sitting: sitting,
          note:
              'সালাম না ফিরিয়ে "আল্লাহু আকবার" বলে ৩য় রাকাতের জন্য '
              'দাঁড়ান।',
        );
      } else {
        add(
          _tashahhud,
          r,
          sitting: sitting,
          note:
              'প্রথম বৈঠক: শুধু তাশাহহুদ পড়ুন, তারপর "আল্লাহু আকবার" '
              'বলে ৩য় রাকাতের জন্য দাঁড়ান।',
        );
      }
    }
  }

  const last = 'শেষ বৈঠক';
  add(
    _tashahhud,
    n,
    sitting: last,
    note: 'শেষ বৈঠক: তাশাহহুদ, দরুদ ও দোয়া মাসুরা পড়ে সালাম ফিরান।',
  );
  add(_durood, n, sitting: last);
  add(_duaMasura, n, sitting: last);
  add(_salam, n, sitting: last, note: salamNote);
  for (final s in afterSalam) {
    add(s, n, sitting: 'নামাজের পর');
  }
  return steps;
}

// ---------------------------------------------------------------------------
// অন্যান্য নামাজ (docs/namaz-content.md "অন্যান্য নামাজ")
// ---------------------------------------------------------------------------

/// Note for duas and prayers the doc marks "আলেমের মত নিন".
const String askAlimBadge = 'আলেমের মত নিন';

/// Makruh / forbidden times, for nafl prayers.
const String makruhNaflWarning =
    'সূর্যোদয়, ঠিক দুপুর (যাওয়াল) ও সূর্যাস্তের সময় কোনো নামাজ পড়া যায় '
    'না। এছাড়া ফজরের পর সূর্যোদয় পর্যন্ত এবং আসরের পর সূর্যাস্ত পর্যন্ত '
    'নফল নামাজ মাকরূহ (হানাফি)।';

/// Makruh / forbidden times, for qaza of fard prayers.
const String makruhQazaWarning =
    'সূর্যোদয়, ঠিক দুপুর (যাওয়াল) ও সূর্যাস্তের সময় কোনো নামাজ পড়া যায় '
    'না। ফরজের কাযা ফজর ও আসরের পরেও পড়া যায়।';

const Recitation salatTasbihText = Recitation(
  arabic:
      'سُبْحَانَ اللّٰهِ وَالْحَمْدُ لِلّٰهِ وَلَا إِلٰهَ إِلَّا اللّٰهُ '
      'وَاللّٰهُ أَكْبَرُ',
  pronunciation:
      'সুবহানাল্লাহি ওয়াল হামদু লিল্লাহি ওয়া লা ইলাহা ইল্লাল্লাহু '
      'ওয়াল্লাহু আকবার।',
  meaning:
      'আল্লাহ পবিত্র, সকল প্রশংসা আল্লাহর, আল্লাহ ছাড়া কোনো উপাস্য নেই, '
      'আল্লাহ সবচেয়ে মহান।',
);

const NamazStep _salatTasbih15 = NamazStep(
  id: 'namaz_tasbih_salat',
  title: 'সালাতুত তাসবীহ (১৫ বার)',
  posture: 'দাঁড়িয়ে (কিয়াম)',
  recitations: [salatTasbihText],
);

const NamazStep _salatTasbih10 = NamazStep(
  id: 'namaz_tasbih_salat',
  title: 'সালাতুত তাসবীহ (১০ বার)',
  posture: 'দাঁড়িয়ে (কিয়াম)',
  recitations: [salatTasbihText],
);

const Recitation istikharaDua = Recitation(
  arabic:
      'اللّٰهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ، وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ، '
      'وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلَا أَقْدِرُ، '
      'وَتَعْلَمُ وَلَا أَعْلَمُ، وَأَنْتَ عَلَّامُ الْغُيُوبِ، اللّٰهُمَّ إِنْ '
      'كُنْتَ تَعْلَمُ أَنَّ هٰذَا الْأَمْرَ خَيْرٌ لِي فِي دِينِي وَمَعَاشِي '
      'وَعَاقِبَةِ أَمْرِي فَاقْدُرْهُ لِي وَيَسِّرْهُ لِي ثُمَّ بَارِكْ لِي فِيهِ، '
      'وَإِنْ كُنْتَ تَعْلَمُ أَنَّ هٰذَا الْأَمْرَ شَرٌّ لِي فِي دِينِي '
      'وَمَعَاشِي وَعَاقِبَةِ أَمْرِي فَاصْرِفْهُ عَنِّي وَاصْرِفْنِي عَنْهُ، '
      'وَاقْدُرْ لِيَ الْخَيْرَ حَيْثُ كَانَ ثُمَّ أَرْضِنِي بِهِ',
  pronunciation:
      'আল্লাহুম্মা ইন্নী আসতাখীরুকা বি‘ইলমিকা, ওয়া আসতাকদিরুকা '
      'বিকুদরাতিকা, ওয়া আসআলুকা মিন ফাদলিকাল আযীম, ফা-ইন্নাকা তাকদিরু '
      'ওয়ালা আকদিরু, ওয়া তা‘লামু ওয়ালা আ‘লামু, ওয়া আনতা আল্লামুল '
      'গুয়ূব। আল্লাহুম্মা ইন কুনতা তা‘লামু আন্না হাযাল আমরা খাইরুল লী '
      'ফী দীনী ওয়া মা‘আশী ওয়া ‘আকিবাতি আমরী, ফাকদুরহু লী ওয়া '
      'ইয়াসসিরহু লী, সুম্মা বারিক লী ফীহ। ওয়া ইন কুনতা তা‘লামু আন্না '
      'হাযাল আমরা শাররুল লী ফী দীনী ওয়া মা‘আশী ওয়া ‘আকিবাতি আমরী, '
      'ফাসরিফহু ‘আন্নী ওয়াসরিফনী ‘আনহু, ওয়াকদুর লিয়াল খাইরা হাইসু কানা, '
      'সুম্মা আরদিনী বিহ।',
  meaning:
      'হে আল্লাহ! আমি আপনার জ্ঞানের মাধ্যমে আপনার কাছে কল্যাণ চাই, আপনার '
      'শক্তির মাধ্যমে সামর্থ্য চাই এবং আপনার মহান অনুগ্রহ প্রার্থনা করি। '
      'কেননা আপনি ক্ষমতা রাখেন, আমি রাখি না; আপনি জানেন, আমি জানি না; আর '
      'আপনি গায়েবের বিষয়ে সর্বজ্ঞ। হে আল্লাহ! যদি আপনি জানেন যে এই কাজটি '
      'আমার দ্বীন, জীবিকা ও পরিণামের জন্য কল্যাণকর, তবে তা আমার জন্য '
      'নির্ধারণ করুন, সহজ করে দিন, তারপর তাতে বরকত দিন। আর যদি জানেন যে '
      'এই কাজটি আমার দ্বীন, জীবিকা ও পরিণামের জন্য ক্ষতিকর, তবে তা আমার '
      'থেকে সরিয়ে দিন এবং আমাকেও তা থেকে সরিয়ে দিন, আর যেখানেই কল্যাণ '
      'থাকুক তা আমার জন্য নির্ধারণ করুন, তারপর তাতে আমাকে সন্তুষ্ট রাখুন।',
);

const Recitation hajatDua = Recitation(
  arabic:
      'لَا إِلٰهَ إِلَّا اللّٰهُ الْحَلِيمُ الْكَرِيمُ، سُبْحَانَ اللّٰهِ رَبِّ '
      'الْعَرْشِ الْعَظِيمِ، الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ، أَسْأَلُكَ '
      'مُوجِبَاتِ رَحْمَتِكَ، وَعَزَائِمَ مَغْفِرَتِكَ، وَالْغَنِيمَةَ مِنْ كُلِّ '
      'بِرٍّ، وَالسَّلَامَةَ مِنْ كُلِّ إِثْمٍ، لَا تَدَعْ لِي ذَنْبًا إِلَّا '
      'غَفَرْتَهُ، وَلَا هَمًّا إِلَّا فَرَّجْتَهُ، وَلَا حَاجَةً هِيَ لَكَ رِضًا '
      'إِلَّا قَضَيْتَهَا يَا أَرْحَمَ الرَّاحِمِينَ',
  pronunciation:
      'লা ইলাহা ইল্লাল্লাহুল হালীমুল কারীম, সুবহানাল্লাহি রাব্বিল ‘আরশিল '
      '‘আযীম, আলহামদু লিল্লাহি রাব্বিল ‘আলামীন, আসআলুকা মূজিবাতি '
      'রাহমাতিকা, ওয়া ‘আযা-ইমা মাগফিরাতিকা, ওয়াল গানীমাতা মিন কুল্লি '
      'বিররিন, ওয়াস সালামাতা মিন কুল্লি ইসমিন, লা তাদা‘ লী যামবান ইল্লা '
      'গাফারতাহু, ওয়ালা হাম্মান ইল্লা ফাররাজতাহু, ওয়ালা হাজাতান হিয়া লাকা '
      'রিদান ইল্লা কাদাইতাহা, ইয়া আরহামার রাহিমীন।',
  meaning:
      'আল্লাহ ছাড়া কোনো উপাস্য নেই, যিনি সহনশীল ও মহানুভব। মহান আরশের রব '
      'আল্লাহ পবিত্র। সকল প্রশংসা আল্লাহর, যিনি সৃষ্টিজগতের রব। আমি আপনার '
      'কাছে চাই যা আপনার রহমত অবধারিত করে, যা আপনার ক্ষমা নিশ্চিত করে, '
      'প্রত্যেক নেক কাজের অংশ এবং প্রত্যেক গুনাহ থেকে নিরাপত্তা। আমার কোনো '
      'গুনাহ ক্ষমা না করে ছাড়বেন না, কোনো দুশ্চিন্তা দূর না করে ছাড়বেন না, '
      'আর আপনার সন্তুষ্টি আছে এমন কোনো প্রয়োজন পূরণ না করে ছাড়বেন না, হে '
      'সর্বশ্রেষ্ঠ দয়ালু।',
);

const NamazStep _istikharaDuaStep = NamazStep(
  id: 'dua_istikhara',
  title: 'ইস্তিখারার দোয়া',
  posture: 'বসা',
  note:
      'সালামের পর পড়ুন। "হাযাল আমরা" বলার সময় নিজের কাজটা মনে মনে স্মরণ '
      'করবেন। (সহীহ বুখারী)',
  recitations: [istikharaDua],
);

const NamazStep _hajatDuaStep = NamazStep(
  id: 'dua_hajat',
  title: 'সালাতুল হাজতের দোয়া',
  posture: 'বসা',
  badge: '$askAlimBadge — ইমাম তিরমিযী সনদকে দুর্বল বলেছেন',
  note:
      'সালামের পর আল্লাহর প্রশংসা ও দরুদ পড়ুন, তারপর নিজের প্রয়োজন নিজের '
      'ভাষায় চান। প্রচলিত দোয়া (তিরমিযী):',
  recitations: [hajatDua],
);

enum OtherPrayer { tahajjud, istikhara, hajat, tasbih, qaza }

class OtherPrayerInfo {
  const OtherPrayerInfo({
    required this.prayer,
    required this.name,
    required this.summary,
    required this.time,
    required this.rakatText,
    required this.rules,
    required this.warning,
    this.niyyatName = '',
    this.badge,
    this.dua,
    this.duaTitle,
    this.duaId,
    this.duaBadge,
    this.duaSource,
  });

  final OtherPrayer prayer;

  /// "তাহাজ্জুদ"
  final String name;

  /// One line for the card in the Namaz tab.
  final String summary;

  /// সময় / কখন.
  final String time;

  /// রাকাত.
  final String rakatText;

  /// নিয়ম, one item per line.
  final List<String> rules;

  /// Makruh-time warning.
  final String warning;

  /// Used in the niyyat: "আমি দুই রাকাত {niyyatName} নামাজ …".
  final String niyyatName;

  /// Prayer-level note (e.g. "আলেমের মত নিন" for Salatut Tasbih).
  final String? badge;

  final Recitation? dua;
  final String? duaTitle;

  /// Audio id for [dua].
  final String? duaId;
  final String? duaBadge;
  final String? duaSource;
}

const List<OtherPrayerInfo> otherPrayers = [
  OtherPrayerInfo(
    prayer: OtherPrayer.tahajjud,
    name: 'তাহাজ্জুদ',
    summary: 'রাতের শেষ ভাগে · ২–১২ রাকাত',
    time:
        'এশার পর থেকে ফজরের আগ পর্যন্ত; উত্তম রাতের শেষ তৃতীয়াংশে, '
        'কিছুক্ষণ ঘুমিয়ে উঠে।',
    rakatText: '২ থেকে ১২, দুই দুই রাকাত করে; সাধারণত ৮।',
    rules: [
      'প্রতি ২ রাকাত নফলের নিয়মে (প্রতি রাকাতে ফাতিহা + সূরা)।',
      'সব রাকাত শেষে নিজের ভাষায় দোয়া করুন।',
    ],
    warning: makruhNaflWarning,
    niyyatName: 'তাহাজ্জুদ',
  ),
  OtherPrayerInfo(
    prayer: OtherPrayer.istikhara,
    name: 'ইস্তিখারা',
    summary: 'সিদ্ধান্তের আগে · ২ রাকাত',
    time: 'কোনো বৈধ কাজে সিদ্ধান্ত নেওয়ার আগে, মাকরূহ সময় ছাড়া যেকোনো সময়।',
    rakatText: '২ (নফলের নিয়মে)',
    rules: [
      '২ রাকাত নফলের নিয়মে পড়ুন, তারপর ইস্তিখারার দোয়া।',
      'দোয়ায় "হাযাল আমরা" বলার সময় নিজের কাজটা মনে মনে স্মরণ করবেন।',
    ],
    warning: makruhNaflWarning,
    niyyatName: 'ইস্তিখারার',
    dua: istikharaDua,
    duaTitle: 'ইস্তিখারার দোয়া',
    duaId: 'dua_istikhara',
    duaSource: 'সহীহ বুখারী',
  ),
  OtherPrayerInfo(
    prayer: OtherPrayer.hajat,
    name: 'সালাতুল হাজত',
    summary: 'প্রয়োজন বা বিপদে · ২ রাকাত',
    time: 'কোনো প্রয়োজন বা বিপদে, মাকরূহ সময় ছাড়া।',
    rakatText: '২ (নফলের নিয়মে)',
    rules: [
      '২ রাকাত নফলের নিয়মে পড়ুন।',
      'এরপর আল্লাহর প্রশংসা, দরুদ, তারপর নিজের প্রয়োজন নিজের ভাষায় চান।',
    ],
    warning: makruhNaflWarning,
    niyyatName: 'সালাতুল হাজতের',
    dua: hajatDua,
    duaTitle: 'প্রচলিত দোয়া',
    duaId: 'dua_hajat',
    duaBadge: '$askAlimBadge — ইমাম তিরমিযী সনদকে দুর্বল বলেছেন',
    duaSource: 'তিরমিযী',
  ),
  OtherPrayerInfo(
    prayer: OtherPrayer.tasbih,
    name: 'সালাতুত তাসবীহ',
    summary: '৪ রাকাত · প্রতি রাকাতে ৭৫ তাসবীহ',
    time:
        'মাকরূহ সময় ছাড়া; সম্ভব হলে প্রতিদিন, না হলে সপ্তাহে, মাসে, বছরে '
        'বা জীবনে অন্তত একবার।',
    rakatText: '৪, এক সালামে। প্রতি রাকাতে ৭৫ বার, মোট ৩০০ বার তাসবীহ।',
    rules: [
      'সানার পর (ফাতিহার আগে): ১৫ বার। ১ম ও ৩য় রাকাত সানা দিয়ে শুরু হয়; '
          '২য় ও ৪র্থ রাকাতে ফাতিহার আগে ১৫ বার।',
      'ফাতিহা ও সূরার পর, রুকুর আগে: ১০ বার',
      'রুকুতে, রুকুর তাসবীহর পর: ১০ বার',
      'রুকু থেকে উঠে দাঁড়িয়ে: ১০ বার',
      'প্রথম সিজদায়, সিজদার তাসবীহর পর: ১০ বার',
      'দুই সিজদার মাঝে বসে: ১০ বার',
      'দ্বিতীয় সিজদায়: ১০ বার',
      'মোট প্রতি রাকাতে ৭৫। (হানাফিদের প্রচলিত পদ্ধতি, আবদুল্লাহ ইবনুল '
          'মুবারক থেকে বর্ণিত)',
    ],
    warning: makruhNaflWarning,
    niyyatName: 'সালাতুত তাসবীহের',
    badge: '$askAlimBadge — হাদিসটির মান নিয়ে আলেমদের মতভেদ আছে',
    dua: salatTasbihText,
    duaTitle: 'তাসবীহ',
    duaId: 'namaz_tasbih_salat',
  ),
  OtherPrayerInfo(
    prayer: OtherPrayer.qaza,
    name: 'কাযা নামাজ',
    summary: 'ছুটে যাওয়া ফরজ ও বিতর',
    time:
        'নিষিদ্ধ তিন সময় (সূর্যোদয়, ঠিক দুপুর, সূর্যাস্ত) ছাড়া যেকোনো '
        'সময় পড়া যায়।',
    rakatText: 'যে নামাজের কাযা, তার ফরজের রাকাত (বিতর ৩)।',
    rules: [
      'শুধু ফরজ নামাজ ও বিতর (হানাফি মতে ওয়াজিব) কাযা করতে হয়; সুন্নত '
          'সাধারণত কাযা করতে হয় না।',
      'নিয়তের উদাহরণ: "আমার জিম্মায় থাকা প্রথম ফজরের কাযা নামাজ আদায় '
          'করছি।" অনেক বেশি কাযা থাকলে "প্রথম" বা "শেষ" বলে নির্দিষ্ট করা '
          'যায়।',
    ],
    warning: makruhQazaWarning,
  ),
];

OtherPrayerInfo otherPrayerInfo(OtherPrayer p) => otherPrayers[p.index];

/// Rakat choices for Tahajjud (prayed two at a time).
const List<int> tahajjudRakatChoices = [2, 4, 6, 8, 12];
const int tahajjudDefaultRakats = 8;

/// Step guide for one 2-rakat (or 4 for Salatut Tasbih) block of a nafl
/// prayer from [otherPrayers]. Tahajjud is prayed as repeated 2-rakat sets.
List<NamazStep> otherPrayerSteps(OtherPrayer prayer) {
  final info = otherPrayerInfo(prayer);
  final part = RakatPart(prayer == OtherPrayer.tasbih ? 4 : 2, PrayerKind.nafl);
  return buildSteps(
    part: part,
    niyyat:
        'আমি ${_countWords[part.count]} রাকাত ${info.niyyatName} নামাজ '
        'আল্লাহর জন্য কিবলামুখী হয়ে আদায় করছি।',
    salatutTasbih: prayer == OtherPrayer.tasbih,
    salamNote: prayer == OtherPrayer.tahajjud
        ? 'প্রথমে ডানে, তারপর বামে মুখ ফিরিয়ে বলুন। সব রাকাত শেষে নিজের '
              'ভাষায় দোয়া করুন।'
        : null,
    afterSalam: switch (prayer) {
      OtherPrayer.istikhara => const [_istikharaDuaStep],
      OtherPrayer.hajat => const [_hajatDuaStep],
      _ => const [],
    },
  );
}

// ---------------------------------------------------------------------------
// কাযা: only fard and witr are made up (Hanafi).
// ---------------------------------------------------------------------------

enum QazaPrayer { fajr, dhuhr, asr, maghrib, isha, witr }

class QazaInfo {
  const QazaInfo(this.prayer, this.name, this.possessive, this.part);

  final QazaPrayer prayer;
  final String name;

  /// "ফজরের"
  final String possessive;
  final RakatPart part;
}

const List<QazaInfo> qazaPrayers = [
  QazaInfo(QazaPrayer.fajr, 'ফজর', 'ফজরের', RakatPart(2, PrayerKind.fard)),
  QazaInfo(QazaPrayer.dhuhr, 'যোহর', 'যোহরের', RakatPart(4, PrayerKind.fard)),
  QazaInfo(QazaPrayer.asr, 'আসর', 'আসরের', RakatPart(4, PrayerKind.fard)),
  QazaInfo(
    QazaPrayer.maghrib,
    'মাগরিব',
    'মাগরিবের',
    RakatPart(3, PrayerKind.fard),
  ),
  QazaInfo(QazaPrayer.isha, 'এশা', 'এশার', RakatPart(4, PrayerKind.fard)),
  QazaInfo(QazaPrayer.witr, 'বিতর', 'বিতরের', RakatPart(3, PrayerKind.witr)),
];

QazaInfo qazaInfo(QazaPrayer p) => qazaPrayers[p.index];

/// The qaza entry for a daily waqt's fard.
QazaPrayer qazaForWaqt(Waqt w) => QazaPrayer.values[w.index];

/// "আমার জিম্মায় থাকা প্রথম ফজরের কাযা নামাজ আদায় করছি।"
String qazaNiyyatText(QazaInfo q) =>
    'আমার জিম্মায় থাকা প্রথম ${q.possessive} কাযা নামাজ আদায় করছি।';

List<NamazStep> qazaSteps(QazaPrayer p) {
  final q = qazaInfo(p);
  return buildSteps(part: q.part, niyyat: qazaNiyyatText(q));
}
