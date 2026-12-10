import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';

/// Full-screen tasbih counter: tap anywhere in the big area to count.
class TasbihCounterScreen extends StatelessWidget {
  const TasbihCounterScreen({super.key, required this.wazifaId});

  final String wazifaId;

  WazifaRepository get _repo => WazifaRepository.instance;

  void _increment(BuildContext context, Wazifa w) {
    final now = today();
    final goal = w.dailyGoal(now);
    final before = w.countOn(now);
    _repo.addCount(w.id, 1);

    final reachedGoal = goal > 0 && before < goal && before + 1 >= goal;
    if (reachedGoal) {
      HapticFeedback.heavyImpact();
      _celebrate(context);
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _undo(Wazifa w) {
    if (w.countOn(today()) == 0) return;
    HapticFeedback.selectionClick();
    _repo.addCount(w.id, -1);
  }

  void _celebrate(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.gold,
          duration: Duration(seconds: 4),
          content: Row(
            children: [
              Icon(Icons.celebration, color: Colors.black),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'মাশাআল্লাহ! আজকের লক্ষ্য পূরণ হয়েছে 🎉',
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Map>>(
      valueListenable: _repo.listenable(),
      builder: (context, _, _) {
        final w = _repo.getById(wazifaId);
        if (w == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('ওজিফাটি পাওয়া যায়নি')),
          );
        }
        return _CounterView(
          wazifa: w,
          onTap: () => _increment(context, w),
          onUndo: () => _undo(w),
        );
      },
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = today();
    final w = wazifa;
    final todayCount = w.countOn(now);
    final goal = w.dailyGoal(now);
    final goalMet = goal > 0 && todayCount >= goal;
    final todayProgress =
        goal == 0 ? 1.0 : (todayCount / goal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: Text(w.name)),
      body: SafeArea(
        child: Column(
          children: [
            if (w.arabicText != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  w.arabicText!,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTheme.arabic.copyWith(
                    fontSize: 28,
                    color: scheme.primary,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'আজকের লক্ষ্য',
                      value: bnNum(goal),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'আজ বাকি',
                      value: bnNum((goal - todayCount).clamp(0, goal)),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'মোট',
                      value:
                          '${bnNum(w.totalDone)}/${bnNum(w.targetCount)}',
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: goalMet
                  ? Container(
                      key: const ValueKey('done'),
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.gold),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.celebration, color: AppTheme.gold),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              w.isCompleted
                                  ? 'আলহামদুলিল্লাহ! পুরো ওজিফা সম্পন্ন হয়েছে'
                                  : 'মাশাআল্লাহ! আজকের লক্ষ্য পূরণ হয়েছে',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(key: ValueKey('pending'), height: 0),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Material(
                  color: scheme.primaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(32),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    splashColor: AppTheme.gold.withValues(alpha: 0.3),
                    child: Center(
                      child: _CountRing(
                        count: todayCount,
                        progress: todayProgress,
                        goalMet: goalMet,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: todayCount > 0 ? onUndo : null,
                    icon: const Icon(Icons.undo, size: 18),
                    label: const Text('পূর্বাবস্থা'),
                  ),
                  const Spacer(),
                  Text(
                    'যেকোনো জায়গায় চাপুন',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _CountRing extends StatelessWidget {
  const _CountRing({
    required this.count,
    required this.progress,
    required this.goalMet,
  });

  final int count;
  final double progress;
  final bool goalMet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.biggest.shortestSide * 0.8).clamp(120.0, 320.0);
        return SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                color: goalMet ? AppTheme.gold : scheme.primary,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          bnNum(count),
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      Text('আজ', style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
