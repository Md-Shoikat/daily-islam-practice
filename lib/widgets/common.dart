import 'package:material_ui/material_ui.dart';

import '../data/namaz_content.dart' show draftNote;
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';

/// 44px round icon button.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = foreground ?? p.heading;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background ?? p.surface,
        shape: CircleBorder(
          side: background == null
              ? BorderSide(color: p.border)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppTheme.touchTarget,
            child: Icon(
              icon,
              color: onPressed == null ? fg.withValues(alpha: 0.4) : fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// Back button + title (+ optional subtitle), for pushed screens.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        RoundIconButton(
          icon: Icons.arrow_back,
          tooltip: 'ফিরে যান',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: p.heading,
                  height: 1.3,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small "draft content" notice for screens showing unverified religious text.
class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: p.gold100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.gold200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 16, color: p.gold700),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              draftNote,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.gold700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section title (16 bold heading colour).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: context.palette.heading,
      ),
    );
  }
}

void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('শীঘ্রই আসছে')));
}
