import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../data/namaz_content.dart';
import '../../services/prayer_repository.dart';
import '../../services/qaza_repository.dart';
import '../../services/prayer_times_service.dart';
import '../../services/settings_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/alarm_controls.dart';
import '../../widgets/common.dart';
import 'other_prayer_screen.dart';
import 'prayer_settings_screen.dart';
import 'waqt_detail_screen.dart';

/// নামাজ tab (design 04): today's 5 prayers and this week's summary.
class NamazScreen extends StatelessWidget {
  const NamazScreen({super.key, this.clock = DateTime.now});

  /// Current time (tests set it to check the "কাযা" offer).
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final repo = PrayerRepository.instance;
    final settings = SettingsRepository.instance;
    final qaza = QazaRepository.instance;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            repo.listenable(),
            settings.listenable(),
            qaza.listenable(),
          ]),
          builder: (context, _) {
            final clockNow = clock();
            final now = dateOnly(clockNow);
            final nowLocal = tz.TZDateTime.from(clockNow, appLocation);
            final read = repo.readOn(now);
            final city = settings.city;
            final times = prayerTimesFor(now, city);
            final yesterday = now.subtract(const Duration(days: 1));
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'নামাজ',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: p.heading,
                            ),
                          ),
                          Text(
                            '${city.name} · আজকের সময়সূচি',
                            style: TextStyle(fontSize: 13, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      key: const Key('prayer-settings'),
                      icon: Icons.settings_outlined,
                      tooltip: 'সেটিংস',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrayerSettingsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _TodaySummary(read: read),
                if (repo.hasAnyRecord &&
                    !repo.isRead(yesterday, Waqt.isha) &&
                    nowLocal.isAfter(times.fajr) &&
                    !qaza.wasAdded(yesterday, Waqt.isha)) ...[
                  const SizedBox(height: 10),
                  _MissedIshaBanner(
                    onRead: () => repo.setRead(yesterday, Waqt.isha, true),
                    onAdd: () =>
                        _addQaza(context, yesterday, waqtInfo(Waqt.isha)),
                  ),
                ],
                for (final info in waqts) ...[
                  const SizedBox(height: 10),
                  PrayerRow(
                    info: info,
                    read: read.contains(info.waqt),
                    timeText: bnTime(times.startOf(info.waqt)),
                    alarmOn: settings.alarmFor(info.waqt).enabled,
                    missed:
                        !read.contains(info.waqt) &&
                        nowLocal.isAfter(times.endOf(info.waqt)),
                    qazaAdded: qaza.wasAdded(now, info.waqt),
                    onAddQaza: () => _addQaza(context, now, info),
                    onBell: () => toggleWaqtAlarm(context, info.waqt),
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      repo.toggle(now, info.waqt);
                    },
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WaqtDetailScreen(waqt: info.waqt),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppTheme.sectionGap),
                _WeekCard(repo: repo, today: now),
                const SizedBox(height: AppTheme.sectionGap),
                const SectionTitle('অন্যান্য নামাজ'),
                for (final o in otherPrayers) ...[
                  const SizedBox(height: 10),
                  _OtherPrayerCard(info: o),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _addQaza(
    BuildContext context,
    DateTime day,
    WaqtInfo info,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    var witr = false;
    if (info.waqt == Waqt.isha) {
      final answer = await _askWitr(context);
      if (answer == null) return;
      witr = answer;
    }
    await QazaRepository.instance.addFromTracker(
      day,
      info.waqt,
      alsoWitr: witr,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            witr
                ? '${info.possessive} নামাজ ও বিতর কাযা তালিকায় যোগ হয়েছে'
                : '${info.possessive} নামাজ কাযা তালিকায় যোগ হয়েছে',
          ),
        ),
      );
  }

  /// Isha qaza: also add witr? Null when cancelled.
  Future<bool?> _askWitr(BuildContext context) {
    var witr = false;
    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('এশার কাযা যোগ করুন'),
          content: CheckboxListTile(
            key: const Key('qaza-witr-check'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: witr,
            onChanged: (v) => setState(() => witr = v ?? false),
            title: const Text('বিতরও কি পড়া হয়নি?'),
            subtitle: const Text('টিক দিলে বিতরের কাযাও যোগ হবে'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('বাতিল'),
            ),
            FilledButton(
              key: const Key('qaza-isha-add'),
              onPressed: () => Navigator.of(context).pop(witr),
              child: const Text('যোগ করুন'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.read});

  final Set<Waqt> read;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: p.green900,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'আজ পড়েছেন',
            style: TextStyle(fontSize: 13, color: p.textOnDarkMuted),
          ),
          Text(
            '${bn(read.length)} / ৫ ওয়াক্ত',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final w in Waqt.values) ...[
                if (w.index > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: read.contains(w) ? p.gold500 : p.greenTrack,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// One prayer row: checkbox · name/status · bell · chevron.
class PrayerRow extends StatelessWidget {
  const PrayerRow({
    super.key,
    required this.info,
    required this.read,
    required this.onToggle,
    required this.onOpen,
    this.timeText,
    this.alarmOn = false,
    this.onBell,
    this.missed = false,
    this.qazaAdded = false,
    this.onAddQaza,
  });

  final WaqtInfo info;
  final bool read;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  /// Waqt start time, when known.
  final String? timeText;
  final bool alarmOn;
  final VoidCallback? onBell;

  /// Not ticked and the waqt has ended: offer "কাযা তালিকায় যোগ করুন".
  final bool missed;
  final bool qazaAdded;
  final VoidCallback? onAddQaza;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final status = read ? 'আলহামদুলিল্লাহ, পড়া হয়েছে' : 'এখনো পড়া হয়নি';
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('prayer-row-${info.waqt.name}'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Row(
            children: [
              _Checkbox(
                key: Key('prayer-check-${info.waqt.name}'),
                checked: read,
                label: info.name,
                onTap: onToggle,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: p.heading,
                      ),
                    ),
                    Text(
                      timeText == null ? status : '$timeText · $status',
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                    ),
                    if (missed && qazaAdded)
                      Text(
                        'কাযা তালিকায় আছে',
                        key: Key('qaza-added-${info.waqt.name}'),
                        style: TextStyle(fontSize: 13, color: p.gold700),
                      )
                    else if (missed && onAddQaza != null)
                      TextButton(
                        key: Key('add-qaza-${info.waqt.name}'),
                        onPressed: onAddQaza,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 36),
                          foregroundColor: p.gold700,
                        ),
                        child: const Text('কাযা তালিকায় যোগ করুন'),
                      ),
                  ],
                ),
              ),
              Opacity(
                opacity: alarmOn ? 1 : 0.45,
                child: RoundIconButton(
                  key: Key('bell-${info.waqt.name}'),
                  icon: alarmOn
                      ? Icons.notifications_active
                      : Icons.notifications_off_outlined,
                  tooltip: alarmOn ? 'অ্যালার্ম চালু' : 'অ্যালার্ম বন্ধ',
                  background: p.gold100,
                  foreground: p.gold700,
                  onPressed: onBell ?? () => showComingSoon(context),
                ),
              ),
              Icon(Icons.chevron_right, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({
    super.key,
    required this.checked,
    required this.label,
    required this.onTap,
  });

  final bool checked;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      checked: checked,
      label: '$label পড়া হয়েছে',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: AppTheme.touchTarget,
          height: AppTheme.touchTarget,
          decoration: BoxDecoration(
            color: checked ? p.green700 : p.surface,
            borderRadius: BorderRadius.circular(12),
            border: checked
                ? null
                : Border.all(color: p.checkboxBorder, width: 2),
          ),
          child: checked
              ? const Icon(Icons.check, color: Colors.white, size: 26)
              : null,
        ),
      ),
    );
  }
}

