import 'package:daily_islam_practice/models/wazifa.dart';
import 'package:daily_islam_practice/services/prayer_repository.dart';
import 'package:daily_islam_practice/services/qaza_repository.dart';
import 'package:daily_islam_practice/services/settings_repository.dart';
import 'package:daily_islam_practice/services/wazifa_repository.dart';
import 'package:daily_islam_practice/utils/dates.dart';
import 'package:hive_ce/hive_ce.dart';

/// Fresh in-memory repositories (wazifas + prayers) for each test.
Future<WazifaRepository> setUpRepo() async {
  await Hive.close();
  await PrayerRepository.initInMemory();
  await SettingsRepository.initInMemory();
  await QazaRepository.initInMemory();
  return WazifaRepository.initInMemory();
}

Wazifa sampleWazifa({
  String id = 'w1',
  String name = 'আস্তাগফিরুল্লাহ',
  String? arabic = 'أَسْتَغْفِرُ اللّٰهَ',
  String? meaning = 'আমি আল্লাহর কাছে ক্ষমা চাই',
  int target = 300,
  int days = 30,
  Map<String, int>? counts,
}) => Wazifa(
  id: id,
  name: name,
  arabicText: arabic,
  meaning: meaning,
  targetCount: target,
  periodDays: days,
  startDate: today(),
  createdAt: DateTime(2026),
  dailyCounts: counts,
);
