import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/widgets/responsive.dart';

/// Bottom navigation (phones) or navigation rail (tablets) around the four
/// tab branches: Home, Wudu, Salah, Prayer Times.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelect(int index) => navigationShell.goBranch(
    index,
    // Tapping the active tab returns to its root.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<(IconData, IconData, String)> items =
        <(IconData, IconData, String)>[
          (Icons.home_outlined, Icons.home, l.navHome),
          (Icons.water_drop_outlined, Icons.water_drop, l.navWudu),
          (Icons.mosque_outlined, Icons.mosque, l.navSalah),
          (Icons.wb_twilight_outlined, Icons.wb_twilight, l.navTimes),
        ];
    final bool rail = windowSizeOf(context) == WindowSize.expanded;
    final int current = navigationShell.currentIndex;

    // Android back on a non-Home tab root returns to Home before exiting.
    return PopScope(
      canPop: current == 0,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _onSelect(0);
      },
      child: rail
          ? Scaffold(
              body: SafeArea(
                bottom: false,
                right: false,
                left: false,
                child: Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: current,
                      onDestinationSelected: _onSelect,
                      labelType: NavigationRailLabelType.all,
                      destinations: <NavigationRailDestination>[
                        for (final (
                              IconData icon,
                              IconData selected,
                              String label,
                            )
                            in items)
                          NavigationRailDestination(
                            icon: Icon(icon),
                            selectedIcon: Icon(selected),
                            label: Text(label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: navigationShell),
                  ],
                ),
              ),
            )
          : Scaffold(
              body: navigationShell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: current,
                onDestinationSelected: _onSelect,
                destinations: <NavigationDestination>[
                  for (final (IconData icon, IconData selected, String label)
                      in items)
                    NavigationDestination(
                      icon: Icon(icon),
                      selectedIcon: Icon(selected),
                      label: label,
                    ),
                ],
              ),
            ),
    );
  }
}
