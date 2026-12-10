import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/calendar_stats.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';

/// ক্যালেন্ডার tab (design 03): month grid of daily wazifa completion.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  /// Selected wazifa id, or null for "সব ওজিফা".
  String? _filterId;
  late DateTime _month = _firstOfMonth(today());

  static DateTime _firstOfMonth(DateTime d) => DateTime.utc(d.year, d.month);

  void _shiftMonth(int delta) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + delta);
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final repo = WazifaRepository.instance;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<Box<Map>>(
          valueListenable: repo.listenable(),
          builder: (context, _, _) {
            final all = repo.getAll();
            // Drop a filter whose wazifa was deleted.
            if (_filterId != null && all.every((w) => w.id != _filterId)) {
              _filterId = null;
            }
            final filtered = _filterId == null
                ? all
                : all.where((w) => w.id == _filterId).toList();
            final stats = CalendarStats(filtered);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
                AppTheme.screenPadH,
                AppTheme.screenPadTop,
              ),
              children: [
                Text(
                  'ক্যালেন্ডার',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: p.heading,
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _FilterChips(
                  wazifas: all,
                  selectedId: _filterId,
                  onSelected: (id) => setState(() => _filterId = id),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _MonthCard(
                  month: _month,
                  stats: stats,
                  onPrev: () => _shiftMonth(-1),
                  onNext: () => _shiftMonth(1),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                Row(
                  children: [
                    Expanded(
                      child: _StatBox(
                        dark: true,
                        label: 'এই মাসে সম্পূর্ণ',
                        value:
                            '${bn(stats.completeDaysThisMonth())} / ${bn(stats.daysSoFarThisMonth)} দিন',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatBox(
                        dark: false,
                        label: 'টানা পড়ছেন',
                        value: '${bn(stats.currentStreak())} দিন',
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.wazifas,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Wazifa> wazifas;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip(context, 'সব ওজিফা', null),
        for (final w in wazifas) _chip(context, w.name, w.id),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, String? id) {
    final p = context.palette;
    final selected = id == selectedId;
    return Material(
      color: selected ? p.green900 : p.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? p.green900 : p.borderStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onSelected(id),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.month,
    required this.stats,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final CalendarStats stats;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  static const _weekdays = [
    'শনি',
    'রবি',
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহঃ',
    'শুক্র',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final daysInMonth = DateTime.utc(month.year, month.month + 1, 0).day;
    final offset = saturdayFirstColumn(month);
    final cells = offset + daysInMonth;
    final rows = (cells / 7).ceil();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _NavButton(
                icon: Icons.chevron_left,
                tooltip: 'আগের মাস',
                onTap: onPrev,
              ),
              Expanded(
                child: Text(
                  '${bnMonths[month.month - 1]} ${bn(month.year)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: p.heading,
                  ),
                ),
              ),
              _NavButton(
                icon: Icons.chevron_right,
                tooltip: 'পরের মাস',
                onTap: onNext,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in _weekdays)
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _cell(
                          context,
                          r * 7 + c - offset + 1,
                          daysInMonth,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          const _Legend(),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, int day, int daysInMonth) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 40);
    final p = context.palette;
    final date = DateTime.utc(month.year, month.month, day);
    final status = stats.statusOf(date);
    final isToday = date == stats.today;

    final (Color? bg, Color fg, Color? border) = switch (status) {
      DayStatus.complete => (p.green700, Colors.white, null),
      DayStatus.partial => (p.gold200, p.goldText, null),
      DayStatus.notRead => (p.surface, p.textPrimary, p.border),
      DayStatus.none || DayStatus.future => (null, p.textMuted, null),
    };

    return Semantics(
      label: '${bnDate(date)}, ${_statusLabel(status)}',
      child: Container(
        key: Key('day-${dateKey(date)}'),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: isToday
              ? Border.all(color: p.heading, width: 2)
              : (border == null ? null : Border.all(color: border)),
        ),
        child: Text(
          bn(day),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: fg,
          ),
        ),
      ),
    );
  }

  static String _statusLabel(DayStatus s) => switch (s) {
    DayStatus.complete => 'সম্পূর্ণ',
    DayStatus.partial => 'আংশিক',
    DayStatus.notRead => 'পড়া হয়নি',
    DayStatus.none => 'কোনো লক্ষ্য ছিল না',
    DayStatus.future => 'সামনের দিন',
  };
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.bg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppTheme.touchTarget,
            child: Icon(icon, color: p.heading),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget item(String label, Color color, {Color? border}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: border == null ? null : Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, color: p.textMuted)),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 6,
      children: [
        item('সম্পূর্ণ', p.green700),
        item('আংশিক', p.gold200),
        item('পড়া হয়নি', p.surface, border: p.borderStrong),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.dark,
    required this.label,
    required this.value,
  });

  final bool dark;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: dark ? p.green900 : p.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: dark ? null : Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: dark ? p.textOnDarkMuted : p.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: dark ? Colors.white : p.heading,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
