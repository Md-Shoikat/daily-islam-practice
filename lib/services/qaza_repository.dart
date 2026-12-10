import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../data/namaz_content.dart';
import '../utils/dates.dart';

/// Days counted for the "কত বছর / মাস" helper (1 qaza per prayer per day).
int estimateMissedDays({int years = 0, int months = 0}) =>
    years * 365 + months * 30;

/// Qaza (missed fard + witr) tracker.
///
/// Box `qaza`:
/// - `owed`: {prayer name → remaining count}
/// - `done`: {prayer name → total made up so far} (for the progress bar)
/// - `goal`: daily goal in prayers (0 = off)
/// - `day.<yyyy-MM-dd>`: {prayer name → made up that day} (history)
/// - `added.<yyyy-MM-dd>`: [waqt names] added from the daily tracker that day
class QazaRepository {
  QazaRepository._(this._box);

  static const String boxName = 'qaza';

  static QazaRepository? _instance;

  static QazaRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('QazaRepository.init() has not been called');
    }
    return repo;
  }

  static Future<QazaRepository> init() async {
    final box = await Hive.openBox<dynamic>(boxName);
    return _instance = QazaRepository._(box);
  }

  @visibleForTesting
  static Future<QazaRepository> initInMemory() async {
    final box = await Hive.openBox<dynamic>(boxName, bytes: Uint8List(0));
    return _instance = QazaRepository._(box);
  }

  final Box<dynamic> _box;

  ValueListenable<Box<dynamic>> listenable() => _box.listenable();

  Map<QazaPrayer, int> _counts(String key) {
    final raw = _box.get(key) as Map? ?? const {};
    return {for (final p in QazaPrayer.values) p: raw[p.name] as int? ?? 0};
  }

  Future<void> _putCounts(String key, Map<QazaPrayer, int> counts) =>
      _box.put(key, {
        for (final e in counts.entries)
          if (e.value != 0) e.key.name: e.value,
      });

  int owed(QazaPrayer p) => _counts('owed')[p]!;

  int get totalOwed => _counts('owed').values.fold(0, (a, b) => a + b);

  int done(QazaPrayer p) => _counts('done')[p]!;

  int get totalDone => _counts('done').values.fold(0, (a, b) => a + b);

  /// Made up / (made up + remaining); 0 when nothing was ever owed.
  double get progress {
    final all = totalDone + totalOwed;
    return all == 0 ? 0 : totalDone / all;
  }

  Future<void> setOwed(QazaPrayer p, int count) {
    final owed = _counts('owed')..[p] = count < 0 ? 0 : count;
    return _putCounts('owed', owed);
  }

  Future<void> addOwed(QazaPrayer p, int count) => setOwed(p, owed(p) + count);

  /// Adds [count] to every prayer (used by the years / months helper).
  Future<void> addOwedToAll(int count) {
    final owed = _counts('owed');
    for (final p in QazaPrayer.values) {
      owed[p] = owed[p]! + count;
    }
    return _putCounts('owed', owed);
  }

  /// "+১ আদায় করলাম": one less owed, recorded on [day]. Returns false when
  /// nothing is owed.
  Future<bool> recordPrayed(QazaPrayer p, DateTime day) async {
    final owed = _counts('owed');
    if (owed[p]! <= 0) return false;
    owed[p] = owed[p]! - 1;
    final done = _counts('done')..[p] = this.done(p) + 1;
    final key = 'day.${dateKey(day)}';
    final today = _counts(key)..[p] = _counts(key)[p]! + 1;
    await _putCounts('owed', owed);
    await _putCounts('done', done);
    await _putCounts(key, today);
    return true;
  }

  /// Undo of [recordPrayed] for the same [day].
  Future<void> undoPrayed(QazaPrayer p, DateTime day) async {
    final key = 'day.${dateKey(day)}';
    final today = _counts(key);
    if (today[p]! <= 0) return;
    today[p] = today[p]! - 1;
    final done = _counts('done')..[p] = this.done(p) - 1;
    await _putCounts(key, today);
    await _putCounts('done', done);
    await addOwed(p, 1);
  }

  Map<QazaPrayer, int> prayedOn(DateTime day) => _counts('day.${dateKey(day)}');

  int prayedCountOn(DateTime day) =>
      prayedOn(day).values.fold(0, (a, b) => a + b);

  /// Days with qaza made up, newest first.
  List<DateTime> historyDays() {
    final days = [
      for (final k in _box.keys)
        if (k is String &&
            k.startsWith('day.') &&
            (_box.get(k) as Map).isNotEmpty)
          parseDateKey(k.substring(4)),
    ]..sort((a, b) => b.compareTo(a));
    return days;
  }

  int get dailyGoal => _box.get('goal') as int? ?? 0;

  Future<void> setDailyGoal(int goal) => _box.put('goal', goal < 0 ? 0 : goal);

  /// Whether [waqt] of [day] was already added from the daily tracker.
  bool wasAdded(DateTime day, Waqt waqt) =>
      (_box.get('added.${dateKey(day)}') as List? ?? const []).contains(
        waqt.name,
      );

  /// "কাযা তালিকায় যোগ করুন" from the daily tracker: owes one more fard of
  /// [waqt] and remembers it so the offer is not shown again. [alsoWitr]
  /// (Isha only) owes one witr too.
  Future<void> addFromTracker(
    DateTime day,
    Waqt waqt, {
    bool alsoWitr = false,
  }) async {
    if (wasAdded(day, waqt)) return;
    final key = 'added.${dateKey(day)}';
    final list = [...(_box.get(key) as List? ?? const []), waqt.name];
    await _box.put(key, list);
    await addOwed(qazaForWaqt(waqt), 1);
    if (alsoWitr) await addOwed(QazaPrayer.witr, 1);
  }
}
