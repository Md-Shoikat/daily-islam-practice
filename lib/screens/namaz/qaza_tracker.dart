import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/namaz_content.dart';
import '../../services/qaza_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';
import 'namaz_steps_screen.dart';

/// Qaza tracker: total remaining + progress, daily goal, one card per
/// prayer with "+১ আদায় করলাম" (undo in the SnackBar), estimate helper and
/// history per day.
class QazaTracker extends StatelessWidget {
  const QazaTracker({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = QazaRepository.instance;
    return ValueListenableBuilder(
      valueListenable: repo.listenable(),
      builder: (context, _, _) {
        final day = today();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Summary(repo: repo, day: day),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('qaza-estimate'),
                    onPressed: () => _estimate(context),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('হিসাব করুন'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('qaza-goal'),
                    onPressed: () => _editGoal(context),
                    icon: const Icon(Icons.flag_outlined),
                    label: const Text('দৈনিক লক্ষ্য'),
                  ),
                ),
              ],
            ),
            for (final q in qazaPrayers) ...[
              const SizedBox(height: 10),
              _PrayerCard(info: q, repo: repo, day: day),
            ],
            const SizedBox(height: AppTheme.sectionGap),
            _History(repo: repo),
          ],
        );
      },
    );
  }

  Future<void> _estimate(BuildContext context) async {
    final years = TextEditingController();
    final months = TextEditingController();
    final days = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final y = parseBnInt(years.text) ?? 0;
          final m = parseBnInt(months.text) ?? 0;
          final d = estimateMissedDays(years: y, months: m);
          return AlertDialog(
            title: const Text('কত বছর / মাস নামাজ পড়া হয়নি?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('qaza-years'),
                  controller: years,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'বছর'),
                  onChanged: (_) => setState(() {}),
                ),
                TextField(
                  key: const Key('qaza-months'),
                  controller: months,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'মাস'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Text(
                  'প্রায় ${bnNum(d)} দিন (বছর = ৩৬৫ দিন, মাস = ৩০ দিন)। '
                  'প্রতিটি নামাজে ${bnNum(d)}টি যোগ হবে।',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('বাতিল'),
              ),
              FilledButton(
                key: const Key('qaza-estimate-add'),
                onPressed: d > 0 ? () => Navigator.of(context).pop(d) : null,
                child: const Text('যোগ করুন'),
              ),
            ],
          );
        },
      ),
    );
    if (days == null) return;
    await QazaRepository.instance.addOwedToAll(days);
  }

  Future<void> _editGoal(BuildContext context) async {
    final repo = QazaRepository.instance;
    final goal = await _askNumber(
      context,
      title: 'দিনে কত ওয়াক্ত কাযা পড়বেন?',
      hint: '০ দিলে লক্ষ্য বন্ধ থাকবে',
      initial: repo.dailyGoal,
      fieldKey: const Key('qaza-goal-field'),
    );
    if (goal != null) await repo.setDailyGoal(goal);
  }
}

/// Number dialog (Bangla or ASCII digits). Null when cancelled.
Future<int?> _askNumber(
  BuildContext context, {
  required String title,
  required int initial,
  required Key fieldKey,
  String? hint,
}) {
  final c = TextEditingController(text: initial == 0 ? '' : bn(initial));
  String? error;
  return showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        void save() {
          final text = c.text.trim();
          final n = text.isEmpty ? 0 : parseBnInt(text);
          if (n == null || n < 0 || n > 1000000) {
            setState(() => error = '০ থেকে ১০,০০,০০০ এর মধ্যে সংখ্যা লিখুন');
            return;
          }
          Navigator.of(context).pop(n);
        }

        return AlertDialog(
          title: Text(title),
          content: TextField(
            key: fieldKey,
            controller: c,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(helperText: hint, errorText: error),
            onSubmitted: (_) => save(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('বাতিল'),
            ),
            FilledButton(
              key: const Key('number-save'),
              onPressed: save,
              child: const Text('সংরক্ষণ'),
            ),
          ],
        );
      },
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.repo, required this.day});

  final QazaRepository repo;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final goal = repo.dailyGoal;
    final todayCount = repo.prayedCountOn(day);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.green900,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'মোট বাকি',
            style: TextStyle(fontSize: 13, color: p.textOnDarkMuted),
          ),
          Text(
            '${bnNum(repo.totalOwed)} ওয়াক্ত',
            key: const Key('qaza-total'),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              key: const Key('qaza-progress'),
              value: repo.progress,
              minHeight: 8,
              color: p.gold500,
              backgroundColor: p.greenTrack,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'আদায় হয়েছে ${bnNum(repo.totalDone)} · '
            '${bn((repo.progress * 100).round())}%',
            style: TextStyle(fontSize: 13, color: p.textOnDarkMuted),
          ),
          if (goal > 0) ...[
            const SizedBox(height: 4),
            Text(
              todayCount >= goal
                  ? 'আজকের লক্ষ্য পূর্ণ: ${bn(todayCount)} / ${bn(goal)} ✓'
                  : 'আজ: ${bn(todayCount)} / ${bn(goal)} ওয়াক্ত',
              key: const Key('qaza-today-goal'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: p.goldLight,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.info,
    required this.repo,
    required this.day,
  });

  final QazaInfo info;
  final QazaRepository repo;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final owed = repo.owed(info.prayer);
    final name = info.prayer.name;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: p.heading,
                  ),
                ),
                InkWell(
                  key: Key('qaza-edit-$name'),
                  onTap: () => _edit(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'বাকি ${bnNum(owed)}',
                            key: Key('qaza-owed-$name'),
                            style: TextStyle(fontSize: 14, color: p.textMuted),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit, size: 14, color: p.textMuted),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  key: Key('qaza-guide-$name'),
                  onTap: () => openQazaGuide(context, info.prayer),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      'নিয়ম দেখুন ›',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.gold700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            key: Key('qaza-done-$name'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppTheme.touchTarget + 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: owed == 0 ? null : () => _prayed(context),
            child: const Text('+১ আদায় করলাম'),
          ),
        ],
      ),
    );
  }

  Future<void> _prayed(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.lightImpact();
    if (!await repo.recordPrayed(info.prayer, day)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${info.possessive} কাযা ১টি আদায় হলো'),
          action: SnackBarAction(
            label: 'ফিরিয়ে নিন',
            onPressed: () => repo.undoPrayed(info.prayer, day),
          ),
        ),
      );
  }

  Future<void> _edit(BuildContext context) async {
    final n = await _askNumber(
      context,
      title: '${info.possessive} কাযা কত ওয়াক্ত বাকি?',
      initial: repo.owed(info.prayer),
      fieldKey: const Key('qaza-owed-field'),
    );
    if (n != null) await repo.setOwed(info.prayer, n);
  }
}

class _History extends StatelessWidget {
  const _History({required this.repo});

  final QazaRepository repo;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final days = repo.historyDays().take(30).toList();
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
          const SectionTitle('ইতিহাস'),
          const SizedBox(height: 6),
          if (days.isEmpty)
            Text(
              'এখনো কোনো কাযা আদায়ের হিসাব নেই।',
              style: TextStyle(fontSize: 14, color: p.textMuted),
            ),
          for (final d in days)
            Padding(
              key: Key('qaza-history-${dateKey(d)}'),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      bnDate(d),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: p.heading,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      [
                        for (final e in repo.prayedOn(d).entries)
                          if (e.value > 0)
                            '${qazaInfo(e.key).name} ${bn(e.value)}',
                      ].join(' · '),
                      style: TextStyle(fontSize: 14, color: p.textPrimary),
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
