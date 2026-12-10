import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';

/// Full-screen tasbih counter (design 02). Tap the circle to count.
class TasbihCounterScreen extends StatelessWidget {
  const TasbihCounterScreen({super.key, required this.wazifaId});

  final String wazifaId;

  WazifaRepository get _repo => WazifaRepository.instance;

  void _increment(Wazifa w) {
    final now = today();
    final goal = w.dailyGoal(now);
    final before = w.countOn(now);
    _repo.addCount(w.id, 1);
    final reachedGoal = goal > 0 && before < goal && before + 1 >= goal;
    reachedGoal ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
  }

  void _undo(Wazifa w) {
    if (w.countOn(today()) == 0) return;
    HapticFeedback.selectionClick();
    _repo.addCount(w.id, -1);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.green900,
        body: ValueListenableBuilder<Box<Map>>(
          valueListenable: _repo.listenable(),
          builder: (context, _, _) {
            final w = _repo.getById(wazifaId);
            if (w == null) {
              return const SafeArea(
                child: Center(
                  child: Text(
                    'ওজিফাটি পাওয়া যায়নি',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }
            return _CounterView(
              wazifa: w,
              onTap: () => _increment(w),
              onUndo: () => _undo(w),
            );
          },
        ),
      ),
    );
  }
}

class _CounterView extends StatelessWidget {
  const _CounterView({
    required this.wazifa,
    required this.onTap,
    required this.onUndo,
  });

  final Wazifa wazifa;
  final VoidCallback onTap;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final w = wazifa;
    final now = today();
    final todayCount = w.countOn(now);
    final goal = w.dailyGoal(now);
    final goalMet = goal > 0 && todayCount >= goal;
    final leftToday = math.max(0, goal - todayCount);
    final arabic = w.arabicText;

    final String periodValue;
    if (w.isCompleted) {
      periodValue = 'সম্পন্ন';
    } else if (!w.hasStarted(now)) {
      periodValue = 'শুরু হয়নি';
    } else if (w.isOver(now)) {
      periodValue = 'শেষ';
    } else {
      periodValue = '${bn(w.daysLeft(now))} দিন বাকি';
    }

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
            AppTheme.screenPadH,
            24,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - 52),
            ),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TopBar(
                    title: w.name,
                    canUndo: todayCount > 0,
                    onUndo: onUndo,
                  ),
                  if (arabic != null || w.meaning != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          if (arabic != null)
                            Text(
                              arabic,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTheme.arabic.copyWith(
                                fontSize: arabic.length > 40 ? 28 : 40,
                                height: 1.6,
                                color: p.goldLight,
                              ),
                            ),
                          if (w.meaning != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'অর্থ: ${w.meaning}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: p.textOnDarkMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _TapCircle(
                      count: todayCount,
                      goal: goal,
                      goalMet: goalMet,
                      onTap: onTap,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: goalMet
                        ? Container(
                            key: const ValueKey('banner'),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: p.gold500,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              w.isCompleted
                                  ? 'আলহামদুলিল্লাহ! পুরো ওজিফা সম্পন্ন হয়েছে'
                                  : 'মাশাআল্লাহ! আজকের লক্ষ্য পূরণ হয়েছে',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: p.green900,
                              ),
                            ),
                          )
                        : Text(
                            key: const ValueKey('hint'),
                            'বৃত্তে ট্যাপ করুন · আজ আরও ${bnNum(leftToday)} বার',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: p.textOnDarkMuted,
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          label: 'মোট পড়া',
                          value:
                              '${bnNum(w.totalDone)} / ${bnNum(w.targetCount)}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox(label: 'মেয়াদ', value: periodValue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.canUndo,
    required this.onUndo,
  });

  final String title;
  final bool canUndo;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundButton(
          icon: Icons.arrow_back,
          tooltip: 'ফিরে যান',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        _RoundButton(
          key: const Key('undo'),
          icon: Icons.undo,
          tooltip: 'পূর্বাবস্থা',
          onPressed: canUndo ? onUndo : null,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.green600,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppTheme.touchTarget,
            child: Icon(
              icon,
              color: onPressed == null
                  ? Colors.white.withValues(alpha: 0.35)
                  : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _TapCircle extends StatelessWidget {
  const _TapCircle({
    required this.count,
    required this.goal,
    required this.goalMet,
    required this.onTap,
  });

  final int count;
  final int goal;
  final bool goalMet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = goal == 0 ? 1.0 : (count / goal).clamp(0.0, 1.0);
    final size = math.min(280.0, MediaQuery.sizeOf(context).width - 36);

    return Semantics(
      button: true,
      label: 'গণনা করতে ট্যাপ করুন',
      child: SizedBox.square(
        dimension: size,
        child: Material(
          key: const Key('tasbih-circle'),
          color: p.green800,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: p.gold500.withValues(alpha: 0.25),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    color: p.gold500,
                    backgroundColor: p.greenTrack,
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              bnNum(count),
                              style: const TextStyle(
                                fontSize: 72,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                          Text(
                            'আজকের লক্ষ্য ${bnNum(goal)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: p.textOnDarkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: p.green800,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: p.textOnDarkMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
