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

/// One block of rakats in a waqt, e.g. "সুন্নত ২ (মুয়াক্কাদা) · আগে".
class RakatPart {
  const RakatPart(this.count, this.type, [this.subLabel]);

  final int count;

  /// সুন্নত / ফরজ / ওয়াজিব / নফল
  final String type;

  /// e.g. "মুয়াক্কাদা · আগে". Null when there is nothing to add.
  final String? subLabel;

  bool get isFard => type == 'ফরজ';

  /// Name for headers: "বিতর" for the witr, otherwise [type].
  String get title => type == 'ওয়াজিব' ? 'বিতর' : type;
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
    parts: [RakatPart(2, 'সুন্নত', 'মুয়াক্কাদা · আগে'), RakatPart(2, 'ফরজ')],
  ),
  WaqtInfo(
    waqt: Waqt.dhuhr,
    name: 'যোহর',
    prayerTitle: 'যোহরের নামাজ',
    endsAt: 'আসরের ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(4, 'সুন্নত', 'মুয়াক্কাদা · আগে'),
      RakatPart(4, 'ফরজ'),
      RakatPart(2, 'সুন্নত', 'মুয়াক্কাদা · পরে'),
      RakatPart(2, 'নফল', 'পরে'),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.asr,
    name: 'আসর',
    prayerTitle: 'আসরের নামাজ',
    endsAt: 'সূর্যাস্ত পর্যন্ত',
    parts: [
      RakatPart(4, 'সুন্নত', 'গাইরে মুয়াক্কাদা · আগে'),
      RakatPart(4, 'ফরজ'),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.maghrib,
    name: 'মাগরিব',
    prayerTitle: 'মাগরিবের নামাজ',
    endsAt: 'এশার ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(3, 'ফরজ'),
      RakatPart(2, 'সুন্নত', 'মুয়াক্কাদা · পরে'),
      RakatPart(2, 'নফল', 'পরে'),
    ],
  ),
  WaqtInfo(
    waqt: Waqt.isha,
    name: 'এশা',
    prayerTitle: 'এশার নামাজ',
    endsAt: 'ফজরের ওয়াক্ত শুরু হওয়া পর্যন্ত',
    parts: [
      RakatPart(4, 'সুন্নত', 'গাইরে মুয়াক্কাদা · আগে'),
      RakatPart(4, 'ফরজ'),
      RakatPart(2, 'সুন্নত', 'মুয়াক্কাদা · পরে'),
      RakatPart(2, 'নফল', 'পরে'),
      RakatPart(3, 'ওয়াজিব', 'বিতর'),
      RakatPart(2, 'নফল', 'পরে'),
    ],
  ),
];

WaqtInfo waqtInfo(Waqt w) => waqts[w.index];

// ---------------------------------------------------------------------------
// Step-by-step guide (16 steps, example: 2-rakat fard)
// ---------------------------------------------------------------------------

/// One recitation inside a step. [label] is used when a step has several
/// (e.g. step 9: "ওঠার সময়" / "সোজা দাঁড়িয়ে").
class Recitation {
  const Recitation({
    this.label,
    required this.arabic,
    required this.pronunciation,
    required this.meaning,
  });

  final String? label;
  final String arabic;
  final String pronunciation;
  final String meaning;
}

class NamazStep {
  const NamazStep({
    required this.id,
    required this.number,
    required this.title,
    required this.posture,
    required this.rakatLabel,
    this.recitations = const [],
    this.note,
    this.badge,
  });

  /// Stable id, also the audio file name (`assets/audio/<id>.mp3`).
  final String id;
  final int number;
  final String title;

  /// Posture chip, e.g. "দাঁড়িয়ে (কিয়াম)", "রুকু", "সিজদা", "বসা".
  final String posture;

  /// Where in the prayer this step is, e.g. "প্রথম রাকাত".
  final String rakatLabel;

  final List<Recitation> recitations;

  /// Guidance shown in the note box.
  final String? note;

  /// Warning badge, e.g. for optional steps.
  final String? badge;
}

const String _first = 'প্রথম রাকাত';
const String _last = 'শেষ বৈঠক';

const Recitation _sajdaTasbih = Recitation(
  arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ',
  pronunciation: 'সুবহানা রাব্বিয়াল আ‘লা।',
  meaning: 'আমার সর্বোচ্চ রবের পবিত্রতা ঘোষণা করছি।',
);

