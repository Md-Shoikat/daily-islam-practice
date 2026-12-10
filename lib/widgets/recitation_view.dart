import 'package:material_ui/material_ui.dart';

import '../data/namaz_content.dart' show Recitation;
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';

/// Arabic box + উচ্চারণ + অর্থ. Shared with the dua screens.
class RecitationView extends StatelessWidget {
  const RecitationView({super.key, required this.recitation});

  final Recitation recitation;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = recitation;
    TextStyle label() => TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: p.gold700,
        );
    final body = TextStyle(fontSize: 15, height: 1.5, color: p.textPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.label != null) ...[
          Text(
            r.label!,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: p.heading,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: p.gold100,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            r.arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTheme.arabic.copyWith(
              fontSize: 24,
              height: 1.7,
              color: p.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('উচ্চারণ', style: label()),
        const SizedBox(height: 2),
        Text(r.pronunciation, style: body),
        const SizedBox(height: 10),
        Text('অর্থ', style: label()),
        const SizedBox(height: 2),
        Text(r.meaning, style: body),
      ],
    );
  }
}
