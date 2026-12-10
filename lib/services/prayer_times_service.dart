import 'package:adhan/adhan.dart' as adhan;
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/cities.dart';
import '../data/namaz_content.dart';
import '../models/alarm_settings.dart';

/// Prayer-time calculation (Karachi method, Asr Hanafi) and alarm planning.
/// Pure Dart: no Flutter or plugin calls, so it is fully unit-testable.

bool _tzReady = false;

/// Loads time-zone data once. Call before anything else in this file.
void ensureTimeZones() {
  if (_tzReady) return;
  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation(appTimeZone));
  _tzReady = true;
}

tz.Location get appLocation {
  ensureTimeZones();
  return tz.getLocation(appTimeZone);
}

/// Calculation settings used everywhere: Karachi method, Asr Hanafi.
adhan.CalculationParameters calculationParameters() {
  final params = adhan.CalculationMethod.karachi.getParameters();
  params.madhab = adhan.Madhab.hanafi;
  return params;
}

/// Human-readable description of [calculationParameters].
const String calculationMethodLabel =
    'করাচি (ইউনিভার্সিটি অব ইসলামিক সায়েন্সেস) · আসর: হানাফি';

/// Prayer times for one calendar day in one city, in Asia/Dhaka time.
class DayPrayerTimes {
  DayPrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.nextFajr,
  });

  final tz.TZDateTime fajr;
  final tz.TZDateTime sunrise;
  final tz.TZDateTime dhuhr;
  final tz.TZDateTime asr;
  final tz.TZDateTime maghrib;
  final tz.TZDateTime isha;

  /// Fajr of the following day (end of Isha).
  final tz.TZDateTime nextFajr;

  tz.TZDateTime startOf(Waqt w) => switch (w) {
    Waqt.fajr => fajr,
    Waqt.dhuhr => dhuhr,
    Waqt.asr => asr,
    Waqt.maghrib => maghrib,
    Waqt.isha => isha,
  };

  /// End of the waqt: Fajr → sunrise, Dhuhr → Asr, Asr → Maghrib,
  /// Maghrib → Isha, Isha → next Fajr.
  tz.TZDateTime endOf(Waqt w) => switch (w) {
    Waqt.fajr => sunrise,
    Waqt.dhuhr => asr,
    Waqt.asr => maghrib,
    Waqt.maghrib => isha,
    Waqt.isha => nextFajr,
  };
}

/// Prayer times for the calendar day [date] (year/month/day are used).
DayPrayerTimes prayerTimesFor(DateTime date, City city) {
  final loc = appLocation;
  final coords = adhan.Coordinates(city.latitude, city.longitude);
  final params = calculationParameters();

  adhan.PrayerTimes calc(DateTime d) => adhan.PrayerTimes.utc(
    coords,
    adhan.DateComponents(d.year, d.month, d.day),
    params,
  );

  tz.TZDateTime local(DateTime utc) => tz.TZDateTime.from(utc, loc);

  final t = calc(date);
  final next = calc(DateTime.utc(date.year, date.month, date.day + 1));
  return DayPrayerTimes(
    fajr: local(t.fajr),
    sunrise: local(t.sunrise),
    dhuhr: local(t.dhuhr),
    asr: local(t.asr),
    maghrib: local(t.maghrib),
    isha: local(t.isha),
    nextFajr: local(next.fajr),
  );
}

/// When the alarm for [waqt] rings on the day of [times].
tz.TZDateTime alarmTimeFor(AlarmMode mode, DayPrayerTimes times, Waqt waqt) {
  final start = times.startOf(waqt);
  return switch (mode) {
    AlarmMode.atStart => start,
    AlarmMode.tenMinAfter => start.add(const Duration(minutes: 10)),
    AlarmMode.twentyMinBeforeEnd => () {
      final t = times.endOf(waqt).subtract(const Duration(minutes: 20));
      return t.isBefore(start) ? start : t;
    }(),
  };
}

/// One alarm to schedule.
class PlannedAlarm {
  const PlannedAlarm({
    required this.id,
    required this.waqt,
    required this.mode,
    required this.time,
    required this.waqtStart,
    required this.waqtEnd,
  });

  /// Notification id, unique within one plan.
  final int id;
  final Waqt waqt;
  final AlarmMode mode;
  final tz.TZDateTime time;
  final tz.TZDateTime waqtStart;
  final tz.TZDateTime waqtEnd;
}

/// Alarms for the next [days] days (today included) that are still in the
/// future, for every enabled waqt.
List<PlannedAlarm> planAlarms({
  required DateTime now,
  required City city,
  required Map<Waqt, WaqtAlarm> alarms,
  int days = 7,
}) {
  final loc = appLocation;
  final nowLocal = tz.TZDateTime.from(now, loc);
  final plan = <PlannedAlarm>[];
  for (var d = 0; d < days; d++) {
    final date = DateTime.utc(nowLocal.year, nowLocal.month, nowLocal.day + d);
    final times = prayerTimesFor(date, city);
    for (final w in Waqt.values) {
      final setting = alarms[w];
      if (setting == null || !setting.enabled) continue;
      final time = alarmTimeFor(setting.mode, times, w);
      if (!time.isAfter(nowLocal)) continue;
      plan.add(
        PlannedAlarm(
          id: d * Waqt.values.length + w.index + 1,
          waqt: w,
          mode: setting.mode,
          time: time,
          waqtStart: times.startOf(w),
          waqtEnd: times.endOf(w),
        ),
      );
    }
  }
  return plan;
}

/// One Tahajjud alarm: [minutesBefore] minutes before [fajr].
class PlannedTahajjud {
  const PlannedTahajjud({
    required this.id,
    required this.time,
    required this.fajr,
    required this.minutesBefore,
  });

  /// Notification id; [tahajjudIdBase] + day, so it never clashes with
  /// waqt alarm ids (1…35).
  final int id;
  final tz.TZDateTime time;
  final tz.TZDateTime fajr;
  final int minutesBefore;
}

const int tahajjudIdBase = 1000;

/// Tahajjud alarms before each Fajr of the next [days] days that are still in
/// the future. Empty when the alarm is off.
List<PlannedTahajjud> planTahajjud({
  required DateTime now,
  required City city,
  required TahajjudSettings setting,
  int days = 7,
}) {
  if (!setting.alarmEnabled) return const [];
  final nowLocal = tz.TZDateTime.from(now, appLocation);
  final plan = <PlannedTahajjud>[];
  for (var d = 0; d <= days; d++) {
    final date = DateTime.utc(nowLocal.year, nowLocal.month, nowLocal.day + d);
    final fajr = prayerTimesFor(date, city).fajr;
    final time = fajr.subtract(Duration(minutes: setting.minutesBeforeFajr));
    if (!time.isAfter(nowLocal)) continue;
    plan.add(
      PlannedTahajjud(
        id: tahajjudIdBase + d,
        time: time,
        fajr: fajr,
        minutesBefore: setting.minutesBeforeFajr,
      ),
    );
    if (plan.length == days) break;
  }
  return plan;
}

/// When the Tahajjud alarm would next ring with [minutesBeforeFajr] (shown
/// next to each choice, whether the alarm is on or not).
tz.TZDateTime nextTahajjudTime({
  required DateTime now,
  required City city,
  required int minutesBeforeFajr,
}) => planTahajjud(
  now: now,
  city: city,
  setting: TahajjudSettings(
    alarmEnabled: true,
    minutesBeforeFajr: minutesBeforeFajr,
  ),
  days: 1,
).first.time;
