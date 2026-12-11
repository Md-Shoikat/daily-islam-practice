import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/namaz_content.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../services/audio_service.dart';
import '../../widgets/audio_play_button.dart';
import '../../widgets/common.dart';
import '../../widgets/recitation_view.dart';

/// ধাপে ধাপে নামাজ (design 06/07): one page per step, prev/next.
class NamazStepsScreen extends StatefulWidget {
  const NamazStepsScreen({
    super.key,
    required this.title,
    required this.steps,
    this.subtitle = 'ধাপে ধাপে নামাজ',
    this.sets = 1,
    this.initialStep = 0,
  });

  /// Guide for one rakat block of a daily waqt.
  factory NamazStepsScreen.forWaqt({
    Key? key,
    required Waqt waqt,
    required int partIndex,
    int initialStep = 0,
  }) {
    final info = waqtInfo(waqt);
    final part = info.parts[partIndex];
    return NamazStepsScreen(
      key: key,
      title: '${info.name} · ${part.title} ${bn(part.count)} রাকাত',
      steps: stepsFor(info, part),
      initialStep: initialStep,
    );
  }

  /// e.g. "এশা · সুন্নত ৪ রাকাত".
  final String title;
  final String subtitle;
  final List<NamazStep> steps;

  /// How many times the steps are repeated (Tahajjud: 2 rakats per set).
  final int sets;
  final int initialStep;

  @override
  State<NamazStepsScreen> createState() => _NamazStepsScreenState();
}

class _NamazStepsScreenState extends State<NamazStepsScreen> {
  late final PageController _pages = PageController(
    initialPage: widget.initialStep,
  );
  late int _index = widget.initialStep;
  int _set = 1;
  List<NamazStep> get _steps => widget.steps;
  late final _chipKeys = List.generate(_steps.length, (_) => GlobalKey());

  int get _total => _steps.length;

