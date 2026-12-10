import 'package:material_ui/material_ui.dart';

import '../data/namaz_content.dart';
import '../models/alarm_settings.dart';
import '../services/alarm_scheduler.dart';
import '../services/settings_repository.dart';

/// Asks for notification and exact-alarm permission, explaining why in
/// Bangla first. Returns false if notifications are not allowed (alarms
/// can't work). Exact-alarm refusal still returns true: alarms then use
/// inexact timing and may ring a few minutes late.
Future<bool> ensureAlarmPermissions(BuildContext context) async {
  final scheduler = AlarmScheduler.instance;
  if (!scheduler.isReady) return true; // tests / unsupported platform
  final messenger = ScaffoldMessenger.of(context);

  if (!await scheduler.notificationsEnabled()) {
    if (!context.mounted) return false;
    final go = await _explain(
      context,
      title: 'নোটিফিকেশনের অনুমতি দরকার',
      body:
          'নামাজের ওয়াক্ত হলে মনে করিয়ে দিতে অ্যাপটির নোটিফিকেশন পাঠানোর '
          'অনুমতি দরকার। পরের ধাপে "অনুমতি দিন" (Allow) চাপুন।',
    );
    if (!go) return false;
    final granted = await scheduler.requestNotifications();
    if (!granted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'অনুমতি ছাড়া অ্যালার্ম বাজানো যাবে না। ফোনের সেটিংস '
            'থেকে এই অ্যাপের নোটিফিকেশন চালু করুন।',
          ),
        ),
      );
      return false;
    }
  }

  if (!await scheduler.canScheduleExact()) {
    if (!context.mounted) return true;
    final go = await _explain(
      context,
      title: 'ঠিক সময়ে অ্যালার্ম',
      body:
          'অ্যালার্ম যেন ঠিক ওয়াক্তের সময়ে বাজে, সে জন্য "অ্যালার্ম ও '
          'রিমাইন্ডার" অনুমতি দরকার। পরের পাতায় এই অ্যাপের সুইচটি চালু করে '
          'ফিরে আসুন। অনুমতি না দিলে অ্যালার্ম কয়েক মিনিট দেরিতে বাজতে পারে।',
    );
    if (go) await scheduler.requestExact();
  }
  return true;
}

Future<bool> _explain(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('এখন নয়'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('অনুমতি দিন'),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Saves [alarm] for [waqt] (asking for permission when turning it on) and
/// reschedules all alarms.
Future<void> updateWaqtAlarm(
  BuildContext context,
  Waqt waqt,
  WaqtAlarm alarm,
) async {
  final settings = SettingsRepository.instance;
  final wasOn = settings.alarmFor(waqt).enabled;
  if (alarm.enabled && !wasOn) {
    final ok = await ensureAlarmPermissions(context);
    if (!ok) return;
  }
  await settings.setAlarm(waqt, alarm);
  await AlarmScheduler.instance.rescheduleAll();
}

/// Bell button handler: toggles the waqt's alarm on/off.
Future<void> toggleWaqtAlarm(BuildContext context, Waqt waqt) {
  final current = SettingsRepository.instance.alarmFor(waqt);
  return updateWaqtAlarm(
    context,
    waqt,
    current.copyWith(enabled: !current.enabled),
  );
}

/// Bottom sheet to choose the alarm sound.
Future<void> pickAlarmSound(BuildContext context) async {
  final settings = SettingsRepository.instance;
  final azanOk = AlarmScheduler.instance.azanAvailable;
  final picked = await showModalBottomSheet<AlarmSound>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in AlarmSound.values)
            ListTile(
              enabled: s != AlarmSound.azan || azanOk,
              title: Text(s.label),
              subtitle: s == AlarmSound.azan && !azanOk
                  ? const Text('আজানের অডিও ফাইল এখনো যোগ করা হয়নি')
                  : null,
              trailing: settings.alarmSound == s
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(context).pop(s),
            ),
        ],
      ),
    ),
  );
  if (picked == null) return;
  await settings.setAlarmSound(picked);
  await AlarmScheduler.instance.rescheduleAll();
}

/// Saves the Tahajjud settings (asking for permission when the alarm is
/// turned on) and reschedules all alarms.
Future<void> updateTahajjud(
  BuildContext context,
  TahajjudSettings value,
) async {
  final settings = SettingsRepository.instance;
  if (value.alarmEnabled && !settings.tahajjud.alarmEnabled) {
    final ok = await ensureAlarmPermissions(context);
    if (!ok) return;
  }
  await settings.setTahajjud(value);
  await AlarmScheduler.instance.rescheduleAll();
}
