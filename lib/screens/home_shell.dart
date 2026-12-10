import 'package:material_ui/material_ui.dart';

import '../services/alarm_scheduler.dart';
import '../widgets/app_bottom_nav.dart';
import 'calendar/calendar_screen.dart';
import 'dua/dua_list_screen.dart';
import 'namaz/namaz_screen.dart';
import 'wazifa/wazifa_list_screen.dart';

/// Root screen with the four bottom-navigation tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// On return to the app: refresh (the date may have changed) and
  /// reschedule alarms (permissions may have changed in system settings).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      AlarmScheduler.instance.rescheduleAll();
    }
  }

  static const _tabs = <Widget>[
    WazifaListScreen(),
    CalendarScreen(),
    NamazScreen(),
    DuaListScreen(),
  ];

  static const _items = <AppNavItem>[
    AppNavItem(
      label: 'ওজিফা',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome,
    ),
    AppNavItem(
      label: 'ক্যালেন্ডার',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
    ),
    AppNavItem(
      label: 'নামাজ',
      icon: Icons.mosque_outlined,
      activeIcon: Icons.mosque,
    ),
    AppNavItem(
      label: 'দোয়া',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
