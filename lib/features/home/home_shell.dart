import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_screen.dart';
import '../settings/settings_screen.dart';
import 'home_screen.dart';

/// الهيكل الرئيسي: أربعة تبويبات (الرئيسية / القرآن / القبلة / الإعدادات).
/// المسبحة والأذكار والمواقيت شاشات بتتفتح من الرئيسية.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static HomeShellState? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HomeShellScope>()?.state;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _index = 0;

  void openTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return _HomeShellScope(
      state: this,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: <Widget>[
            const HomeScreen(),
            const QuranScreen(),
            // القبلة بتاخد علم الظهور: مستشعراتها كانت بتشتغل من أول فتح
            // التطبيق وهي مخفية جوه الـIndexedStack.
            RoyalPaper(child: QiblaScreen(active: _index == 2)),
            const RoyalPaper(child: SettingsScreen()),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: openTab,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: S.navHome,
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: S.navQuran,
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: S.navQibla,
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: S.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeShellScope extends InheritedWidget {
  const _HomeShellScope({required this.state, required super.child});

  final HomeShellState state;

  @override
  bool updateShouldNotify(_HomeShellScope oldWidget) => false;
}
