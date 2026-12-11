# Audio files

Put recitation audio here as MP3. Every recitation shows two play buttons,
"পুরুষ" and "মহিলা". A button whose file is missing is dimmed and says the
audio is coming soon, so you can add files one at a time.

## Naming

Two voices, each with its own button:

- male: `<id>.mp3`
- female: `<id>_female.mp3`

There is no fallback: the "মহিলা" button plays only `<id>_female.mp3`, the
"পুরুষ" button only `<id>.mp3`.
`<id>` is the item's `id` in the data files:

| What | Where the id is defined | Example file |
|---|---|---|
| Prayer steps | `lib/data/namaz_content.dart` → `NamazStep.id` | `namaz_sana.mp3` (সানা) |
| Duas | `lib/data/duas.dart` → `Dua.id` | `dua_astaghfirullah.mp3` |
| Other-prayer duas | `lib/data/namaz_content.dart` → `OtherPrayerInfo.duaId` | `dua_istikhara.mp3`, `dua_hajat.mp3` |

In the step guide every recitation line has its own buttons. A line plays its
own `audioId` if it has one (the takbir lines use `namaz_takbir`), otherwise
the step's id.

Prayer step ids name the text, not the position, so one file covers every
place that text is read (e.g. `namaz_fatiha` in every rakat):

| id | Step |
|---|---|
| `namaz_niyyat` | নিয়ত |
| `namaz_jaynamaz_dua` | জায়নামাজের দোয়া |
| `namaz_takbir` | তাকবীরে তাহরীমা, the witr's কুনুতের তাকবীর and every "আল্লাহু আকবার" line between postures (ruku, sijdas, jalsa) |
| `namaz_sana` | সানা |
| `namaz_auzu_bismillah` | আউযুবিল্লাহ ও বিসমিল্লাহ |
| `namaz_bismillah` | বিসমিল্লাহ (from rakat 2) |
| `namaz_fatiha` | সূরা ফাতিহা |
| `namaz_surah` | অন্য একটি সূরা |
| `namaz_dua_qunut` | দোয়া কুনুত |
| `namaz_ruku` | রুকু |
| `namaz_ruku_rising` | রুকু থেকে ওঠা |
| `namaz_sijda` | সিজদা and দ্বিতীয় সিজদা |
| `namaz_jalsa` | দুই সিজদার মাঝে বসা |
| `namaz_tashahhud` | তাশাহহুদ |
| `namaz_durood` | দরুদে ইবরাহীম |
| `namaz_dua_masura` | দোয়া মাসুরা |
| `namaz_salam` | সালাম |
| `namaz_tasbih_salat` | সালাতুত তাসবীহ (also on its detail screen) |
| `dua_istikhara` | ইস্তিখারার দোয়া (detail screen and after salam) |
| `dua_hajat` | সালাতুল হাজতের দোয়া (detail screen and after salam) |

Dua tab ids: `dua_subhanallah`, `dua_alhamdulillah`, `dua_allahu_akbar`,
`dua_la_ilaha_illallah`, `dua_astaghfirullah`, `dua_rabbighfirli`.

`namaz_niyyat` and `namaz_surah` have no fixed recitation (the niyyat is in
the heart; the surah is the reader's choice), so they have no files.

- Lower case, exactly the id, `.mp3` extension. No sub-folders.
- After adding files, rebuild the app (assets are bundled at build time).

## Azan for prayer alarms

`azan.mp3` here enables the "আজান" alarm sound choice. Android notifications
can't play Flutter assets directly, so the same file must also be copied to
`android/app/src/main/res/raw/azan.mp3` (see CLAUDE.md, "Prayer times &
alarms"). Without the raw copy the app falls back to the default sound.

## Content review

Recitations must be checked by an alim, the same as the text.
