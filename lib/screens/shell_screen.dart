import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    (
      icon: Icons.map_outlined,
      activeIcon: Icons.map_rounded,
      path: AppRoutes.map
    ),
    (
      icon: Icons.dynamic_feed_outlined,
      activeIcon: Icons.dynamic_feed_rounded,
      path: AppRoutes.board
    ),
    (
      icon: Icons.leaderboard_outlined,
      activeIcon: Icons.leaderboard_rounded,
      path: AppRoutes.ranking
    ),
    (
      icon: Icons.person_outline,
      activeIcon: Icons.person_rounded,
      path: AppRoutes.profile
    ),
    (
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
      path: AppRoutes.club
    ),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);
    // Botón atrás de Android: desde cualquier pestaña que no sea Mapa, volvemos
    // a Mapa (en vez de cerrar la app). Solo desde Mapa el atrás sale de la app.
    return PopScope(
      canPop: idx == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.map);
      },
      child: _buildScaffold(context, idx),
    );
  }

  Widget _buildScaffold(BuildContext context, int idx) {
    final l = AppLocalizations.of(context);
    final labels = [
      l.navMap,
      l.communityTitle,
      l.navRanking,
      l.navProfile,
      l.navClub,
    ];
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.accent.withValues(alpha: 0.18),
          selectedIndex: idx,
          onDestinationSelected: (i) => context.go(_tabs[i].path),
          destinations: _tabs.indexed
              .map((entry) => NavigationDestination(
                    icon: Icon(entry.$2.icon, color: AppColors.textSecondary),
                    selectedIcon:
                        Icon(entry.$2.activeIcon, color: AppColors.accent),
                    label: labels[entry.$1],
                  ))
              .toList(),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      ),
    );
  }
}
