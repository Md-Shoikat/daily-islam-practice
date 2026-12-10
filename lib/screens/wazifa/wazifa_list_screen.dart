import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/wazifa_card.dart';
import 'tasbih_counter_screen.dart';
import 'wazifa_form_screen.dart';

/// ওজিফা tab (design 01): greeting header, today's summary, wazifa cards.
class WazifaListScreen extends StatelessWidget {
  const WazifaListScreen({super.key});

  Future<bool?> _openForm(BuildContext context, [Wazifa? wazifa]) {
    return Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => WazifaFormScreen(existing: wazifa),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Wazifa wazifa) async {
    final ok = await confirmDeleteWazifa(context, wazifa.name);
    if (ok) await WazifaRepository.instance.delete(wazifa.id);
  }

  @override
  Widget build(BuildContext context) {
    final repo = WazifaRepository.instance;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<Box<Map>>(
          valueListenable: repo.listenable(),
          builder: (context, _, _) {
            final items = repo.getAll();
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
              ),
              children: [
                _Header(onAdd: () => _openForm(context)),
                const SizedBox(height: AppTheme.sectionGap),
                if (items.isEmpty)
                  const _EmptyState()
                else ...[
                  _SummaryCard(items: items),
                  for (final w in items) ...[
                    const SizedBox(height: AppTheme.sectionGap),
                    WazifaCard(
                      wazifa: w,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TasbihCounterScreen(wazifaId: w.id),
                        ),
                      ),
                      onEdit: () => _openForm(context, w),
                      onDelete: () => _delete(context, w),
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'আসসালামু আলাইকুম',
                style: TextStyle(fontSize: 13, color: p.textMuted),
              ),
              Text(
                'আজকের ওজিফা',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: p.heading,
                  height: 1.3,
                ),
              ),
              Text(
                bnDateWithWeekday(today()),
                style: TextStyle(fontSize: 13, color: p.textMuted),
              ),
            ],
          ),
        ),
        SizedBox(
          height: AppTheme.touchTarget,
          child: FilledButton(
            key: const Key('add-wazifa'),
            onPressed: onAdd,
            style: FilledButton.styleFrom(
              backgroundColor: p.green900,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              textStyle: const TextStyle(
                fontFamily: AppTheme.banglaFont,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('+ নতুন'),
          ),
        ),
      ],
    );
  }
}

/// Today's totals across all wazifas that have a goal today.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.items});

  final List<Wazifa> items;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final now = today();
    final active = items.where((w) => w.isActiveOn(now)).toList();
    final read = active.fold(0, (s, w) => s + w.countOn(now));
    final goal = active.fold(0, (s, w) => s + w.dailyGoal(now));
    final done = active.where((w) => w.metGoalOn(now)).length;
    final progress = goal == 0 ? 0.0 : (read / goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: p.green900,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 52,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              color: p.gold500,
              backgroundColor: p.greenTrack,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'আজকের মোট অগ্রগতি',
                  style: TextStyle(fontSize: 13, color: p.textOnDarkMuted),
                ),
                Text(
                  '${bnNum(read)} / ${bnNum(goal)} বার',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  active.isEmpty
                      ? 'আজ কোনো ওজিফার লক্ষ্য নেই'
                      : '${bn(active.length)}টির মধ্যে ${bn(done)}টি ওজিফা আজ সম্পূর্ণ',
                  style: TextStyle(fontSize: 13, color: p.goldLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome, size: 56, color: p.gold500),
          const SizedBox(height: 12),
          Text(
            'এখনও কোনো ওজিফা নেই',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: p.heading,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'উপরের "+ নতুন" বোতাম চেপে আপনার প্রথম ওজিফা যোগ করুন',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: p.textMuted),
          ),
        ],
      ),
    );
  }
}