const List<NamazStep> namazSteps = [
  NamazStep(
    id: 'namaz_step_01',
    number: 1,
    title: 'নিয়ত',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
    note:
        'নিয়ত মূলত মনে মনে করা; মুখে বলা জরুরি নয়। উদাহরণ: '
        '"আমি ফজরের দুই রাকাত ফরজ নামাজ আল্লাহর জন্য কিবলামুখী হয়ে '
        'আদায় করছি।"',
  ),
  NamazStep(
    id: 'namaz_step_02',
    number: 2,
    title: 'জায়নামাজের দোয়া',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
    badge: 'ঐচ্ছিক — আলেমের মত নিন',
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
  ),
  NamazStep(
    id: 'namaz_step_03',
    number: 3,
    title: 'তাকবীরে তাহরীমা',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
    note: 'হাত কান পর্যন্ত তুলে বলুন, তারপর হাত বাঁধুন।',
    recitations: [
      Recitation(
        arabic: 'اللّٰهُ أَكْبَرُ',
        pronunciation: 'আল্লাহু আকবার।',
        meaning: 'আল্লাহ সবচেয়ে মহান।',
      ),
    ],
  ),
  NamazStep(
    id: 'namaz_step_04',
    number: 4,
    title: 'সানা',
    posture: 'দাঁড়িয়ে (কিয়াম)',
    rakatLabel: _first,
    note: 'হাত বেঁধে নিচু স্বরে পড়ুন। শুধু প্রথম রাকাতে।',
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
  ),
  NamazStep(
    id: 'namaz_step_05',
    number: 5,
    title: 'আউযুবিল্লাহ ও বিসমিল্লাহ',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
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
  ),
  NamazStep(
    id: 'namaz_step_06',
    number: 6,
    title: 'সূরা ফাতিহা',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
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
  ),
  NamazStep(
    id: 'namaz_step_07',
    number: 7,
    title: 'অন্য একটি সূরা',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
    note: 'যেমন সূরা ইখলাস। ফরজের ৩য়-৪র্থ রাকাতে শুধু ফাতিহা।',
  ),
  NamazStep(
    id: 'namaz_step_08',
    number: 8,
    title: 'রুকু',
    posture: 'রুকু',
    rakatLabel: _first,
    note: '"আল্লাহু আকবার" বলে রুকুতে যান; কমপক্ষে ৩ বার পড়ুন।',
    recitations: [
      Recitation(
        arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
        pronunciation: 'সুবহানা রাব্বিয়াল আযীম।',
        meaning: 'আমার মহান রবের পবিত্রতা ঘোষণা করছি।',
      ),
    ],
  ),
  NamazStep(
    id: 'namaz_step_09',
    number: 9,
    title: 'রুকু থেকে ওঠা',
    posture: 'দাঁড়িয়ে',
    rakatLabel: _first,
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
    ],
  ),
  NamazStep(
    id: 'namaz_step_10',
    number: 10,
    title: 'সিজদা',
    posture: 'সিজদা',
    rakatLabel: _first,
    note:
        '"আল্লাহু আকবার" বলে সিজদায় যান; কপাল, নাক, দুই হাত, দুই হাঁটু ও '
        'দুই পায়ের আঙুল মাটিতে রাখুন; কমপক্ষে ৩ বার পড়ুন। ওঠার সময় '
        '"আল্লাহু আকবার" বলুন।',
    recitations: [_sajdaTasbih],
  ),
  NamazStep(
    id: 'namaz_step_11',
    number: 11,
    title: 'দুই সিজদার মাঝে বসা',
    posture: 'বসা',
    rakatLabel: _first,
    recitations: [
      Recitation(
        arabic: 'رَبِّ اغْفِرْ لِي',
        pronunciation: 'রাব্বিগফিরলী।',
        meaning: 'হে আমার রব, আমাকে ক্ষমা করুন।',
      ),
    ],
  ),
  NamazStep(
    id: 'namaz_step_12',
    number: 12,
    title: 'দ্বিতীয় সিজদা',
    posture: 'সিজদা',
    rakatLabel: _first,
    note:
        'এরপর "আল্লাহু আকবার" বলে দ্বিতীয় রাকাতের জন্য দাঁড়ান; ৫ থেকে ১২ '
        'আবার করুন (দ্বিতীয় রাকাতে সানা নেই)।',
    recitations: [_sajdaTasbih],
  ),
  NamazStep(
    id: 'namaz_step_13',
    number: 13,
    title: 'তাশাহহুদ',
    posture: 'বসা',
    rakatLabel: _last,
    note:
        'শেষ বৈঠকে পড়ুন। ৪ রাকাতের নামাজে প্রথম বৈঠকে শুধু তাশাহহুদ পড়ে '
        'দাঁড়িয়ে যান।',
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
  ),
  NamazStep(
    id: 'namaz_step_14',
    number: 14,
    title: 'দরুদে ইবরাহীম',
    posture: 'বসা',
    rakatLabel: _last,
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
  ),
  NamazStep(
    id: 'namaz_step_15',
    number: 15,
    title: 'দোয়া মাসুরা',
    posture: 'বসা',
    rakatLabel: _last,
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
  ),
  NamazStep(
    id: 'namaz_step_16',
    number: 16,
    title: 'সালাম',
    posture: 'বসা',
    rakatLabel: _last,
    note: 'প্রথমে ডানে, তারপর বামে মুখ ফিরিয়ে বলুন।',
    recitations: [
      Recitation(
        arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ',
        pronunciation: 'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ।',
        meaning: 'আপনাদের উপর শান্তি ও আল্লাহর রহমত বর্ষিত হোক।',
      ),
    ],
  ),
];
