import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../core/constants.dart';
import '../core/router.dart';
import '../core/haptics.dart';
import '../l10n/app_localizations.dart';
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
      body: SafeArea(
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
                      tooltip:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.textSecondary,
                    ),
                  const Spacer(),
                  // Saltar: se oculta en el último paso (no hay nada que saltar).
                  if (_current != pages.length - 1)
                    TextButton(
                      onPressed: _finish,
                      child: Text(l.skip),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (_, i) => _OnboardPageView(page: pages[i]),
              ),
            ),
            // El trazo avanza un nodo por página.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: _LineaPaginas(actual: _current, total: pages.length),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: _current == pages.length - 1
                  ? ElevatedButton(
                      onPressed: conToque(_finish, Haptica.accion),
                      child: Text(l.startRunning),
                    )
                  : ElevatedButton(
                      onPressed: () => _ir(_current + 1),
                      child: Text(l.next),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPageView extends StatelessWidget {
  const _OnboardPageView({required this.page});
  final _OnboardPage page;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: RenderTrazos(page.render,
                      alto: (c.maxHeight * 0.5).clamp(130, 320)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(page.title,
                        style: AppTextStyles.displayLarge
                            .copyWith(fontSize: c.maxHeight < 440 ? 34 : 46)),
                    const SizedBox(height: 12),
                    Text(
                      page.subtitle,
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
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
