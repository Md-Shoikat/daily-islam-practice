import 'package:material_ui/material_ui.dart';

import '../../data/duas.dart';
import '../../services/audio_service.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../widgets/audio_play_button.dart';
import '../../widgets/common.dart';
import '../../widgets/recitation_view.dart';
import '../wazifa/wazifa_form_screen.dart';

/// One dua: Arabic, pronunciation, meaning, fazilat (only if filled), and a
/// button to start it as a wazifa.
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({super.key, required this.dua});

  final Dua dua;

  Future<void> _addAsWazifa(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => WazifaFormScreen(
          initialName: dua.name,
          initialArabic: dua.arabic,
          initialMeaning: dua.meaning,
        ),
      ),
    );
    if (saved ?? false) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('ওজিফা হিসেবে যোগ হয়েছে')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
            AppTheme.screenPadH,
            AppTheme.screenPadTop,
          ),
          children: [
            BackHeader(title: dua.name),
            const SizedBox(height: 10),
            const Align(alignment: Alignment.centerLeft, child: DraftNotice()),
            const SizedBox(height: AppTheme.sectionGap),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (AudioService.instance.hasAudio(dua.id))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AudioPlayButton(id: dua.id),
                      ),
                    ),
                  RecitationView(recitation: dua.recitation),
                ],
              ),
            ),
            if (dua.hasFazilat) ...[
              const SizedBox(height: AppTheme.sectionGap),
              Container(
                key: const Key('fazilat'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.mint100,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('ফজিলত'),
                    const SizedBox(height: 6),
                    Text(
                      dua.fazilat!,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: p.textPrimary,
                      ),
                    ),
                    if (dua.fazilatReference != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'সূত্র: ${dua.fazilatReference}',
                        style: TextStyle(fontSize: 13, color: p.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTheme.sectionGap),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                key: const Key('add-as-wazifa'),
                onPressed: () => _addAsWazifa(context),
                style: FilledButton.styleFrom(
                  backgroundColor: p.gold500,
                  foregroundColor: p.green900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.banglaFont,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('ওজিফা হিসেবে যোগ করুন'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
