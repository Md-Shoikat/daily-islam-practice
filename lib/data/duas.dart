// ALL dua / dhikr text for the দোয়া tab lives in this one file so it can be
// reviewed and corrected in one place.
//
// Source: docs/namaz-content.md (starter list) — DRAFT, needs scholar review.
// Fazilat is left empty on purpose until it is added with a verified hadith
// reference; the fazilat section is hidden while it is empty.
//
// Every dua has a stable `id`. Audio for a dua goes in
// assets/audio/<id>.mp3 (see assets/audio/README.md).

import 'namaz_content.dart' show Recitation;

class Dua {
  const Dua({
    required this.id,
    required this.name,
    required this.arabic,
    required this.pronunciation,
    required this.meaning,
    this.fazilat,
    this.fazilatReference,
  });

  /// Stable id, also the audio file name (`assets/audio/<id>.mp3`).
  final String id;
  final String name;
  final String arabic;

  /// Bangla pronunciation (উচ্চারণ).
  final String pronunciation;

  /// Bangla meaning (অর্থ).
  final String meaning;

  /// Virtue (ফজিলত). Leave null until verified with a hadith reference.
  final String? fazilat;

  /// Hadith reference for [fazilat].
  final String? fazilatReference;

  bool get hasFazilat => fazilat != null && fazilat!.trim().isNotEmpty;

  Recitation get recitation => Recitation(
        arabic: arabic,
        pronunciation: pronunciation,
        meaning: meaning,
      );
}

const List<Dua> duas = [
  Dua(
    id: 'dua_subhanallah',
    name: 'সুবহানাল্লাহ',
    arabic: 'سُبْحَانَ اللّٰهِ',
    pronunciation: 'সুবহানাল্লাহ',
    meaning: 'আল্লাহ পবিত্র।',
  ),
  Dua(
    id: 'dua_alhamdulillah',
    name: 'আলহামদুলিল্লাহ',
    arabic: 'الْحَمْدُ لِلّٰهِ',
    pronunciation: 'আলহামদুলিল্লাহ',
    meaning: 'সকল প্রশংসা আল্লাহর।',
  ),
  Dua(
    id: 'dua_allahu_akbar',
    name: 'আল্লাহু আকবার',
    arabic: 'اللّٰهُ أَكْبَرُ',
    pronunciation: 'আল্লাহু আকবার',
    meaning: 'আল্লাহ সবচেয়ে মহান।',
  ),
  Dua(
    id: 'dua_la_ilaha_illallah',
    name: 'লা ইলাহা ইল্লাল্লাহ',
    arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    pronunciation: 'লা ইলাহা ইল্লাল্লাহ',
    meaning: 'আল্লাহ ছাড়া কোনো উপাস্য নেই।',
  ),
  Dua(
    id: 'dua_astaghfirullah',
    name: 'আস্তাগফিরুল্লাহ',
    arabic: 'أَسْتَغْفِرُ اللّٰهَ',
    pronunciation: 'আস্তাগফিরুল্লাহ',
    meaning: 'আমি আল্লাহর কাছে ক্ষমা চাই।',
  ),
  Dua(
    id: 'dua_rabbighfirli',
    name: 'রাব্বিগফিরলী',
    arabic: 'رَبِّ اغْفِرْ لِي',
    pronunciation: 'রাব্বিগফিরলী',
    meaning: 'হে আমার রব, আমাকে ক্ষমা করুন।',
  ),
];
