import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../widgets/confirm_delete_dialog.dart';

/// Add a new wazifa, or edit [existing] when given.
class WazifaFormScreen extends StatefulWidget {
  const WazifaFormScreen({super.key, this.existing});

  final Wazifa? existing;

  @override
  State<WazifaFormScreen> createState() => _WazifaFormScreenState();
}

class _WazifaFormScreenState extends State<WazifaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _arabic;
  late final TextEditingController _target;
  late final TextEditingController _days;
  late DateTime _startDate;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final w = widget.existing;
    _name = TextEditingController(text: w?.name ?? '');
    _arabic = TextEditingController(text: w?.arabicText ?? '');
    _target = TextEditingController(text: w == null ? '' : bn(w.targetCount));
    _days = TextEditingController(text: w == null ? '' : bn(w.periodDays));
    _startDate = w?.startDate ?? today();
  }

  @override
  void dispose() {
    _name.dispose();
    _arabic.dispose();
    _target.dispose();
    _days.dispose();
    super.dispose();
  }

  String? _validatePositive(String? value, String label, {int max = 100000000}) {
    final n = parseBnInt(value ?? '');
    if (n == null) return '$label লিখুন (সংখ্যায়)';
    if (n <= 0) return '$label শূন্যের বেশি হতে হবে';
    if (n > max) return '$label অনেক বড়';
    return null;
  }

  Future<void> _pickDate() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          DateTime(_startDate.year, _startDate.month, _startDate.day),
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      helpText: 'শুরুর তারিখ',
      cancelText: 'বাতিল',
      confirmText: 'ঠিক আছে',
    );
    if (picked != null) setState(() => _startDate = dateOnly(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = WazifaRepository.instance;
    final arabic = _arabic.text.trim();
    final target = parseBnInt(_target.text)!;
    final days = parseBnInt(_days.text)!;
    final existing = widget.existing;

    final wazifa = existing == null
        ? Wazifa(
            id: WazifaRepository.newId(),
            name: _name.text.trim(),
            arabicText: arabic.isEmpty ? null : arabic,
            targetCount: target,
            periodDays: days,
            startDate: _startDate,
            createdAt: DateTime.now(),
          )
        // Re-read so counts recorded meanwhile are not overwritten.
        : (repo.getById(existing.id) ?? existing).copyWith(
            name: _name.text.trim(),
            arabicText: arabic.isEmpty ? null : arabic,
            clearArabicText: arabic.isEmpty,
            targetCount: target,
            periodDays: days,
            startDate: _startDate,
          );

    await repo.save(wazifa);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final w = widget.existing!;
    final ok = await confirmDeleteWazifa(context, w.name);
    if (!ok) return;
    await WazifaRepository.instance.delete(w.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = parseBnInt(_days.text);
    final endDate = days != null && days > 0
        ? _startDate.add(Duration(days: days - 1))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'ওজিফা সম্পাদনা' : 'নতুন ওজিফা'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'মুছে ফেলুন',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'নাম',
                hintText: 'যেমন: আস্তাগফিরুল্লাহ',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'নাম লিখুন' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: AppTheme.arabic.copyWith(fontSize: 22),
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'আরবি (ঐচ্ছিক)',
                hintText: 'أَسْتَغْفِرُ اللّٰهَ',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'মোট লক্ষ্য (বার)',
                hintText: 'যেমন: ১০০০০',
              ),
              validator: (v) => _validatePositive(v, 'লক্ষ্য'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'সময়কাল (দিন)',
                hintText: 'যেমন: ৩০',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) => _validatePositive(v, 'দিন', max: 3650),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: theme.colorScheme.outline),
              ),
              leading: const Icon(Icons.event),
              title: const Text('শুরুর তারিখ'),
              subtitle: Text(
                endDate == null
                    ? bnDate(_startDate)
                    : '${bnDate(_startDate)} — ${bnDate(endDate)}',
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickDate,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('সংরক্ষণ করুন', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
