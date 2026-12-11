import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../data/namaz_content.dart';
import '../utils/dates.dart';

/// Which of the 5 daily prayers were read, per day.
///
/// Box `prayers`: key `yyyy-MM-dd` → list of [Waqt] names read that day,
/// e.g. `['fajr', 'asr']`. Days with nothing read are not stored.
class PrayerRepository {
  PrayerRepository._(this._box);

  static const String boxName = 'prayers';

  static PrayerRepository? _instance;

  static PrayerRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('PrayerRepository.init() has not been called');
    }
    return repo;
  }

  static Future<PrayerRepository> init() async {
    final box = await Hive.openBox<List>(boxName);
    return _instance = PrayerRepository._(box);
  }

  /// In-memory box for tests.
  @visibleForTesting
  static Future<PrayerRepository> initInMemory() async {
    final box = await Hive.openBox<List>(boxName, bytes: Uint8List(0));
    return _instance = PrayerRepository._(box);
  }

  final Box<List> _box;

  ValueListenable<Box<List>> listenable() => _box.listenable();

  Set<Waqt> readOn(DateTime day) {
    final raw = _box.get(dateKey(day)) ?? const [];
    return {
      for (final name in raw)
        for (final w in Waqt.values)
          if (w.name == name) w,
    };
  }

  bool isRead(DateTime day, Waqt waqt) => readOn(day).contains(waqt);

  int countOn(DateTime day) => readOn(day).length;

  /// Whether any prayer has been ticked on any day (days with nothing read
  /// are not stored). Used to hide the missed-Isha banner on a fresh install.
  bool get hasAnyRecord => _box.isNotEmpty;

  Future<void> setRead(DateTime day, Waqt waqt, bool read) {
    final set = readOn(day);
    read ? set.add(waqt) : set.remove(waqt);
    final key = dateKey(day);
    if (set.isEmpty) return _box.delete(key);
    // Store in waqt order for readability.
    final names = [
      for (final w in Waqt.values)
        if (set.contains(w)) w.name,
    ];
    return _box.put(key, names);
  }

  Future<void> toggle(DateTime day, Waqt waqt) =>
      setRead(day, waqt, !isRead(day, waqt));
}
