import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/discover/presentation/pages/discover_screen.dart';
import 'package:mindmatch/features/history/presentation/pages/history_screen.dart';
import 'package:mindmatch/features/home/presentation/pages/home_screen.dart';
import 'package:mindmatch/features/profile/presentation/pages/profile_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class MindMatchShell extends StatefulWidget {
  const MindMatchShell({super.key});

  @override
  State<MindMatchShell> createState() => _MindMatchShellState();
}

class _MindMatchShellState extends State<MindMatchShell> {
  int _index = 0;

  late final List<Widget> _pages = const [
    HomeScreen(),
    DiscoverScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      backgroundColor: mindBackground,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: NavigationBar(
              height: 68,
              selectedIndex: _index,
              onDestinationSelected: (index) => setState(() => _index = index),
              backgroundColor: mindSurface,
              indicatorColor: mindPurple.withOpacity(.18),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: strings.t('navHome'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore_rounded),
                  label: strings.t('navDiscover'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history_rounded),
                  selectedIcon: const Icon(Icons.auto_awesome_motion_rounded),
                  label: strings.t('navActivity'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: strings.t('navProfile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
