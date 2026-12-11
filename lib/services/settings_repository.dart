import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../data/cities.dart';
import '../data/namaz_content.dart';
import '../models/alarm_settings.dart';
import '../models/voice.dart';

/// App settings in the Hive box `settings`:
/// - `cityId`: String (default [defaultCityId])
/// - `alarm.<waqt>`: map from [WaqtAlarm.toMap]
/// - `alarmSound`: [AlarmSound] name
/// - `tahajjud`: map from [TahajjudSettings.toMap]
/// - `voice`: [Voice] name (recitation voice, default পুরুষ)
class SettingsRepository {
  SettingsRepository._(this._box);

  static const String boxName = 'settings';

  static SettingsRepository? _instance;

  static SettingsRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('SettingsRepository.init() has not been called');
    }
    return repo;
  }

  /// The repository if [init] has run, else null (widgets that may be
  /// shown without storage, e.g. in tests).
  static SettingsRepository? get maybeInstance => _instance;

  static Future<SettingsRepository> init() async {
    final box = await Hive.openBox<dynamic>(boxName);
    return _instance = SettingsRepository._(box);
  }

  @visibleForTesting
  static Future<SettingsRepository> initInMemory() async {
    final box = await Hive.openBox<dynamic>(boxName, bytes: Uint8List(0));
    return _instance = SettingsRepository._(box);
  }

  final Box<dynamic> _box;

  ValueListenable<Box<dynamic>> listenable() => _box.listenable();

  City get city => cityById(_box.get('cityId') as String?);

  Future<void> setCity(City city) => _box.put('cityId', city.id);

  WaqtAlarm alarmFor(Waqt waqt) =>
      WaqtAlarm.fromMap(_box.get('alarm.${waqt.name}') as Map?);

  Map<Waqt, WaqtAlarm> get alarms => {
    for (final w in Waqt.values) w: alarmFor(w),
  };

  Future<void> setAlarm(Waqt waqt, WaqtAlarm alarm) =>
      _box.put('alarm.${waqt.name}', alarm.toMap());

  AlarmSound get alarmSound =>
      AlarmSound.fromName(_box.get('alarmSound') as String?);

  Future<void> setAlarmSound(AlarmSound sound) =>
      _box.put('alarmSound', sound.name);

  TahajjudSettings get tahajjud =>
      TahajjudSettings.fromMap(_box.get('tahajjud') as Map?);

  Future<void> setTahajjud(TahajjudSettings value) =>
      _box.put('tahajjud', value.toMap());

  Voice get voice => Voice.fromName(_box.get('voice') as String?);

  Future<void> setVoice(Voice voice) => _box.put('voice', voice.name);
}
