import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../core/constants.dart';
import '../core/router.dart';
import '../core/haptics.dart';
import '../l10n/app_localizations.dart';
import '../widgets/entrada.dart';
import '../widgets/trazo.dart';

class _OnboardPage {
  const _OnboardPage({
    required this.render,
    required this.title,
    required this.subtitle,
  });
  final String render;
  final String title;
  final String subtitle;
}

List<_OnboardPage> _pages(AppLocalizations l) => [
      _OnboardPage(
        render: 'manzana',
        title: l.onboardingConquerZonesTitle,
        subtitle: l.onboardingConquerZonesSubtitle,
      ),
      _OnboardPage(
        render: 'club',
        title: l.onboardingCreateClubTitle,
        subtitle: l.onboardingCreateClubSubtitle,
      ),
      _OnboardPage(
        render: 'defensa',
        title: l.onboardingDefendTerritoryTitle,
        subtitle: l.onboardingDefendTerritorySubtitle,
      ),
    ];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _current = 0;

  void _ir(int pagina) {
    Haptica.seleccion();
    if (sinMovimiento(context)) {
      _controller.jumpToPage(pagina);
    } else {
      _controller.animateToPage(pagina,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic);
    }
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingDone, true);
    if (!mounted) return;
    context.go(AppRoutes.auth);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = _pages(l);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, c) => Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    SizedBox(
                      height: 52,
                      child: Row(
                        children: [
                          // Atrás: disponible a partir del paso 2.
                          if (_current > 0)
                            IconButton(
                              onPressed: () => _ir(_current - 1),
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              icon: const Icon(Icons.arrow_back_rounded),
                              color: AppColors.textSecondary,
                            ),
                          const Spacer(),
                          // En el último paso no hay nada que saltar.
                          if (_current != pages.length - 1)
                            TextButton(onPressed: _finish, child: Text(l.skip)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: pages.length,
                        onPageChanged: (i) => setState(() => _current = i),
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.all(20),
                          child: LayoutBuilder(
                            builder: (_, e) {
                              final alto = math
                                  .min(e.maxHeight,
                                      math.min(290, e.maxWidth * 0.72))
                                  .toDouble();
                              return Center(
                                // La primera manzana se conquista a la vista.
                                child: i == 0
                                    ? ManzanaTrazo(
                                        desde: 0, progreso: 1, alto: alto)
                                    : RenderTrazos(pages[i].render, alto: alto),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: c.maxHeight * 0.66),
              child: GestureDetector(
                // Deslizar sobre la hoja también cambia de página.
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  final a = _current +
                      (v < -200
                          ? 1
                          : v > 200
                              ? -1
                              : 0);
                  if (a != _current && a >= 0 && a < pages.length) _ir(a);
                },
                child: HojaTrazo(child: _texto(l, pages, c.maxHeight)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _texto(AppLocalizations l, List<_OnboardPage> pages, double alto) {
    final p = pages[_current];
    final ultima = _current == pages.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: AnimatedSwitcher(
              duration:
                  Duration(milliseconds: sinMovimiento(context) ? 0 : 260),
              layoutBuilder: (actual, previos) => Stack(
                alignment: Alignment.topLeft,
                children: [...previos, if (actual != null) actual],
              ),
              child: SizedBox(
                key: ValueKey(_current),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(p.title,
                        style: AppTextStyles.displayLarge
                            .copyWith(fontSize: alto < 700 ? 34 : 46)),
                    const SizedBox(height: 10),
                    Text(p.subtitle,
                        style: AppTextStyles.bodyLarge
                            .copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        // El trazo avanza un nodo por página.
        _LineaPaginas(actual: _current, total: pages.length),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: ultima
              ? conToque(_finish, Haptica.accion)
              : () => _ir(_current + 1),
          child: Text(ultima ? l.startRunning : l.next),
        ),
      ],
    );
  }
}

class _LineaPaginas extends StatelessWidget {
  const _LineaPaginas({required this.actual, required this.total});
  final int actual;
  final int total;

  @override
  Widget build(BuildContext context) => Semantics(
        value: '${actual + 1} / $total',
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: actual / (total - 1)),
          duration: Duration(milliseconds: sinMovimiento(context) ? 0 : 380),
          curve: Curves.easeInOutCubic,
          builder: (_, v, __) => CustomPaint(
            size: const Size(double.infinity, 14),
            painter: _PintorPaginas(v, total),
          ),
        ),
      );
}

class _PintorPaginas extends CustomPainter {
  const _PintorPaginas(this.v, this.total);
  final double v;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 6.0;
    final y = size.height / 2, largo = size.width - 2 * r;
    final p = Paint()..strokeWidth = 3;
    canvas.drawLine(Offset(r, y), Offset(size.width - r, y),
        p..color = const Color(0xFF3A3A3F));
    canvas.drawLine(
        Offset(r, y), Offset(r + largo * v, y), p..color = AppColors.trazo);
    for (var i = 0; i < total; i++) {
      final f = i / (total - 1);
      canvas.drawCircle(
          Offset(r + largo * f, y),
          r,
          Paint()
            ..color =
                f <= v + 0.01 ? AppColors.trazo : const Color(0xFF3A3A3F));
    }
  }

  @override
  bool shouldRepaint(_PintorPaginas old) => old.v != v;
}
