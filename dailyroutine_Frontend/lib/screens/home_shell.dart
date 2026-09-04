import 'package:flutter/material.dart';
import '../helpers/snackbar_helper.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'dashboard_screen.dart';
import 'focus_screen.dart';
import 'habits_screen.dart';
import 'leaderboard_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'store_screen.dart';
import 'tasks_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _homeKey = GlobalKey<State<DashboardScreen>>();
  final _profileKey = GlobalKey<State<ProfileScreen>>();
  final _leaderboardKey = GlobalKey<LeaderboardScreenState>();
  final _storeKey = GlobalKey<StoreScreenState>();

  late final List<Widget> _tabs = [
    DashboardScreen(
      key: _homeKey,
      onNavigateToProfile: () => _select(5),
      onNavigateToAnalytics: () => _select(4),
      onNavigateToLeaderboard: () => _select(6),
      onNavigateToStore: () => _select(7),
    ),
    const TasksScreen(),
    const HabitsScreen(),
    const FocusScreen(),
    const AnalyticsScreen(),
    ProfileScreen(key: _profileKey),
    LeaderboardScreen(key: _leaderboardKey),
    StoreScreen(key: _storeKey),
  ];

  static const _mobileDestinations = [0, 1, 2, 3, 5];
  static const _labels = [
    'Home', 'Tasks', 'Habits', 'Focus', 'Analytics', 'Profile',
    'Leaderboard', 'Store'
  ];
  static const _icons = [
    Icons.home_outlined,
    Icons.checklist_outlined,
    Icons.favorite_outline,
    Icons.timer_outlined,
    Icons.bar_chart_outlined,
    Icons.person_outline,
    Icons.emoji_events_outlined,
    Icons.storefront_outlined,
  ];
  static const _selectedIcons = [
    Icons.home_rounded,
    Icons.checklist_rounded,
    Icons.favorite_rounded,
    Icons.timer_rounded,
    Icons.bar_chart_rounded,
    Icons.person_rounded,
    Icons.emoji_events_rounded,
    Icons.storefront_rounded,
  ];

  void _select(int i) {
    setState(() => _index = i);
  }

  @override
  void initState() {
    super.initState();
    ApiService.sessionExpired.addListener(_handleSessionExpired);
  }

  @override
  void dispose() {
    ApiService.sessionExpired.removeListener(_handleSessionExpired);
    super.dispose();
  }

  void _handleSessionExpired() {
    if (!ApiService.sessionExpired.value || !mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return ScaffoldMessenger(
      key: rootScaffoldKey,
      child: Scaffold(
        body: Row(
          children: [
            if (wide) _buildRail(),
            Expanded(
              child: SafeArea(
                child: IndexedStack(index: _index, children: _tabs),
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _mobileIndex,
                onDestinationSelected: (i) => _select(_mobileDestinations[i]),
                backgroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                height: 70,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                indicatorColor: AppColors.primary.withValues(alpha: 0.08),
                destinations: [
                  for (final i in _mobileDestinations)
                    NavigationDestination(
                      icon: Icon(_icons[i], size: 24),
                      selectedIcon: Icon(_selectedIcons[i], size: 24, color: AppColors.primary),
                      label: _labels[i],
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildRail() {
    return NavigationRail(
      selectedIndex: _index,
      onDestinationSelected: _select,
      labelType: wideLabelType(),
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primary.withValues(alpha: 0.08),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
        ),
      ),
      destinations: [
        for (var i = 0; i < _labels.length; i++)
          NavigationRailDestination(
            icon: Icon(_icons[i]),
            selectedIcon: Icon(_selectedIcons[i], color: AppColors.primary),
            label: Text(
              _labels[i],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }

  NavigationRailLabelType wideLabelType() {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 1200) return NavigationRailLabelType.all;
    if (w >= 1000) return NavigationRailLabelType.selected;
    return NavigationRailLabelType.none;
  }

  int get _mobileIndex {
    final idx = _mobileDestinations.indexOf(_index);
    return idx == -1 ? 0 : idx;
  }
}