  @override
  void dispose() {
    AudioService.instance.stop();
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int i) {
    if (i < 0 || i >= _total) return;
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _onPageChanged(int i) {
    AudioService.instance.stop();
    setState(() => _index = i);
    final ctx = _chipKeys[i].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
      );
    }
  }

  /// Salatut Tasbih: count per position (step index). Each position has
  /// its own counter, so it starts again from 0 at the next position.
  final Map<int, int> _tasbih = {};

  void _countTasbih(int i) {
    final target = _steps[i].tasbihTarget!;
    final now = _tasbih[i] ?? 0;
    if (now >= target) return;
    setState(() => _tasbih[i] = now + 1);
    if (now + 1 == target) {
      HapticFeedback.vibrate();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  int _rakatTasbih(int rakat) {
    var sum = 0;
    for (var i = 0; i < _total; i++) {
      if (_steps[i].rakat == rakat) sum += _tasbih[i] ?? 0;
    }
    return sum;
  }

  int _rakatTasbihTarget(int rakat) => _steps
      .where((s) => s.rakat == rakat)
      .fold(0, (t, s) => t + (s.tasbihTarget ?? 0));

  void _nextSet() {
    setState(() {
      _set++;
      _tasbih.clear();
    });
    _pages.jumpToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final step = _steps[_index];
    final isLast = _index == _total - 1;
    final moreSets = _set < widget.sets;
    final rakatText = widget.sets > 1
        ? 'সেট ${bn(_set)} / ${bn(widget.sets)} · ${step.rakatLabel}'
        : step.rakatLabel;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BackHeader(title: widget.title, subtitle: widget.subtitle),
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: DraftNotice(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'ধাপ ${bn(_index + 1)} / ${bn(_total)}',
                        key: const Key('step-progress'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.heading,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rakatText,
                          key: const Key('step-rakat'),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.gold700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / _total,
                      minHeight: 6,
                      color: p.green700,
                      backgroundColor: p.trackLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.screenPadH,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _total; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      _StepChip(
                        key: _chipKeys[i],
                        step: _steps[i],
                        state: i < _index
                            ? _ChipState.done
                            : i == _index
                            ? _ChipState.current
                            : _ChipState.next,
                        onTap: () => _goTo(i),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _total,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, i) => ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.screenPadH,
                    vertical: 4,
                  ),
                  children: [
                    StepCard(
                      step: _steps[i],
                      counter: _steps[i].tasbihTarget == null
                          ? null
                          : TasbihStepCounter(
                              count: _tasbih[i] ?? 0,
                              target: _steps[i].tasbihTarget!,
                              rakatCount: _rakatTasbih(_steps[i].rakat),
                              rakatTarget: _rakatTasbihTarget(_steps[i].rakat),
                              onTap: () => _countTasbih(i),
                              onReset: () => setState(() => _tasbih[i] = 0),
                            ),
                    ),
                    if (i < _total - 1) ...[
                      const SizedBox(height: 10),
                      _NextPreview(
                        step: _steps[i + 1],
                        onTap: () => _goTo(i + 1),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                10,
                AppTheme.screenPadH,
                16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        key: const Key('prev-step'),
                        onPressed: _index == 0 ? null : () => _goTo(_index - 1),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'আগের ধাপ',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        key: const Key('next-step'),
                        onPressed: !isLast
                            ? () => _goTo(_index + 1)
                            : moreSets
                            ? _nextSet
                            : () => Navigator.of(context).maybePop(),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          !isLast
                              ? 'পরের ধাপ'
                              : moreSets
                              ? 'পরের ২ রাকাত'
                              : 'সম্পন্ন',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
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

enum _ChipState { done, current, next }

class _StepChip extends StatelessWidget {
  const _StepChip({
    super.key,
    required this.step,
    required this.state,
    required this.onTap,
  });

  final NamazStep step;
  final _ChipState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color bg, Color fg, Color? border) = switch (state) {
      _ChipState.done => (p.mint100, p.onMint, null),
      _ChipState.current => (p.green900, Colors.white, null),
      _ChipState.next => (p.surface, p.textPrimary, p.borderStrong),
    };
    return Material(
      color: bg,
      shape: StadiumBorder(
        side: border == null ? BorderSide.none : BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Text(
            state == _ChipState.done
                ? '✓ ${step.title}'
                : '${bn(step.number)}. ${step.title}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// Step card: posture chip, title, Arabic, pronunciation, meaning, note.
class StepCard extends StatelessWidget {
  const StepCard({super.key, required this.step, this.counter});

  final NamazStep step;

  /// Salatut Tasbih counter, shown right under the title.
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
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
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: p.mint100,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  step.posture,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.onMint,
                  ),
                ),
              ),
              const Spacer(),
              // Lines carry their own buttons; a step without lines (niyyat,
              // surah) keeps one here.
              if (step.recitations.isEmpty) AudioPlayButton(id: step.id),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            step.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: p.heading,
            ),
          ),
          if (step.badge != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 4,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: p.gold200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  step.badge!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.goldText,
                  ),
                ),
              ),
            ),
          ],
          if (counter != null) ...[const SizedBox(height: 14), counter!],
          for (final r in step.recitations) ...[
            const SizedBox(height: 14),
            RecitationView(recitation: r, audioId: r.audioId ?? step.id),
          ],
          if (step.note != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, size: 18, color: p.gold700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step.note!,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextPreview extends StatelessWidget {
  const _NextPreview({required this.step, required this.onTap});

  final NamazStep step;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTheme.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'পরের ধাপ: ${step.title}',
                style: TextStyle(fontSize: 14, color: p.textMuted),
              ),
            ),
            Icon(Icons.arrow_forward, size: 18, color: p.textMuted),
          ],
        ),
      ),
    );
  }
}

/// Small Salatut Tasbih counter for one position: tap to count up to
/// [target] (vibrates there), with the rakat's running total out of 75.
class TasbihStepCounter extends StatelessWidget {
  const TasbihStepCounter({
    super.key,
    required this.count,
    required this.target,
    required this.rakatCount,
    required this.rakatTarget,
    required this.onTap,
    required this.onReset,
  });

  final int count;
  final int target;
  final int rakatCount;
  final int rakatTarget;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = count >= target;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.mint100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            salatTasbihText.arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: AppTheme.arabic.copyWith(fontSize: 18, color: p.onMint),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Material(
                color: done ? p.green700 : p.green900,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('tasbih-step-counter'),
                  onTap: onTap,
                  child: SizedBox.square(
                    dimension: 76,
                    child: Center(
                      child: done
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 34,
                            )
                          : Text(
                              bn(count),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bn(count)} / ${bn(target)} বার',
                      key: const Key('tasbih-step-count'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: p.onMint,
                      ),
                    ),
                    Text(
                      done ? 'এই অবস্থানের তাসবীহ শেষ' : 'প্রতিবার পড়ে চাপুন',
                      style: TextStyle(fontSize: 13, color: p.onMint),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'এই রাকাতে মোট: ${bn(rakatCount)} / ${bn(rakatTarget)}',
                      key: const Key('tasbih-rakat-total'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.gold700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('tasbih-step-reset'),
                tooltip: 'আবার শুরু',
                onPressed: count == 0 ? null : onReset,
                icon: Icon(Icons.restart_alt, color: p.onMint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
