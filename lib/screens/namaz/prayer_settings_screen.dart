import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cities.dart';
import '../../services/alarm_scheduler.dart';
import '../../services/prayer_times_service.dart';
import '../../services/settings_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../widgets/alarm_controls.dart';
import '../../widgets/common.dart';

/// নামাজের সময় সেটিংস: city, calculation method, alarm sound.
class PrayerSettingsScreen extends StatelessWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final settings = SettingsRepository.instance;
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<Box<dynamic>>(
          valueListenable: settings.listenable(),
          builder: (context, _, _) {
            final selected = settings.city;
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
              ),
              children: [
                const BackHeader(title: 'নামাজের সময় সেটিংস'),
                const SizedBox(height: AppTheme.sectionGap),
                const SectionTitle('শহর'),
                const SizedBox(height: 4),
                Text(
                  'নিকটতম বিভাগীয় শহর বেছে নিন',
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
                const SizedBox(height: 8),
                _Card(
                  child: Column(
                    children: [
                      for (final c in cities) ...[
                        if (c != cities.first) const Divider(height: 1),
                        ListTile(
                          key: Key('city-${c.id}'),
                          minTileHeight: 52,
                          title: Text(
                            c.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: c.id == selected.id
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: p.textPrimary,
                            ),
                          ),
                          trailing: c.id == selected.id
                              ? Icon(Icons.check_circle, color: p.green700)
                              : null,
                          onTap: () async {
                            await settings.setCity(c);
                            await AlarmScheduler.instance.rescheduleAll();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                const SectionTitle('হিসাবের পদ্ধতি'),
                const SizedBox(height: 8),
                _Card(
                  child: ListTile(
                    leading: Icon(Icons.calculate_outlined, color: p.gold700),
                    title: Text(
                      calculationMethodLabel,
                      style: TextStyle(fontSize: 14, color: p.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                const SectionTitle('অ্যালার্ম'),
                const SizedBox(height: 8),
                _Card(
                  child: ListTile(
                    leading: Icon(Icons.music_note, color: p.gold700),
                    title: const Text('শব্দ'),
                    subtitle: Text(settings.alarmSound.label),
                    trailing: Icon(Icons.chevron_right, color: p.textMuted),
                    onTap: () => pickAlarmSound(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'প্রতিটি ওয়াক্তের অ্যালার্ম নামাজ পাতার ঘণ্টা বোতাম বা '
                  'ওয়াক্তের পাতা থেকে চালু করুন। পরের ৭ দিনের অ্যালার্ম সেট '
                  'থাকে; অ্যাপ খুললে আবার নবায়ন হয়।',
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
