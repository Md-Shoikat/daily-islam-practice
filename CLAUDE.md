# Daily Islam Practice

Flutter Android app (`com.mdshoikat.daily_islam_practice`) for tracking daily
dhikr/wazifa and prayers. **UI language is Bangla.** Fully offline: no
internet, no login, no analytics.

## Features

| Tab (bottom nav) | Status |
|---|---|
| ওজিফা — Wazifa tracker + tasbih counter | Built |
| ক্যালেন্ডার — month grid of daily wazifa completion | Built |
| নামাজ — 5-prayer tracker, waqt detail (rakat order), 16-step guide | Built |
| দোয়া — starter duas, detail, "ওজিফা হিসেবে যোগ করুন" | Built |

### Namaz
- Box `prayers`: `yyyy-MM-dd` → list of waqt names read (`PrayerRepository`).
- Weekly circles start Saturday: 5 = green/700, fewer = gold/200, future = bg.
- ALL religious text (rakat order, 16 steps, waqt end descriptions) is in
  `lib/data/namaz_content.dart` only. Never put religious text in widgets.
  Screens using it show `DraftNotice` ("খসড়া — আলেম দ্বারা যাচাই চলছে")
  until an alim verifies the content.

### Duas
- All dua text is in `lib/data/duas.dart` only (id, name, arabic,
  pronunciation, meaning, fazilat + reference). Fazilat stays empty until it
  has a verified hadith reference; the section is hidden while empty.
- "ওজিফা হিসেবে যোগ করুন" opens `WazifaFormScreen(initialName:,
  initialArabic:, initialMeaning:)`; the form pops `true` on save.
- Dua Arabic must pass `validateArabic` (a test checks this).

### Audio
- `assets/audio/<id>.mp3`, id = `NamazStep.id` or `Dua.id` (naming in
  `assets/audio/README.md`). `AudioService.init()` reads the asset manifest at
  startup; `AudioPlayButton(id:)` renders nothing when the file is missing and
  stops its audio when disposed. One shared `just_audio` player, created on
  first play. Widget tests can set `AudioService.instance.available`.

### Calendar rules (`lib/services/calendar_stats.dart`)
- Week starts Saturday. Filter chips: "সব ওজিফা" or one wazifa.
- complete = every wazifa active that day met its goal; partial = something
  read but not all goals met; not read = goals but nothing read; days with
  no active wazifa and future days are plain.
- "এই মাসে সম্পূর্ণ" is always the current month (complete days / days so
  far). "টানা পড়ছেন" = consecutive complete days ending today; if today
  isn't complete yet it counts from yesterday.

### Wazifa rules
- A wazifa has a name, optional Arabic text, optional meaning (অর্থ), a target count, a period in days
  and a start date. The end date is `startDate + periodDays - 1` (inclusive).
- Counts are stored **per day** in `Wazifa.dailyCounts` (`yyyy-MM-dd` → count),
  so the calendar tab can read history later.
- `daysLeft(day)` includes `day` itself.
- `dailyGoal(day)` = (remaining at the *start* of `day`) ÷ days left, rounded
  up. Today's own count is excluded so the goal stays fixed during the day.
- Form validation (`lib/utils/validators.dart`, Bangla messages): name
  required, max 40 user-visible characters; target 1–1,000,000; period 1–365
  days; Arabic optional but only Arabic letters, harakat and spaces
  ("শুধু আরবি অক্ষর লিখুন"); meaning optional, max 200.

## Reference docs

- `docs/design-spec.md` — approved Figma design values (colours, sizes,
  per-screen layout 01–07). Follow it exactly for styling.
- `docs/namaz-content.md` — DRAFT religious content (rakat order, 16 prayer
  steps, starter duas). Needs scholar review before release.

## Folder structure

