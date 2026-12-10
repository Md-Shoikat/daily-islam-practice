import 'package:material_ui/material_ui.dart';

import '../../models/wazifa.dart';
import '../../services/wazifa_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/bangla.dart';
import '../../utils/dates.dart';
import '../../utils/validators.dart';
import '../../widgets/confirm_delete_dialog.dart';

/// Add a new wazifa, or edit [existing] when given.
class WazifaFormScreen extends StatefulWidget {
  const WazifaFormScreen({
    super.key,
    this.existing,
    this.initialName,
    this.initialArabic,
    this.initialMeaning,
  });

  final Wazifa? existing;

  /// Pre-fill values for a new wazifa (e.g. from a dua). Ignored when editing.
  final String? initialName;
  final String? initialArabic;
  final String? initialMeaning;

  @override
  State<WazifaFormScreen> createState() => _WazifaFormScreenState();
}

class _WazifaFormScreenState extends State<WazifaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _arabic;
  late final TextEditingController _meaning;
  late final TextEditingController _target;
  late final TextEditingController _days;
  late DateTime _startDate;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final w = widget.existing;
    _name = TextEditingController(text: w?.name ?? widget.initialName ?? '');
    _arabic =
        TextEditingController(text: w?.arabicText ?? widget.initialArabic ?? '');
    _meaning =
        TextEditingController(text: w?.meaning ?? widget.initialMeaning ?? '');
    _target = TextEditingController(text: w == null ? '' : bn(w.targetCount));
    _days = TextEditingController(text: w == null ? '' : bn(w.periodDays));
    _startDate = w?.startDate ?? today();
  }

  @override
  void dispose() {
    _name.dispose();
    _arabic.dispose();
    _meaning.dispose();
    _target.dispose();
    _days.dispose();
    super.dispose();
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
    final meaning = _meaning.text.trim();
    final target = parseBnInt(_target.text)!;
    final days = parseBnInt(_days.text)!;
    final existing = widget.existing;

    final wazifa = existing == null
        ? Wazifa(
            id: WazifaRepository.newId(),
            name: _name.text.trim(),
            arabicText: arabic.isEmpty ? null : arabic,
            meaning: meaning.isEmpty ? null : meaning,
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
            meaning: meaning.isEmpty ? null : meaning,
            clearMeaning: meaning.isEmpty,
            targetCount: target,
            periodDays: days,
            startDate: _startDate,
          );

    await repo.save(wazifa);
    if (mounted) Navigator.of(context).pop(true);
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
    final endDate = days != null && days >= periodMin && days <= periodMax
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              key: const Key('field-name'),
              controller: _name,
              maxLength: nameMaxLength,
              decoration: const InputDecoration(
                labelText: 'নাম *',
                hintText: 'যেমন: আস্তাগফিরুল্লাহ',
              ),
              validator: validateName,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('field-arabic'),
              controller: _arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: AppTheme.arabic.copyWith(fontSize: 22),
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'আরবি (ঐচ্ছিক)',
                hintText: 'أَسْتَغْفِرُ اللّٰهَ',
                helperText: 'শুধু আরবি অক্ষর ও হরকত',
              ),
              validator: validateArabic,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('field-meaning'),
              controller: _meaning,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'অর্থ (ঐচ্ছিক)',
                hintText: 'যেমন: আমি আল্লাহর কাছে ক্ষমা চাই',
              ),
              validator: validateMeaning,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('field-target'),
              controller: _target,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'মোট লক্ষ্য (বার) *',
                hintText: 'যেমন: ১০০০০',
                helperText:
                    '${bnNum(targetMin)} থেকে ${bnNum(targetMax)} বার',
              ),
              validator: validateTarget,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('field-days'),
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'সময়কাল (দিন) *',
                hintText: 'যেমন: ৩০',
                helperText: '${bn(periodMin)} থেকে ${bn(periodMax)} দিন',
              ),
              onChanged: (_) => setState(() {}),
              validator: validatePeriod,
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
              key: const Key('save-button'),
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
