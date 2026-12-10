import 'package:material_ui/material_ui.dart';

import '../../data/namaz_content.dart';
import '../../models/alarm_settings.dart';
import '../../services/prayer_repository.dart';
import '../../services/prayer_times_service.dart';
import '../../services/settings_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/alarm_controls.dart';
import '../../widgets/common.dart';
import 'namaz_steps_screen.dart';

/// ওয়াক্ত বিস্তারিত (design 05): rakat order for one waqt.
class WaqtDetailScreen extends StatelessWidget {
  const WaqtDetailScreen({super.key, required this.waqt});

  final Waqt waqt;

  @override
  Widget build(BuildContext context) {
    final info = waqtInfo(waqt);
    final repo = PrayerRepository.instance;
    final settings = SettingsRepository.instance;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            repo.listenable(),
            settings.listenable(),
          ]),
          builder: (context, _) {
            final now = today();
            final read = repo.isRead(now, waqt);
            final times = prayerTimesFor(now, settings.city);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
              ),
              children: [
                BackHeader(title: info.prayerTitle),
                const SizedBox(height: 10),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: DraftNotice(),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _Hero(
                  info: info,
                  start: times.startOf(waqt),
                  end: times.endOf(waqt),
                  read: read,
                  onToggleRead: () => repo.toggle(now, waqt),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _RowCard(
                  key: const Key('after-prayer-amal'),
                  icon: Icons.auto_awesome,
                  title: 'নামাজের পরের আমল',
                  onTap: () => showComingSoon(context),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                SectionTitle(
                  'মোট ${bn(info.totalRakats)} রাকাত — এই ক্রমে পড়ুন',
                ),
                const SizedBox(height: 10),
                _RakatGrid(
                  parts: info.parts,
                  onOpen: (i) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          NamazStepsScreen.forWaqt(waqt: waqt, partIndex: i),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _AlarmCard(
                  waqt: waqt,
                  alarm: settings.alarmFor(waqt),
                  sound: settings.alarmSound,
                  times: times,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.info,
    required this.start,
    required this.end,
    required this.read,
    required this.onToggleRead,
  });

  final WaqtInfo info;
  final DateTime start;
  final DateTime end;
  final bool read;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.green900,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'আজকের ওয়াক্ত শুরু',
                      style: TextStyle(fontSize: 13, color: p.textOnDarkMuted),
                    ),
                    Text(
                      bnTime(start),
                      key: const Key('waqt-start'),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              _ReadChip(read: read, onTap: onToggleRead),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'ওয়াক্ত থাকে ${info.endsAt} (${bnTime(end)})',
            style: TextStyle(fontSize: 14, color: p.textOnDarkMuted),
          ),
        ],
      ),
    );
  }
}

class _ReadChip extends StatelessWidget {
  const _ReadChip({required this.read, required this.onTap});

  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: read ? p.gold500 : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: p.gold500)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('read-chip'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTheme.touchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            read ? 'পড়া হয়েছে ✓' : 'পড়েছি',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: read ? p.green900 : p.gold500,
            ),
          ),
        ),
      ),
    );
  }
}

class _RakatGrid extends StatelessWidget {
  const _RakatGrid({required this.parts, required this.onOpen});

  final List<RakatPart> parts;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 10.0;
        final width = (c.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < parts.length; i++)
              SizedBox(
                width: width,
                child: _RakatCard(
                  key: Key('rakat-part-$i'),
                  number: i + 1,
                  part: parts[i],
                  onTap: () => onOpen(i),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RakatCard extends StatelessWidget {
  const _RakatCard({
    super.key,
    required this.number,
    required this.part,
    required this.onTap,
  });

  final int number;
  final RakatPart part;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fard = part.isFard;
    return Material(
      color: fard ? p.mint100 : p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fard ? p.mint100 : p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.green900,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  bn(number),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    bn(part.count),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: p.heading,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'রাকাত',
                    style: TextStyle(fontSize: 13, color: p.textMuted),
                  ),
                ],
              ),
              Text(
                part.type,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: fard ? p.onMint : p.textPrimary,
                ),
              ),
              if (part.subLabel != null)
                Text(
                  part.subLabel!,
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
              const SizedBox(height: 8),
              Text(
                'নিয়ম দেখুন ›',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.gold700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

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
      child: ListTile(
        minTileHeight: 56,
        leading: Icon(icon, color: p.gold700),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: p.heading,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: p.textMuted),
        onTap: onTap,
      ),
    );
  }
}

/// Alarm card: switch, when to ring, sound.
class _AlarmCard extends StatelessWidget {
  const _AlarmCard({
    required this.waqt,
    required this.alarm,
    required this.sound,
    required this.times,
  });

  final Waqt waqt;
  final WaqtAlarm alarm;
  final AlarmSound sound;
  final DayPrayerTimes times;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  alarm.enabled
                      ? Icons.notifications_active
                      : Icons.notifications_off_outlined,
                  color: p.gold700,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'অ্যালার্ম',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: p.heading,
                    ),
                  ),
                ),
                Switch(
                  key: const Key('alarm-switch'),
                  value: alarm.enabled,
                  onChanged: (on) => updateWaqtAlarm(
                    context,
                    waqt,
                    alarm.copyWith(enabled: on),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in AlarmMode.values)
                    _ModeChip(
                      key: Key('alarm-mode-${m.name}'),
                      label: m.label,
                      time: bnTime(alarmTimeFor(m, times, waqt)),
                      selected: alarm.mode == m,
                      enabled: alarm.enabled,
                      onTap: () => updateWaqtAlarm(
                        context,
                        waqt,
                        alarm.copyWith(mode: m),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Divider(),
            ListTile(
              contentPadding: const EdgeInsets.only(right: 8),
              minTileHeight: 48,
              leading: Icon(Icons.music_note, color: p.gold700),
              title: const Text('শব্দ'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(sound.label, style: TextStyle(color: p.textMuted)),
                  Icon(Icons.chevron_right, color: p.textMuted),
                ],
              ),
              onTap: () => pickAlarmSound(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    super.key,
    required this.label,
    required this.time,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String time;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = selected && enabled;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: active ? p.green900 : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: active ? p.green900 : p.borderStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTheme.touchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : p.textPrimary,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: active ? p.goldLight : p.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
