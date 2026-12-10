import 'package:material_ui/material_ui.dart';

import '../../data/namaz_content.dart';
import '../../models/alarm_settings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../services/prayer_times_service.dart';
import '../../services/settings_repository.dart';
import '../../utils/bangla.dart';
import '../../widgets/alarm_controls.dart';
import '../../widgets/audio_play_button.dart';
import '../../widgets/common.dart';
import '../../widgets/recitation_view.dart';
import 'namaz_steps_screen.dart';

/// Detail of one prayer from "অন্যান্য নামাজ": time, rakat, rules, makruh
/// warning, dua, and the way into its step guide.
class OtherPrayerScreen extends StatelessWidget {
  const OtherPrayerScreen({super.key, required this.prayer});

  final OtherPrayer prayer;

  @override
  Widget build(BuildContext context) {
    final info = otherPrayerInfo(prayer);
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
          ),
          children: [
            BackHeader(title: info.name),
            const SizedBox(height: 10),
            const Align(alignment: Alignment.centerLeft, child: DraftNotice()),
            if (info.badge != null) ...[
              const SizedBox(height: 8),
              AlimBadge(text: info.badge!, key: const Key('prayer-badge')),
            ],
            const SizedBox(height: AppTheme.sectionGap),
            if (prayer == OtherPrayer.qaza)
              const _QazaGuides()
            else if (prayer == OtherPrayer.tahajjud)
              const _TahajjudCard()
            else
              _StartGuide(prayer: prayer),
            const SizedBox(height: AppTheme.sectionGap),
            InfoCard(
              icon: Icons.schedule,
              title: prayer == OtherPrayer.tahajjud ? 'সময়' : 'কখন',
              child: _body(context, info.time),
            ),
            const SizedBox(height: 10),
            InfoCard(
              icon: Icons.format_list_numbered,
              title: 'রাকাত',
              child: _body(context, info.rakatText),
            ),
            const SizedBox(height: 10),
            InfoCard(
              icon: Icons.menu_book_outlined,
              title: 'নিয়ম',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in info.rules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•  ', style: TextStyle(color: p.gold700)),
                          Expanded(child: _body(context, r)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            MakruhWarning(text: info.warning),
            if (info.dua != null) ...[
              const SizedBox(height: AppTheme.sectionGap),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionTitle(info.duaTitle ?? 'দোয়া'),
                              if (info.duaSource != null)
                                Text(
                                  info.duaSource!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        AudioPlayButton(id: info.duaId!),
                      ],
                    ),
                    if (info.duaBadge != null) ...[
                      const SizedBox(height: 8),
                      AlimBadge(
                        text: info.duaBadge!,
                        key: const Key('dua-badge'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    RecitationView(recitation: info.dua!),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, String text) => Text(
    text,
    style: TextStyle(
      fontSize: 15,
      height: 1.5,
      color: context.palette.textPrimary,
    ),
  );
}

/// Gold "আলেমের মত নিন" note.
class AlimBadge extends StatelessWidget {
  const AlimBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
        decoration: BoxDecoration(
          color: p.gold200,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: p.goldText,
          ),
        ),
      ),
    );
  }
}

/// Card with an icon + title row and a body.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: p.gold700),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: p.heading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Makruh / forbidden time warning.
class MakruhWarning extends StatelessWidget {
  const MakruhWarning({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      key: const Key('makruh-warning'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.gold100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.gold200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: p.gold700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'মাকরূহ ও নিষিদ্ধ সময়',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: p.goldText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: p.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold "ধাপে ধাপে পড়ুন" button.
class GuideButton extends StatelessWidget {
  const GuideButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 54,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.gold500,
          foregroundColor: p.green900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: AppTheme.banglaFont,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _StartGuide extends StatelessWidget {
  const _StartGuide({required this.prayer});

  final OtherPrayer prayer;

  @override
  Widget build(BuildContext context) {
    final info = otherPrayerInfo(prayer);
    final steps = otherPrayerSteps(prayer);
    final rakats = steps.last.rakat;
    return GuideButton(
      key: const Key('start-guide'),
      label: 'ধাপে ধাপে পড়ুন →',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => NamazStepsScreen(
            title: '${info.name} · ${bn(rakats)} রাকাত',
            steps: steps,
          ),
        ),
      ),
    );
  }
}

/// Qaza: one guide per fard prayer and the witr.
class _QazaGuides extends StatelessWidget {
  const _QazaGuides();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InfoCard(
      icon: Icons.directions_walk,
      title: 'ধাপে ধাপে কাযা নামাজ',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final q in qazaPrayers)
            ActionChip(
              key: Key('qaza-guide-${q.prayer.name}'),
              label: Text('${q.name} · ${bn(q.part.count)} রাকাত'),
              labelStyle: TextStyle(color: p.heading),
              onPressed: () => openQazaGuide(context, q.prayer),
            ),
        ],
      ),
    );
  }
}

void openQazaGuide(BuildContext context, QazaPrayer prayer) {
  final q = qazaInfo(prayer);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NamazStepsScreen(
        title: '${q.possessive} কাযা · ${bn(q.part.count)} রাকাত',
        steps: qazaSteps(prayer),
      ),
    ),
  );
}

/// Tahajjud: pick the rakats, start the guide, optional alarm before Fajr.
class _TahajjudCard extends StatelessWidget {
  const _TahajjudCard();

  @override
  Widget build(BuildContext context) {
    final settings = SettingsRepository.instance;
    return ListenableBuilder(
      listenable: settings.listenable(),
      builder: (context, _) {
        final p = context.palette;
        final t = settings.tahajjud;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoCard(
              icon: Icons.format_list_numbered,
              title: 'কত রাকাত পড়বেন?',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in tahajjudRakatChoices)
                    ChoiceChip(
                      key: Key('tahajjud-rakat-$n'),
                      label: Text('${bn(n)} রাকাত'),
                      selected: t.rakats == n,
                      onSelected: (_) =>
                          settings.setTahajjud(t.copyWith(rakats: n)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GuideButton(
              key: const Key('start-guide'),
              label: 'ধাপে ধাপে পড়ুন →',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NamazStepsScreen(
                    title: 'তাহাজ্জুদ · ${bn(t.rakats)} রাকাত',
                    subtitle: 'দুই দুই রাকাত করে',
                    steps: otherPrayerSteps(OtherPrayer.tahajjud),
                    sets: t.rakats ~/ 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: p.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                side: BorderSide(color: p.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          t.alarmEnabled
                              ? Icons.notifications_active
                              : Icons.notifications_off_outlined,
                          color: p.gold700,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'তাহাজ্জুদের অ্যালার্ম',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.heading,
                            ),
                          ),
                        ),
                        Switch(
                          key: const Key('tahajjud-alarm-switch'),
                          value: t.alarmEnabled,
                          onChanged: (on) => updateTahajjud(
                            context,
                            t.copyWith(alarmEnabled: on),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'ফজরের কতক্ষণ আগে বাজবে',
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: t.alarmEnabled ? 1 : 0.5,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in tahajjudAlarmOffsets)
                            ChoiceChip(
                              key: Key('tahajjud-offset-$m'),
                              label: Text(
                                '${bnMinutes(m)} আগে · '
                                '${bnTime(nextTahajjudTime(now: DateTime.now(), city: settings.city, minutesBeforeFajr: m))}',
                              ),
                              selected: t.minutesBeforeFajr == m,
                              onSelected: t.alarmEnabled
                                  ? (_) => updateTahajjud(
                                      context,
                                      t.copyWith(minutesBeforeFajr: m),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
