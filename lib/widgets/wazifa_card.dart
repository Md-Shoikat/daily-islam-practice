import 'package:material_ui/material_ui.dart';

import '../models/wazifa.dart';
import '../theme/app_theme.dart';
import '../utils/bangla.dart';
import '../utils/dates.dart';

enum _CardAction { edit, delete }

/// Summary card for one wazifa on the list screen.
class WazifaCard extends StatelessWidget {
  const WazifaCard({
    super.key,
    required this.wazifa,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Wazifa wazifa;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = today();
    final w = wazifa;
    final todayCount = w.countOn(now);
    final goal = w.dailyGoal(now);
    final daysLeft = w.daysLeft(now);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      w.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  PopupMenuButton<_CardAction>(
                    tooltip: 'আরও',
                    onSelected: (a) =>
                        a == _CardAction.edit ? onEdit() : onDelete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _CardAction.edit,
                        child: ListTile(
                          leading: Icon(Icons.edit),
                          title: Text('সম্পাদনা'),
                        ),
                      ),
                      PopupMenuItem(
                        value: _CardAction.delete,
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('মুছে ফেলুন'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (w.arabicText != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      w.arabicText!,
                      textDirection: TextDirection.rtl,
                      style: AppTheme.arabic.copyWith(
                        fontSize: 20,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${bnNum(w.totalDone)} / ${bnNum(w.targetCount)}',
                          style: theme.textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          '${bn((w.progress * 100).floor())}%',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: scheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: w.progress,
                        minHeight: 10,
                        color: scheme.primary,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _StatusLine(
                      wazifa: w,
                      todayCount: todayCount,
                      goal: goal,
                      daysLeft: daysLeft,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.wazifa,
    required this.todayCount,
    required this.goal,
    required this.daysLeft,
  });

  final Wazifa wazifa;
  final int todayCount;
  final int goal;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = today();

    if (wazifa.isCompleted) {
      return _chip(context, Icons.verified, 'আলহামদুলিল্লাহ! সম্পন্ন হয়েছে',
          AppTheme.gold);
    }

    final goalMet = goal > 0 && todayCount >= goal;
    final String daysText;
    if (!wazifa.hasStarted(now)) {
      daysText = 'শুরু হবে ${bnDate(wazifa.startDate)}';
    } else if (wazifa.isOver(now)) {
      daysText = 'সময় শেষ · বাকি ${bnNum(wazifa.remaining)} বার';
    } else {
      daysText = 'বাকি ${bn(daysLeft)} দিন';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.schedule, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(daysText, style: theme.textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: goalMet
                ? AppTheme.gold.withValues(alpha: 0.18)
                : scheme.primaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'আজ পড়তে হবে: ${bnNum(goal)} বার',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (goalMet)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(Icons.check_circle, size: 18, color: AppTheme.gold),
                ),
              Text(
                'আজ পড়েছেন: ${bnNum(todayCount)}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