```
lib/
  main.dart              Hive init + MaterialApp (light/dark, ThemeMode.system)
  data/                  Religious content as const Dart data (single source)
  models/                Plain Dart data classes with toMap/fromMap
  services/              Storage (WazifaRepository, PrayerRepository) and
                         pure logic (CalendarStats)
  screens/               Full screens; feature subfolders (wazifa/, calendar/, namaz/, dua/)
  widgets/               Reusable widgets (common.dart: RoundIconButton,
                         BackHeader, DraftNotice; recitation_view.dart)
  theme/app_palette.dart Design tokens (AppPalette ThemeExtension, light + dark)
  theme/app_theme.dart   ThemeData, fonts, layout constants (padding, radius)
  utils/bangla.dart      Bangla digits/number/date formatting and parsing
  utils/dates.dart       Date-only helpers and the yyyy-MM-dd storage key
  utils/validators.dart  Form validators (pure, unit-tested)
assets/fonts/            Bundled fonts + their OFL licenses
assets/audio/            Optional recitation MP3s (README explains naming)
test/                    Unit + widget tests; test/helpers/ has an in-memory repo
```

## Packages

- `material_ui` — Material widgets. This Flutter version (3.50) ships Material
  as a separate package: import `package:material_ui/material_ui.dart`, not
  `package:flutter/material.dart`. Import `package:flutter/services.dart`
  separately for `HapticFeedback`.
- `hive_ce`, `hive_ce_flutter` — local storage. Data is stored as plain maps
  (`Box<Map>`), so there are **no type adapters and no code generation**.
- `flutter_localizations` (SDK) — Bangla for built-in widgets (date picker,
  dialogs). The app locale is fixed to `bn_BD`. In `MaterialApp` use
  `GlobalMaterialLocalizations.delegates` from **material_ui** (it includes the
  Cupertino and Widgets delegates). Don't use the same-named classes from
  `flutter_localizations`: they belong to the framework's old Material and
  don't match material_ui's widgets.
- `just_audio` — plays bundled recitation MP3s.
- `cupertino_icons`, `flutter_lints` (from the template).

**Ask the user before adding any other package** (including `intl`).

## Conventions

- All user-facing text in Bangla. Show every number with `bn()` / `bnNum()`
  and dates with `bnDate()` from `utils/bangla.dart`. Parse user input with
  `parseBnInt()` so both Bangla and ASCII digits are accepted.
- Fonts: `HindSiliguri` is the app-wide font (set in the theme). For Arabic use
  `AppTheme.arabic` (Amiri) with `textDirection: TextDirection.rtl`.
- Colours: use `context.palette` (tokens named after `docs/design-spec.md`,
  e.g. `green900`, `gold500`, `textMuted`). Never hard-code hex values in
  screens. Dark mode = `AppPalette.dark`, derived from the same hues: hero
  green surfaces stay, light surfaces go deep green-black, text/accents swap
  to light variants. Use `heading` (not `green900`) for heading text so it
  stays readable in dark mode.
- Layout: `AppTheme.screenPadH` (18), `screenPadTop` (28), `sectionGap` (14),
  `cardRadius` (18), `touchTarget` (44). Main tabs have no AppBar; they draw
  their own header. Bottom nav is the custom `widgets/app_bottom_nav.dart`.
- Daily goals: use `Wazifa.isActiveOn(day)` / `metGoalOn(day)`; they work for
  past days too (only counts before `day` are used).
- Dates: use `today()` / `dateOnly()` (UTC midnight) for day arithmetic and
  `dateKey()` for storage keys. Never compare `DateTime.now()` directly.
- Hive values come back as `Map<dynamic, dynamic>`: cast each field in
  `fromMap`. Keep models immutable; update with `copyWith` and `save`.
- UI listens to storage with `ValueListenableBuilder(valueListenable:
  repo.listenable())`; no state-management package.
- Widget tests that need storage: `await tester.runAsync(setUpRepo)` from
  `test/helpers/test_app.dart` (in-memory Hive box), and pump
  `DailyIslamApp(home: ...)`.
- Before committing: `flutter analyze` must report no issues, `flutter test`
  must pass, and `flutter build apk --debug` must succeed.
