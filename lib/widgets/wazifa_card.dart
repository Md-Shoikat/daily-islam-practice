import 'package:material_ui/material_ui.dart';

import '../models/wazifa.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../utils/bangla.dart';
import '../utils/dates.dart';

enum _CardAction { edit, delete }

/// Wazifa card on the home screen (design 01).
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
    final p = context.palette;
    final w = wazifa;
    final muted = TextStyle(fontSize: 13, color: p.textMuted);

    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      w.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: p.heading,
                      ),
                    ),
                  ),
                  if (w.arabicText != null)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          w.arabicText!,
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.arabic.copyWith(
                            fontSize: 20,
                            color: p.gold700,
                          ),
                        ),
                      ),
                    ),
                  _menu(p),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: w.progress,
                        minHeight: 8,
                        color: p.green700,
                        backgroundColor: p.trackLight,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Text(
                          '${bnNum(w.totalDone)} / ${bnNum(w.targetCount)}',
                          style: muted,
                        ),
                        const Spacer(),
                        Text(_periodText(w), style: muted),
                      ],
                    ),
                    const SizedBox(height: 9),
                    _TodayChip(wazifa: w),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(AppPalette p) {
    return PopupMenuButton<_CardAction>(
      tooltip: 'আরও',
      icon: Icon(Icons.more_vert, color: p.textMuted),
      onSelected: (a) => a == _CardAction.edit ? onEdit() : onDelete(),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _CardAction.edit,
          child: ListTile(leading: Icon(Icons.edit), title: Text('সম্পাদনা')),
        ),
        PopupMenuItem(
          value: _CardAction.delete,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('মুছে ফেলুন'),
          ),
        ),
      ],
    );
  }

  static String _periodText(Wazifa w) {
    final now = today();
    if (w.isCompleted) return 'সম্পন্ন';
    if (!w.hasStarted(now)) return 'শুরু ${bnDate(w.startDate)}';
    if (w.isOver(now)) return 'সময় শেষ';
    return '${bn(w.daysLeft(now))} দিন বাকি';
  }
}

class _TodayChip extends StatelessWidget {
  const _TodayChip({required this.wazifa});

  final Wazifa wazifa;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final w = wazifa;
    final now = today();
    final todayCount = w.countOn(now);
    final goal = w.dailyGoal(now);
    final complete = w.isCompleted || (w.isActiveOn(now) && todayCount >= goal);

    final String left;
    if (w.isCompleted) {
      left = 'আলহামদুলিল্লাহ! পুরো ওজিফা সম্পন্ন';
    } else if (!w.hasStarted(now)) {
      left = 'প্রতিদিন পড়তে হবে ${bnNum(goal)} বার';
    } else if (w.isOver(now)) {
      left = 'বাকি ছিল ${bnNum(w.remaining)} বার';
    } else {
      left = 'আজ পড়তে হবে ${bnNum(goal)} বার';
    }

    final strong = const TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: complete ? p.mint100 : p.gold100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(left, style: strong.copyWith(color: p.textPrimary)),
          ),
          Text(
            complete ? 'সম্পূর্ণ ✓' : 'পড়েছেন ${bnNum(todayCount)}',
            style: strong.copyWith(color: complete ? p.onMint : p.gold700),
          ),
        ],
      ),
    );
  }
}
