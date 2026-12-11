# Daily Islam Practice

Flutter Android app (`com.mdshoikat.daily_islam_practice`) for tracking daily
dhikr/wazifa and prayers. **UI language is Bangla.** Fully offline: no
internet, no login, no analytics.

## Features

| Tab (bottom nav) | Status |
|---|---|
| ওজিফা — Wazifa tracker + tasbih counter | Built |
| ক্যালেন্ডার — month grid of daily wazifa completion | Built |
| নামাজ — 5-prayer tracker, prayer times + alarms, waqt detail, per-part step guide, অন্যান্য নামাজ | Built |
| দোয়া — starter duas, detail, "ওজিফা হিসেবে যোগ করুন" | Built |

### Namaz
- Box `prayers`: `yyyy-MM-dd` → list of waqt names read (`PrayerRepository`).
- Weekly circles start Saturday: 5 = green/700, fewer = gold/200, future = bg.
- ALL religious text (rakat order, step texts, Dua Qunut, waqt end
  descriptions) is in
  `lib/data/namaz_content.dart` only. Never put religious text in widgets.
  Screens using it show `DraftNotice` ("খসড়া — আলেম দ্বারা যাচাই চলছে")
  until an alim verifies the content.
- Waqt detail order: hero → "নামাজের পরের আমল" → rakat cards → alarm card.
  Each rakat card ("নিয়ম দেখুন ›") opens `NamazStepsScreen(waqt:,
  partIndex:)` for that part; there is no general "ধাপে ধাপে" button.
- Step guide = `stepsFor(info, part)` (Hanafi rules from the docs section
  "নামাজের ধরন অনুযায়ী পার্থক্য"), driven by `RakatPart.kind`
  (`PrayerKind`): niyyat built from the part; sana in rakat 1 (and rakat 3
  for 4-rakat sunnat ghair muakkadah / nafl); surah every rakat except fard
  rakat 3–4; first sitting tashahhud only, or + durood + dua masura for
  ghair muakkadah / nafl; witr rakat 3: takbir + Dua Qunut before ruku; last
  sitting tashahhud → durood → dua masura → salam. Every takbir between
  postures is a labelled recitation line (`Recitation.audioId`
  `namaz_takbir`): first line of রুকু, last of রুকু থেকে ওঠা, first and last
  of the jalsa, last of দ্বিতীয় সিজদা ("ওঠার সময়"); notes don't repeat them.
  In step cards each line has its own পুরুষ/মহিলা buttons
  (`RecitationView(audioId: r.audioId ?? step.id)`); a step without lines
  keeps one pair in its header. Header "এশা · সুন্নত ৪
  রাকাত", "ধাপ X / N" and the step's rakat ("৩য় রাকাত"). Step ids name the
  text (`namaz_fatiha`), so repeated steps share one audio file.
- The generator is `buildSteps(part:, niyyat:, salatutTasbih:, salamNote:,
  afterSalam:)`; `stepsFor` (waqts), `otherPrayerSteps` and `qazaSteps` wrap
  it. `NamazStepsScreen(title:, steps:, sets:)` shows any guide
  (`.forWaqt(waqt:, partIndex:)` for daily waqts); `sets` > 1 repeats the
  steps ("পরের ২ রাকাত", header "সেট X / N").
- অন্যান্য নামাজ (below the weekly card): `otherPrayers` in
  namaz_content.dart (তাহাজ্জুদ, ইস্তিখারা, সালাতুল হাজত, সালাতুত তাসবীহ,
  কাযা). `OtherPrayerScreen` shows time, rakat, rules, the makruh warning
  (`makruhNaflWarning` / `makruhQazaWarning`), the dua and the guide. Items
  the doc marks "আলেমের মত নিন" carry `askAlimBadge` (`badge` / `duaBadge`).
  Nafl ones use nafl rules (2 rakats; Salatut Tasbih 4 with
  `tasbihTarget` on its 7 positions per rakat). In the guide each of those steps shows
  `TasbihStepCounter`: its own count (15 or 10, vibrates once at the
  target, no further counting), a reset button, and the rakat total out of
  ৭৫. Counts live in the screen state only (not saved). Qaza guides use the fard /
  witr rules with the qaza niyyat.
- Qaza tracker (`QazaTracker`, on the কাযা detail screen; box `qaza`,
  `QazaRepository`): owed per ফজর/যোহর/আসর/মাগরিব/এশা/বিতর (tap to edit),
  "+১ আদায় করলাম" with undo in the SnackBar, total remaining + progress
  (made up / (made up + remaining)), optional daily goal, history per day
  (`day.<yyyy-MM-dd>`). "হিসাব করুন" adds `estimateMissedDays` (year = 365,
  month = 30 days) to every prayer.
