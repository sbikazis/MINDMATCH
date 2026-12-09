import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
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
    final s = AppStrings.of(context);
    final labels = [s.t('navHome'), s.t('navDiscover'), s.t('navActivity'), s.t('navProfile')];
    final icons = [Icons.home_rounded, Icons.explore_rounded, Icons.auto_awesome_motion_rounded, Icons.person_rounded];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MindMatchBannerAd(),
          SafeArea(
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 8),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xF21A1528),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: mindBorder),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.28), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Row(
            children: List.generate(labels.length, (index) {
              final selected = _index == index;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: labels[index],
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => setState(() => _index = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: selected ? mindPurple.withOpacity(.18) : Colors.transparent,
                        borderRadius: BorderRadius.circular(17),
                        border: selected ? Border.all(color: mindLilac.withOpacity(.18)) : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: selected ? 1.08 : 1,
                            duration: const Duration(milliseconds: 220),
                            child: Icon(icons[index], size: 22, color: selected ? mindLilac : mindMuted),
                          ),
                          const SizedBox(height: 5),
                          Text(labels[index], maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                              color: selected ? Colors.white : mindMuted)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
        ],
      ),
    );
  }
}
