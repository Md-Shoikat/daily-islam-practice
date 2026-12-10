import 'package:material_ui/material_ui.dart';

/// Asks the user to confirm deleting a wazifa. Returns `true` if confirmed.
Future<bool> confirmDeleteWazifa(BuildContext context, String name) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ওজিফা মুছে ফেলবেন?'),
      content: Text(
        '"$name" এবং এর সব গণনার হিসাব স্থায়ীভাবে মুছে যাবে।',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('বাতিল'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('মুছে ফেলুন'),
        ),
      ],
    ),
  );
  return result ?? false;
}
