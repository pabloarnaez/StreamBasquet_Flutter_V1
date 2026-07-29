import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  static const _destinations = <_ShellDestination>[
    _ShellDestination(
      label: 'Inicio',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      route: AppRoutes.inicio,
    ),
    _ShellDestination(
      label: 'Clubes',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups,
      route: AppRoutes.clubes,
    ),
    _ShellDestination(
      label: 'Equipos',
      icon: Icons.people_alt_outlined,
      activeIcon: Icons.people_alt,
      route: AppRoutes.equipos,
    ),
    _ShellDestination(
      label: 'Jugadores',
      icon: Icons.people_outlined,
      activeIcon: Icons.people,
      route: AppRoutes.players,
    ),
    _ShellDestination(
      label: 'Partidos',
      icon: Icons.event_outlined,
      activeIcon: Icons.event,
      route: AppRoutes.partidos,
    ),
    _ShellDestination(
      label: 'Temporadas',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
      route: AppRoutes.seasons,
    ),
    _ShellDestination(
      label: 'En Vivo',
      icon: Icons.live_tv_outlined,
      activeIcon: Icons.live_tv,
      route: AppRoutes.enVivo,
    ),
    _ShellDestination(
      label: 'Perfil',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      route: AppRoutes.perfil,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        backgroundColor: Colors.white,
        elevation: 3,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations:
            _destinations
                .map(
                  (d) => NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.activeIcon, color: AppColors.primary),
                    label: d.label,
                  ),
                )
                .toList(),
      ),
    );
  }
}

class _ShellDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}
