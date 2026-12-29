import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../widgets/trazo.dart';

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
      icon: Icons.forum_outlined,
      activeIcon: Icons.forum_rounded,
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
      // La barra flota: el contenido pasa por debajo y cada pantalla deja su
      // hueco con MediaQuery.paddingOf(context).bottom.
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Material(
          color: AppColors.surfaceAlt,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF34343A)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              for (final (i, tab) in _tabs.indexed)
                Expanded(
                  child: _Pestana(
                    icono: i == idx ? tab.activeIcon : tab.icon,
                    texto: labels[i],
                    activa: i == idx,
                    onTap: () {
                      if (i != idx) Haptica.seleccion();
                      context.go(tab.path);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pestana extends StatelessWidget {
  const _Pestana({
    required this.icono,
    required this.texto,
    required this.activa,
    required this.onTap,
  });

  final IconData icono;
  final String texto;
  final bool activa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = activa ? AppColors.textPrimary : AppColors.textSecondary;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: activa,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Línea roja con nodo sobre la pestaña activa.
                AnimatedContainer(
                  duration:
                      Duration(milliseconds: sinMovimiento(context) ? 0 : 220),
                  curve: Curves.easeOutCubic,
                  width: activa ? 34 : 0,
                  height: 7,
                  child: activa
                      ? const CustomPaint(painter: _Marca())
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 5),
                Icon(icono,
                    size: 23,
                    color: activa ? AppColors.accent : AppColors.textSecondary),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 0, 3, 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      texto,
                      maxLines: 1,
                      // Cinco pestañas en 320 px: más escala las desigualaría.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.1),
                      style: AppTextStyles.labelMedium.copyWith(
                        color: color,
                        fontSize: 12.5,
                        height: 1.1,
                        fontVariations: [
                          const FontVariation('wdth', 82),
                          FontVariation('wght', activa ? 700 : 500),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Marca extends CustomPainter {
  const _Marca();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.trazo
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(0, 1.5), Offset(size.width, 1.5), p);
    canvas.drawCircle(Offset(size.width / 2, 2.5), 4, p);
  }

  @override
  bool shouldRepaint(_Marca oldDelegate) => false;
}
