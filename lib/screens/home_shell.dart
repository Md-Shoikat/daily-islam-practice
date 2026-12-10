import 'package:material_ui/material_ui.dart';

import '../widgets/app_bottom_nav.dart';
import 'coming_soon_screen.dart';
import 'wazifa/wazifa_list_screen.dart';

/// Root screen with the four bottom-navigation tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = <Widget>[
    WazifaListScreen(),
    ComingSoonScreen(title: 'ক্যালেন্ডার', icon: Icons.calendar_month),
    ComingSoonScreen(title: 'নামাজ', icon: Icons.mosque),
    ComingSoonScreen(title: 'দোয়া', icon: Icons.menu_book),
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
