import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/dashboard_tab.dart';
import 'screens/diet_tab.dart';
import 'screens/exercise_tab.dart';
import 'screens/settings_tab.dart';
import 'screens/sleep_biometrics_tab.dart';
import 'screens/splash_screen.dart';
import 'state/recomp_controller.dart';
import 'theme/balance_bite_theme.dart';
import 'widgets/cinematic_motion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BalanceBiteApp());
}

class BalanceBiteApp extends StatefulWidget {
  final bool showSplash;

  const BalanceBiteApp({super.key, this.showSplash = true});

  @override
  State<BalanceBiteApp> createState() => _BalanceBiteAppState();
}

class _BalanceBiteAppState extends State<BalanceBiteApp> {
  final RecompController _controller = RecompController();
  late final PageController _pageController;
  int _tabIndex = 0;
  bool _programmaticPageJump = false;
  bool _fullScreen = false;
  late bool _showingSplash;

  static const _scrollBehavior = MaterialScrollBehavior();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _tabIndex);
    _showingSplash = widget.showSplash;
    _controller.load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectTab(int idx) async {
    if (_tabIndex == idx) return;
    HapticFeedback.lightImpact();
    setState(() => _tabIndex = idx);
    if (!_pageController.hasClients) return;
    _programmaticPageJump = true;
    try {
      await _pageController.animateToPage(
        idx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _programmaticPageJump = false;
    }
  }

  void _onPageSwiped(int idx) {
    if (_programmaticPageJump || _tabIndex == idx) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = idx);
  }

  Future<void> _toggleFullScreen() async {
    HapticFeedback.lightImpact();
    final next = !_fullScreen;
    setState(() => _fullScreen = next);
    await SystemChrome.setEnabledSystemUIMode(
      next ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final dark = _controller.data.darkMode;
        final accentIdx = _controller.data.accentColorIndex;
        return MaterialApp(
          title: 'BalanceBite',
          debugShowCheckedModeBanner: false,
          scrollBehavior: _scrollBehavior.copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          theme: BalanceBiteTheme.light(accentIndex: accentIdx),
          darkTheme: BalanceBiteTheme.dark(accentIndex: accentIdx),
          builder: (context, child) {
            final screenSize = MediaQuery.sizeOf(context);
            if (kIsWeb && screenSize.width > 500 && !_fullScreen) {
              final phoneHeight =
                  (screenSize.height - 24).clamp(480.0, 892.0);
              return Container(
                color: dark ? const Color(0xFF06080C) : const Color(0xFFDCE2EE),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  width: 412,
                  height: phoneHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 32,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(412, phoneHeight),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              );
            }
            return child ?? const SizedBox.shrink();
          },
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            child: _showingSplash
                ? BalanceBiteSplash(
                    key: const ValueKey('splash'),
                    onFinished: () => setState(() => _showingSplash = false),
                  )
                : Builder(
                    key: const ValueKey('shell'),
                    builder: (context) {
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      final tabMeta = _tabMetaFor(_tabIndex, isDark);

                      return Scaffold(
                        appBar: AppBar(
                          title: Row(
                            children: [
                              const BouncyTap(
                                child: BalanceBiteLogoMark(size: 34),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'BalanceBite',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const Spacer(),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                switchInCurve: Curves.easeOutBack,
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(
                                  opacity: anim,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.86,
                                      end: 1.0,
                                    ).animate(anim),
                                    child: child,
                                  ),
                                ),
                                child: Container(
                                  key: ValueKey(_tabIndex),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: tabMeta.color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          tabMeta.color.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(tabMeta.icon,
                                          size: 13, color: tabMeta.color),
                                      const SizedBox(width: 5),
                                      Text(
                                        tabMeta.badge,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: tabMeta.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              BouncyTap(
                                child: IconButton(
                                  tooltip: _fullScreen
                                      ? 'Exit Full Screen'
                                      : 'Go Full Screen',
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    _fullScreen
                                        ? Icons.fullscreen_exit_rounded
                                        : Icons.fullscreen_rounded,
                                  ),
                                  onPressed: _toggleFullScreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        body: _controller.isLoaded
                            ? PageView.builder(
                                controller: _pageController,
                                itemCount: 5,
                                physics: const BouncingScrollPhysics(
                                  parent: PageScrollPhysics(),
                                ),
                                onPageChanged: _onPageSwiped,
                                itemBuilder: (context, index) {
                                  return AnimatedBuilder(
                                    animation: _pageController,
                                    builder: (context, child) {
                                      double offset = 0.0;
                                      if (_pageController.hasClients &&
                                          _pageController
                                              .position.haveDimensions) {
                                        final page = _pageController.page ??
                                            _tabIndex.toDouble();
                                        offset = (page - index).abs().clamp(0.0, 1.0);
                                      }
                                      final scale = 1.0 - (offset * 0.06);
                                      final opacity =
                                          (1.0 - offset * 0.45).clamp(0.0, 1.0);
                                      return Opacity(
                                        opacity: opacity,
                                        child: Transform.scale(
                                          scale: scale,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: _buildTabAt(index),
                                  );
                                },
                              )
                            : const Center(child: CircularProgressIndicator()),
                        bottomNavigationBar: _PlayfulBottomNav(
                          key: const Key('bottom_nav'),
                          currentIndex: _tabIndex,
                          isDark: isDark,
                          onSelect: _selectTab,
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }

  ({String badge, IconData icon, Color color}) _tabMetaFor(
      int index, bool isDark) {
    switch (index) {
      case 0:
        return (
          badge: 'Focus',
          icon: Icons.auto_awesome_mosaic_rounded,
          color: BalanceBiteTheme.caloriesColor(isDark),
        );
      case 1:
        return (
          badge: 'Fuel',
          icon: Icons.lunch_dining_rounded,
          color: BalanceBiteTheme.movementColor(isDark),
        );
      case 2:
        return (
          badge: 'Move',
          icon: Icons.local_fire_department_rounded,
          color: BalanceBiteTheme.hydrationColor(isDark),
        );
      case 3:
        return (
          badge: 'Sync',
          icon: Icons.nights_stay_rounded,
          color: BalanceBiteTheme.sleepColor(isDark),
        );
      case 4:
      default:
        return (
          badge: 'Goals',
          icon: Icons.tune_rounded,
          color: BalanceBiteTheme.weightColor(isDark),
        );
    }
  }

  Widget _buildTabAt(int index) {
    switch (index) {
      case 0:
        return DashboardTab(
          controller: _controller,
          onNavigateToTab: _selectTab,
        );
      case 1:
        return DietTab(
          controller: _controller,
          animationsEnabled: true,
        );
      case 2:
        return ExerciseTab(controller: _controller);
      case 3:
        return SleepBiometricsTab(controller: _controller);
      case 4:
      default:
        return SettingsTab(controller: _controller);
    }
  }
}

class _PlayfulBottomNav extends StatelessWidget {
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onSelect;

  const _PlayfulBottomNav({
    super.key,
    required this.currentIndex,
    required this.isDark,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      (
        label: 'Today',
        icon: Icons.auto_awesome_mosaic_rounded,
        color: BalanceBiteTheme.caloriesColor(isDark),
      ),
      (
        label: 'Diet',
        icon: Icons.lunch_dining_rounded,
        color: BalanceBiteTheme.movementColor(isDark),
      ),
      (
        label: 'Exercise',
        icon: Icons.local_fire_department_rounded,
        color: BalanceBiteTheme.hydrationColor(isDark),
      ),
      (
        label: 'Sleep',
        icon: Icons.nights_stay_rounded,
        color: BalanceBiteTheme.sleepColor(isDark),
      ),
      (
        label: 'Settings',
        icon: Icons.tune_rounded,
        color: BalanceBiteTheme.weightColor(isDark),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? BalanceBiteTheme.darkCard
            : BalanceBiteTheme.lightCard,
        border: Border(
          top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final item = items[i];
            final selected = currentIndex == i;
            return Expanded(
              child: BouncyTap(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelect(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 14 : 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? LinearGradient(
                                  colors: [
                                    item.color,
                                    item.color.withValues(alpha: 0.75),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: selected
                              ? null
                              : item.color.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: item.color.withValues(alpha: 0.38),
                                    blurRadius: 12,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: item.color.withValues(alpha: 0.0),
                                    blurRadius: 0,
                                    offset: Offset.zero,
                                  ),
                                ],
                        ),
                        child: AnimatedScale(
                          scale: selected ? 1.16 : 1.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: selected ? Colors.white : item.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: (Theme.of(context).textTheme.labelSmall ??
                                const TextStyle(fontSize: 11))
                            .copyWith(
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected ? item.color : cs.onSurfaceVariant,
                        ),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
