import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/wazifa.dart';
import '../utils/dates.dart';

/// Offline storage for wazifas, backed by a Hive box of plain maps
/// (no type adapters / code generation needed).
class WazifaRepository {
  WazifaRepository._(this._box);

  static const String boxName = 'wazifas';

  static WazifaRepository? _instance;

  static WazifaRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('WazifaRepository.init() has not been called');
    }
    return repo;
  }

  /// Opens the box. Call once from `main()` after `Hive.initFlutter()`.
  static Future<WazifaRepository> init() async {
    final box = await Hive.openBox<Map>(boxName);
    return _instance = WazifaRepository._(box);
  }

  /// Opens an in-memory box (nothing written to disk). For tests only.
  @visibleForTesting
  static Future<WazifaRepository> initInMemory() async {
    final box = await Hive.openBox<Map>(boxName, bytes: Uint8List(0));
    return _instance = WazifaRepository._(box);
  }

  final Box<Map> _box;

  /// Notifies whenever any wazifa changes. Use with [ValueListenableBuilder].
  ValueListenable<Box<Map>> listenable() => _box.listenable();

  List<Wazifa> getAll() {
    final list = _box.values.map(Wazifa.fromMap).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Wazifa? getById(String id) {
    final raw = _box.get(id);
    return raw == null ? null : Wazifa.fromMap(raw);
  }

  Future<void> save(Wazifa wazifa) => _box.put(wazifa.id, wazifa.toMap());

  Future<void> delete(String id) => _box.delete(id);

  /// Adds [delta] (may be negative) to the count for [day] (default: today).
  /// The count never drops below zero; empty days are removed.
  Future<void> addCount(String id, int delta, {DateTime? day}) async {
    final wazifa = getById(id);
    if (wazifa == null) return;
    final key = dateKey(day ?? today());
    final counts = Map<String, int>.of(wazifa.dailyCounts);
    final next = (counts[key] ?? 0) + delta;
    if (next <= 0) {
      counts.remove(key);
    } else {
      counts[key] = next;
    }
    await save(wazifa.copyWith(dailyCounts: counts));
  }

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
