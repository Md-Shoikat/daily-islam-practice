import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/wazifa_card.dart';
import 'tasbih_counter_screen.dart';
import 'wazifa_form_screen.dart';

/// ওজিফা tab: list of all wazifas with progress.
class WazifaListScreen extends StatelessWidget {
  const WazifaListScreen({super.key});

  Future<void> _openForm(BuildContext context, [Wazifa? wazifa]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WazifaFormScreen(existing: wazifa),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Wazifa wazifa) async {
    final ok = await confirmDeleteWazifa(context, wazifa.name);
    if (ok) await WazifaRepository.instance.delete(wazifa.id);
  }

  @override
  Widget build(BuildContext context) {
    final repo = WazifaRepository.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('ওজিফা')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('নতুন ওজিফা'),
      ),
      body: ValueListenableBuilder<Box<Map>>(
        valueListenable: repo.listenable(),
        builder: (context, _, _) {
          final items = repo.getAll();
          if (items.isEmpty) return const _EmptyState();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final w = items[i];
              return WazifaCard(
                wazifa: w,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TasbihCounterScreen(wazifaId: w.id),
                  ),
                ),
                onEdit: () => _openForm(context, w),
                onDelete: () => _delete(context, w),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 72, color: theme.colorScheme.secondary),
            const SizedBox(height: 16),
            Text('এখনও কোনো ওজিফা নেই', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'নিচের বোতাম চেপে আপনার প্রথম ওজিফা যোগ করুন',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
