import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/alarm_scheduler.dart';
import 'services/audio_service.dart';
import 'services/prayer_repository.dart';
import 'services/qaza_repository.dart';
import 'services/settings_repository.dart';
import 'services/wazifa_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await WazifaRepository.init();
  await PrayerRepository.init();
  await SettingsRepository.init();
  await QazaRepository.init();
  await AudioService.instance.init();
  runApp(const DailyIslamApp());
  // Alarms: set up the plugin, then schedule the next 7 days. Not awaited
  // so a plugin problem can never block the UI.
  AlarmScheduler.instance
      .init()
      .then((_) => AlarmScheduler.instance.rescheduleAll())
      .catchError((Object e) => debugPrint('Alarm init failed: $e'));
}

class DailyIslamApp extends StatelessWidget {
  const DailyIslamApp({super.key, this.home = const HomeShell()});

  /// Overridable so widget tests can run without Hive.
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'দৈনিক ইসলামিক আমল',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      // Bangla for built-in widgets (date picker, dialogs, tooltips).
      // material_ui's delegates (Material + Cupertino + Widgets), not the
      // flutter_localizations copies, so they match material_ui's widgets.
      locale: const Locale('bn', 'BD'),
      supportedLocales: const [Locale('bn', 'BD')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );
  }
}
