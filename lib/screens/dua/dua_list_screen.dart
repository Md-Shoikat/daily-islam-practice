import 'package:material_ui/material_ui.dart';

import '../../data/duas.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'dua_detail_screen.dart';

/// দোয়া tab: starter list of duas / dhikr.
class DuaListScreen extends StatelessWidget {
  const DuaListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
          ),
          children: [
            Text(
              'দোয়া',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: p.heading,
              ),
            ),
            const SizedBox(height: 10),
            const Align(alignment: Alignment.centerLeft, child: DraftNotice()),
            for (final dua in duas) ...[
              const SizedBox(height: 10),
              _DuaCard(
                dua: dua,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DuaDetailScreen(dua: dua),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua, required this.onTap});

  final Dua dua;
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
      child: InkWell(
        key: Key('dua-${dua.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dua.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: p.heading,
                      ),
                    ),
                    Text(
                      dua.meaning,
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  dua.arabic,
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.arabic.copyWith(
                    fontSize: 20,
                    color: p.gold700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
