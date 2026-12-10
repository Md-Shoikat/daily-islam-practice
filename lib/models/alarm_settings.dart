/// When a waqt alarm rings.
enum AlarmMode {
  /// At the start of the waqt.
  atStart('ওয়াক্ত শুরুতে'),

  /// 10 minutes after the waqt starts.
  tenMinAfter('১০ মিনিট পরে'),

  /// 20 minutes before the waqt ends.
  twentyMinBeforeEnd('শেষ হওয়ার ২০ মিনিট আগে');

  const AlarmMode(this.label);

  final String label;

  static AlarmMode fromName(String? name) => AlarmMode.values
      .firstWhere((m) => m.name == name, orElse: () => AlarmMode.atStart);
}

/// Alarm sound. [azan] needs a bundled azan file (see CLAUDE.md).
enum AlarmSound {
  standard('ফোনের ডিফল্ট শব্দ'),
  azan('আজান');

  const AlarmSound(this.label);

  final String label;

  static AlarmSound fromName(String? name) => AlarmSound.values
      .firstWhere((s) => s.name == name, orElse: () => AlarmSound.standard);
}

/// Alarm setting for one waqt.
class WaqtAlarm {
  const WaqtAlarm({this.enabled = false, this.mode = AlarmMode.atStart});

  final bool enabled;
  final AlarmMode mode;

  WaqtAlarm copyWith({bool? enabled, AlarmMode? mode}) => WaqtAlarm(
        enabled: enabled ?? this.enabled,
        mode: mode ?? this.mode,
      );

  Map<String, dynamic> toMap() => {'enabled': enabled, 'mode': mode.name};

  factory WaqtAlarm.fromMap(Map<dynamic, dynamic>? map) => map == null
      ? const WaqtAlarm()
      : WaqtAlarm(
          enabled: map['enabled'] as bool? ?? false,
          mode: AlarmMode.fromName(map['mode'] as String?),
        );
}
