# Audio files

Put recitation audio here as MP3. The app shows a play button only for files
that exist, so you can add them one at a time.

## Naming

`<id>.mp3`, where `<id>` is the item's `id` in the data files:

| What | Where the id is defined | Example file |
|---|---|---|
| Prayer steps (16) | `lib/data/namaz_content.dart` → `NamazStep.id` | `namaz_step_04.mp3` (সানা) |
| Duas | `lib/data/duas.dart` → `Dua.id` | `dua_astaghfirullah.mp3` |

- Lower case, exactly the id, `.mp3` extension. No sub-folders.
- After adding files, rebuild the app (assets are bundled at build time).

## Azan for prayer alarms

`azan.mp3` here is reserved for a future custom azan sound for prayer-time
alarms. Android notifications can't play Flutter assets directly, so the
alarm sound file also has to be copied to `android/app/src/main/res/raw/`
(see CLAUDE.md, "Prayer-time alarms").

## Content review

Recitations must be checked by an alim, the same as the text.
