# Audio files

Put recitation audio here as MP3. The play button is always shown; for a missing
file it is dimmed and says the audio is coming soon, so you can add files one
at a time.

## Naming

`<id>.mp3`, where `<id>` is the item's `id` in the data files:

| What | Where the id is defined | Example file |
|---|---|---|
| Prayer steps | `lib/data/namaz_content.dart` → `NamazStep.id` | `namaz_sana.mp3` (সানা) |
| Duas | `lib/data/duas.dart` → `Dua.id` | `dua_astaghfirullah.mp3` |

Prayer step ids name the text, not the position, so one file covers every
place that text is read (e.g. `namaz_fatiha` in every rakat):

| id | Step |
|---|---|
| `namaz_niyyat` | নিয়ত |
| `namaz_jaynamaz_dua` | জায়নামাজের দোয়া |
| `namaz_takbir` | তাকবীরে তাহরীমা and the witr's কুনুতের তাকবীর |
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

- Lower case, exactly the id, `.mp3` extension. No sub-folders.
- After adding files, rebuild the app (assets are bundled at build time).

## Azan for prayer alarms

`azan.mp3` here enables the "আজান" alarm sound choice. Android notifications
can't play Flutter assets directly, so the same file must also be copied to
`android/app/src/main/res/raw/azan.mp3` (see CLAUDE.md, "Prayer times &
alarms"). Without the raw copy the app falls back to the default sound.

## Content review

Recitations must be checked by an alim, the same as the text.
