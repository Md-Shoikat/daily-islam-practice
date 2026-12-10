import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'ওজিফা',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'ক্যালেন্ডার',
          ),
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque),
            label: 'নামাজ',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'দোয়া',
          ),
        ],
      ),
    );
  }
}
