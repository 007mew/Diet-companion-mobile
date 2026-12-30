import 'package:flutter/material.dart';
import 'screens/dashboard_tab.dart';
import 'screens/diet_tab.dart';
import 'screens/exercise_tab.dart';
import 'screens/settings_tab.dart';
import 'screens/sleep_biometrics_tab.dart';
import 'state/recomp_controller.dart';
import 'theme/balance_bite_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BalanceBiteApp());
}

class BalanceBiteApp extends StatefulWidget {
  const BalanceBiteApp({super.key});

  @override
  State<BalanceBiteApp> createState() => _BalanceBiteAppState();
}

class _BalanceBiteAppState extends State<BalanceBiteApp> {
  final RecompController _controller = RecompController();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectTab(int idx) {
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final dark = _controller.data.darkMode;
        return MaterialApp(
          title: 'BalanceBite',
          debugShowCheckedModeBanner: false,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          theme: BalanceBiteTheme.light(),
          darkTheme: BalanceBiteTheme.dark(),
          home: Builder(
            builder: (context) {
              final cs = Theme.of(context).colorScheme;
              return Scaffold(
                appBar: AppBar(
                  title: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        child: const Icon(Icons.eco, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'BalanceBite',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                body: _controller.isLoaded
                    ? IndexedStack(
                        index: _tabIndex,
                        children: [
                          DashboardTab(
                            controller: _controller,
                            onNavigateToTab: _selectTab,
                          ),
                          DietTab(controller: _controller),
                          ExerciseTab(controller: _controller),
                          SleepBiometricsTab(controller: _controller),
                          SettingsTab(controller: _controller),
                        ],
                      )
                    : const Center(child: CircularProgressIndicator()),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: _selectTab,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.today_outlined),
                      selectedIcon: Icon(Icons.today),
                      label: 'Today',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.restaurant_outlined),
                      selectedIcon: Icon(Icons.restaurant),
                      label: 'Diet',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.fitness_center_outlined),
                      selectedIcon: Icon(Icons.fitness_center),
                      label: 'Exercise',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bedtime_outlined),
                      selectedIcon: Icon(Icons.bedtime),
                      label: 'Sleep',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: 'Settings',
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