/// "এই সপ্তাহ": 7 circles (Saturday first) with prayers read each day.
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.repo, required this.today});

  final PrayerRepository repo;
  final DateTime today;

  static const _short = ['শনি', 'রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র'];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Saturday of this week: weekday 6 → offset 0.
    final start = today.subtract(Duration(days: (today.weekday + 1) % 7));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('এই সপ্তাহ'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                _day(context, start.add(Duration(days: i)), _short[i]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime day, String label) {
    final p = context.palette;
    final future = day.isAfter(today);
    final count = repo.countOn(day);
    final isToday = day == today;
    final (Color bg, Color fg) = future
        ? (p.bg, p.textMuted)
        : count == 5
        ? (p.green700, Colors.white)
        : (p.gold200, p.goldText);
    return Column(
      children: [
        Container(
          key: Key('week-${dateKey(day)}'),
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: isToday ? Border.all(color: p.heading, width: 2) : null,
          ),
          child: Text(
            future ? '' : bn(count),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: p.textMuted)),
      ],
    );
  }
}

/// Card in "অন্যান্য নামাজ".
class _OtherPrayerCard extends StatelessWidget {
  const _OtherPrayerCard({required this.info});

  final OtherPrayerInfo info;

  static const _icons = {
    OtherPrayer.tahajjud: Icons.nightlight_round,
    OtherPrayer.istikhara: Icons.alt_route,
    OtherPrayer.hajat: Icons.volunteer_activism,
    OtherPrayer.tasbih: Icons.radio_button_checked,
    OtherPrayer.qaza: Icons.history,
  };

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
        key: Key('other-${info.prayer.name}'),
        minTileHeight: 60,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: p.gold100, shape: BoxShape.circle),
          child: Icon(_icons[info.prayer], color: p.gold700, size: 22),
        ),
        title: Text(
          info.name,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: p.heading,
          ),
        ),
        subtitle: Text(
          info.summary,
          style: TextStyle(fontSize: 13, color: p.textMuted),
        ),
        trailing: Icon(Icons.chevron_right, color: p.textMuted),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OtherPrayerScreen(prayer: info.prayer),
          ),
        ),
      ),
    );
  }
}

/// After Fajr: yesterday's Isha was not ticked (its waqt ended at today's
/// Fajr), so offer to add it to the qaza list.
class _MissedIshaBanner extends StatelessWidget {
  const _MissedIshaBanner({required this.onRead, required this.onAdd});

  final VoidCallback onRead;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      key: const Key('missed-isha-banner'),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 6),
      decoration: BoxDecoration(
        color: p.gold100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.gold200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.nightlight_round, color: p.gold700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'গতকালের এশা পড়া হয়নি',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.goldText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'গতকাল এশায় টিক দেওয়া হয়নি, আর ফজরের সময় হয়ে গেছে।',
            style: TextStyle(fontSize: 13, color: p.textPrimary),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: [
              TextButton(
                key: const Key('isha-was-read'),
                onPressed: onRead,
                child: const Text('পড়েছিলাম'),
              ),
              TextButton(
                key: const Key('add-qaza-isha-yesterday'),
                onPressed: onAdd,
                style: TextButton.styleFrom(foregroundColor: p.gold700),
                child: const Text('কাযা তালিকায় যোগ করুন'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
