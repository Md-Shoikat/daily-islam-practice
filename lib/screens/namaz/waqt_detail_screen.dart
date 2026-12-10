import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/namaz_content.dart';
import '../../services/prayer_repository.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';
import 'namaz_steps_screen.dart';

/// ওয়াক্ত বিস্তারিত (design 05): rakat order for one waqt.
class WaqtDetailScreen extends StatelessWidget {
  const WaqtDetailScreen({super.key, required this.waqt});

  final Waqt waqt;

  @override
  Widget build(BuildContext context) {
    final info = waqtInfo(waqt);
    final repo = PrayerRepository.instance;
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<Box<List>>(
          valueListenable: repo.listenable(),
          builder: (context, _, _) {
            final now = today();
            final read = repo.isRead(now, waqt);
            return ListView(
              padding: const EdgeInsets.fromLTRB(AppTheme.screenPadH,
                  AppTheme.screenPadTop, AppTheme.screenPadH, AppTheme.screenPadTop),
              children: [
                BackHeader(title: info.prayerTitle),
                const SizedBox(height: 10),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: DraftNotice(),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _Hero(
                  info: info,
                  read: read,
                  onToggleRead: () => repo.toggle(now, waqt),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                SectionTitle(
                    'মোট ${bn(info.totalRakats)} রাকাত — এই ক্রমে পড়ুন'),
                const SizedBox(height: 10),
                _RakatGrid(parts: info.parts),
                const SizedBox(height: AppTheme.sectionGap),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    key: const Key('open-steps'),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.palette.gold500,
                      foregroundColor: context.palette.green900,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: AppTheme.banglaFont,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NamazStepsScreen(waqt: waqt),
                      ),
                    ),
                    child: const Text('ধাপে ধাপে নামাজ পড়ুন →'),
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                _RowCard(
                  icon: Icons.auto_awesome,
                  title: 'নামাজের পরের আমল',
                  onTap: () => showComingSoon(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.info,
    required this.read,
    required this.onToggleRead,
  });

  final WaqtInfo info;
  final bool read;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.green900,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'আজকের ${info.name} ওয়াক্ত',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              _ReadChip(read: read, onTap: onToggleRead),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'ওয়াক্ত থাকে ${info.endsAt}',
            style: TextStyle(fontSize: 14, color: p.textOnDarkMuted),
          ),
        ],
      ),
    );
  }
}

class _ReadChip extends StatelessWidget {
  const _ReadChip({required this.read, required this.onTap});

  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: read ? p.gold500 : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: p.gold500)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('read-chip'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTheme.touchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            read ? 'পড়া হয়েছে ✓' : 'পড়েছি',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: read ? p.green900 : p.gold500,
            ),
          ),
        ),
      ),
    );
  }
}

class _RakatGrid extends StatelessWidget {
  const _RakatGrid({required this.parts});

  final List<RakatPart> parts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 10.0;
        final width = (c.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < parts.length; i++)
              SizedBox(
                width: width,
                child: _RakatCard(number: i + 1, part: parts[i]),
              ),
          ],
        );
      },
    );
  }
}

class _RakatCard extends StatelessWidget {
  const _RakatCard({required this.number, required this.part});

  final int number;
  final RakatPart part;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fard = part.isFard;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fard ? p.mint100 : p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fard ? p.mint100 : p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.green900,
              shape: BoxShape.circle,
            ),
            child: Text(
              bn(number),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                bn(part.count),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: p.heading,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'রাকাত',
                style: TextStyle(fontSize: 13, color: p.textMuted),
              ),
            ],
          ),
          Text(
            part.type,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: fard ? p.onMint : p.textPrimary,
            ),
          ),
          if (part.subLabel != null)
            Text(
              part.subLabel!,
              style: TextStyle(fontSize: 12, color: p.textMuted),
            ),
        ],
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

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
        minTileHeight: 56,
        leading: Icon(icon, color: p.gold700),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: p.heading,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: p.textMuted),
        onTap: onTap,
      ),
    );
  }
}
