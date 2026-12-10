import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/namaz_content.dart';
import '../models/alarm_settings.dart';
import '../utils/bangla.dart';
import 'audio_service.dart';
import 'prayer_times_service.dart';
import 'settings_repository.dart';

/// Schedules prayer-time alarms as local notifications.
///
/// - [rescheduleAll] cancels everything and schedules the next 7 days from
///   the saved settings. It runs on app start, on resume and whenever an
///   alarm setting or the city changes.
/// - After a reboot or app update the plugin's boot receiver (declared in
///   AndroidManifest.xml) restores the already-scheduled notifications.
/// - Until [init] has run (e.g. in widget tests) every method is a no-op.
class AlarmScheduler {
  AlarmScheduler._();

  static final AlarmScheduler instance = AlarmScheduler._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  bool get isReady => _ready;

  /// Channel ids. A channel's sound can't change after creation, so each
  /// sound has its own channel.
  static const String _standardChannel = 'prayer_alarm';
  static const String _azanChannel = 'prayer_alarm_azan';

  /// Android raw resource name for the custom azan (res/raw/azan.mp3).
  static const String azanRawResource = 'azan';

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (_ready) return;
    ensureTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  /// Whether the azan sound can be offered: the azan file is bundled.
  bool get azanAvailable => AudioService.instance.hasAudio('azan');

  Future<bool> notificationsEnabled() async {
    if (!_ready) return true;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestNotifications() async {
    if (!_ready) return true;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  Future<bool> canScheduleExact() async {
    if (!_ready) return true;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  /// Opens the system "Alarms & reminders" permission screen if needed.
  Future<bool> requestExact() async {
    if (!_ready) return true;
    return await _android?.requestExactAlarmsPermission() ?? false;
  }

  /// Cancels all prayer alarms and schedules the next 7 days.
  Future<void> rescheduleAll() async {
    if (!_ready) return;
    try {
      final settings = SettingsRepository.instance;
      await _plugin.cancelAll();
      final plan = planAlarms(
        now: DateTime.now(),
        city: settings.city,
        alarms: settings.alarms,
      );
      final tahajjud = planTahajjud(
        now: DateTime.now(),
        city: settings.city,
        setting: settings.tahajjud,
      );
      if (plan.isEmpty && tahajjud.isEmpty) return;

      final exact = await canScheduleExact();
      final mode = exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      var sound = settings.alarmSound;
      if (sound == AlarmSound.azan && !azanAvailable) {
        sound = AlarmSound.standard;
      }

      Future<void> scheduleOne(
        int id,
        DateTime time,
        String title,
        String body,
      ) async {
        try {
          await _schedule(id, time, title, body, mode, sound);
        } on PlatformException catch (e) {
          // e.g. azan selected but res/raw/azan.mp3 missing: use default.
          if (sound == AlarmSound.azan) {
            debugPrint('AlarmScheduler: azan sound failed ($e), using default');
            sound = AlarmSound.standard;
            await _schedule(id, time, title, body, mode, sound);
          } else {
            rethrow;
          }
        }
      }

      for (final a in plan) {
        await scheduleOne(a.id, a.time, alarmTitle(a), alarmBody(a));
      }
      for (final t in tahajjud) {
        await scheduleOne(t.id, t.time, tahajjudTitle, tahajjudBody(t));
      }
    } catch (e, st) {
      debugPrint('AlarmScheduler: reschedule failed: $e\n$st');
    }
  }

  Future<void> _schedule(
    int id,
    DateTime time,
    String title,
    String body,
    AndroidScheduleMode mode,
    AlarmSound sound,
  ) {
    final azan = sound == AlarmSound.azan;
    return _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(time, appLocation),
      androidScheduleMode: mode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          azan ? _azanChannel : _standardChannel,
          azan ? 'নামাজের অ্যালার্ম (আজান)' : 'নামাজের অ্যালার্ম',
          channelDescription: 'নামাজের ওয়াক্তের সময় মনে করিয়ে দেয়',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          playSound: true,
          sound: azan
              ? const RawResourceAndroidNotificationSound(azanRawResource)
              : null,
        ),
      ),
    );
  }

  @visibleForTesting
  static const String tahajjudTitle = 'তাহাজ্জুদের সময়';

  @visibleForTesting
  static String tahajjudBody(PlannedTahajjud t) =>
      'ফজরের ${bnMinutes(t.minutesBefore)} আগে · ফজর শুরু ${bnTime(t.fajr)}';

  @visibleForTesting
  static String alarmTitle(PlannedAlarm a) =>
      '${waqtInfo(a.waqt).prayerTitle}ের সময়'; // ফজরের নামাজের সময়

  @visibleForTesting
  static String alarmBody(PlannedAlarm a) {
    final of = waqtInfo(a.waqt).possessive; // ফজরের
    return switch (a.mode) {
      AlarmMode.atStart => '$of ওয়াক্ত শুরু হয়েছে (${bnTime(a.waqtStart)})',
      AlarmMode.tenMinAfter =>
        '$of ওয়াক্ত শুরু হয়েছে ${bnTime(a.waqtStart)}-এ',
      AlarmMode.twentyMinBeforeEnd =>
        '$of ওয়াক্ত ২০ মিনিট পর শেষ হবে (${bnTime(a.waqtEnd)})',
    };
  }
}