- Daily tracker: a waqt not ticked after its end time shows "কাযা তালিকায়
  যোগ করুন" (adds 1 owed, once per waqt and day; then "কাযা তালিকায় আছে").
  Isha ends at the next day's Fajr, so after today's Fajr an unticked
  Isha of yesterday shows a banner on today's screen, but only once
  something has ever been ticked (`PrayerRepository.hasAnyRecord`), so a
  fresh install doesn't ask ("পড়েছিলাম" ticks it,
  "কাযা তালিকায় যোগ করুন" adds it). Adding Isha asks "বিতরও কি পড়া
  হয়নি?" (checkbox, off by default) to add one witr too.
  `NamazScreen(clock:)` lets tests set the time.

### Duas
- All dua text is in `lib/data/duas.dart` only (id, name, arabic,
  pronunciation, meaning, fazilat + reference). Fazilat stays empty until it
  has a verified hadith reference; the section is hidden while empty.
- "ওজিফা হিসেবে যোগ করুন" opens `WazifaFormScreen(initialName:,
  initialArabic:, initialMeaning:)`; the form pops `true` on save.
- Dua Arabic must pass `validateArabic` (a test checks this).

### Audio
- Two voices: male `assets/audio/<id>.mp3`, female
  `assets/audio/<id>_female.mp3`; id = `NamazStep.id`, `Dua.id` or
  `OtherPrayerInfo.duaId` (naming in `assets/audio/README.md`). There is no
  voice setting: `AudioPlayButton(id:)` (on each step line, dua detail, other-prayer
  duas) shows two round buttons labelled "পুরুষ" / "মহিলা" (keys
  `play-<id>`, `play-<id>_female`). Each plays only its own file (no
  fallback); a missing file's button is dimmed and a tap shows the SnackBar
  "এই অংশের অডিও শীঘ্রই আসছে". `AudioService` works with file stems
  (`toggle(file)`, `hasAudio(file)`, `playingId` = stem). One shared
  `just_audio` player (created on first play), so starting one stops the
  other. `AudioService.init()` reads the asset manifest at startup. The
  button stops its audio when disposed. Widget tests can set
  `AudioService.instance.available` and `dryRun` (no plugin calls).

### Prayer times & alarms
- `lib/services/prayer_times_service.dart` (pure Dart): `adhan` with
  Karachi method + Asr Hanafi, converted to Asia/Dhaka with `timezone`. All
  cities (`lib/data/cities.dart`, the 8 division cities, default ঢাকা) are
  in Bangladesh, so the zone is fixed and `flutter_timezone` is not used.
- Waqt end: Fajr → sunrise, Dhuhr → Asr, Asr → Maghrib, Maghrib → Isha,
  Isha → next Fajr. Alarm modes: at start / start + 10 min / end − 20 min.
- Box `settings` (`SettingsRepository`): `cityId`, `alarm.<waqt>`
  ({enabled, mode}), `alarmSound`, `tahajjud` ({rakats, alarmEnabled,
  minutesBeforeFajr}; default 8 rakats, alarm off, 60 min).
- `AlarmScheduler.rescheduleAll()` cancels all and schedules the next 7 days
  (`planAlarms`) plus Tahajjud alarms (`planTahajjud`, ids from
  `tahajjudIdBase` 1000, 'ফজরের X আগে'; choices `tahajjudAlarmOffsets`).
  Called on app start, on resume (`HomeShell` lifecycle) and
  after any alarm/city/sound change. After reboot/app update the plugin's
  `ScheduledNotificationBootReceiver` (AndroidManifest) restores them.
  Before `init()` (widget tests) every scheduler method is a no-op.
- Permissions: `ensureAlarmPermissions` (widgets/alarm_controls.dart) explains
  in Bangla, then asks for POST_NOTIFICATIONS and SCHEDULE_EXACT_ALARM.
  Without exact permission alarms use inexact timing.
- Android: compileSdk ≥ 37 and core library desugaring are required by
  flutter_local_notifications 23 (`android/app/build.gradle.kts`).
- Custom azan (not shipped yet): put the file at BOTH
  `assets/audio/azan.mp3` (enables the "আজান" choice) and
  `android/app/src/main/res/raw/azan.mp3` (the sound Android plays), then
  add `res/raw/keep.xml` with `tools:keep="@raw/azan"` so release builds
  don't strip it. If the raw file is missing, scheduling falls back to the
  default sound.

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
  services/              Storage (Wazifa/Prayer/Settings/QazaRepository), pure logic
                         (CalendarStats, prayer_times_service), plugins
                         (AudioService, AlarmScheduler)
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
- `adhan` (prayer times), `timezone` (Asia/Dhaka), `flutter_local_notifications`
  (scheduled alarms). Gradle also needs `desugar_jdk_libs` for the latter.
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
