import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import 'trazo.dart';

/// Medidor con el cerco: al aparecer se recorre desde cero hasta [progreso], y
/// si el valor cambia avanza desde donde estaba.
class TrazoMedidor extends StatelessWidget {
  const TrazoMedidor({
    super.key,
    required this.progreso,
    this.size = 96,
    this.child,
  });

  final double progreso;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progreso.clamp(0.0, 1.0)),
        duration: Duration(milliseconds: sinMovimiento(context) ? 0 : 900),
        curve: Curves.easeInOutCubic,
        builder: (_, t, hijo) =>
            TrazoLoop(progreso: t, size: size, child: hijo),
        child: child,
      );
}

/// Tirar para refrescar dibujando el cerco con el dedo: al cerrarlo se suelta y
/// da vueltas hasta que llegan los datos.
class TrazoRefresco extends StatefulWidget {
  const TrazoRefresco({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<TrazoRefresco> createState() => _TrazoRefrescoState();
}

class _TrazoRefrescoState extends State<TrazoRefresco> {
  double _tirado = 0;
  bool _listo = false;
  bool _cargando = false;

  // [RefreshIndicator] decide cuándo refrescar: hace falta tirar un sexto del
  // alto visible. Aquí solo se mide lo mismo para dibujarlo.
  bool _medir(ScrollNotification n) {
    if (n.depth != 0 || _cargando) return false;
    final m = n.metrics;
    var tirado = _tirado;
    if (n is OverscrollNotification && n.dragDetails != null) {
      tirado -= n.overscroll;
    } else if (n is ScrollUpdateNotification) {
      if (m.pixels < m.minScrollExtent) {
        tirado = n.dragDetails == null ? 0 : m.minScrollExtent - m.pixels;
      } else if (tirado > 0) {
        tirado -= n.scrollDelta ?? 0;
      }
    } else if (n is ScrollEndNotification) {
      tirado = 0;
    }
    final p = (tirado / (m.viewportDimension / 6)).clamp(0.0, 1.0) *
        (m.viewportDimension / 6);
    if (p != _tirado) {
      setState(() {
        _tirado = p;
        _alto = m.viewportDimension / 6;
      });
    }
    return false;
  }

  double _alto = 100;

  void _estado(RefreshIndicatorStatus? s) {
    final listo = s == RefreshIndicatorStatus.armed;
    final cargando =
        s == RefreshIndicatorStatus.snap || s == RefreshIndicatorStatus.refresh;
    if (listo && !_listo) Haptica.toque();
    if (listo != _listo || cargando != _cargando || s == null) {
      setState(() {
        _listo = listo;
        _cargando = cargando;
        if (s == null || cargando) _tirado = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _listo || _cargando ? 1.0 : _tirado / _alto;
    // Recogido queda por encima del borde: sin recortar taparía la cabecera.
    return ClipRect(
        child: Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _medir,
          child: RefreshIndicator.noSpinner(
            onRefresh: widget.onRefresh,
            onStatusChange: _estado,
            child: widget.child,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedSlide(
              // Sigue al dedo; solo al soltar se anima.
              duration: Duration(
                  milliseconds:
                      sinMovimiento(context) || _tirado > 0 ? 0 : 220),
              curve: Curves.easeOutCubic,
              offset: Offset(0, p <= 0 ? -1.1 : -1.1 + 1.25 * math.min(1, p)),
              child: Center(
                child: Container(
                  key: const Key('trazo-refresco'),
                  padding: const EdgeInsets.all(9),
                  decoration: const ShapeDecoration(
                    color: AppColors.surfaceAlt,
                    shape: BeveledRectangleBorder(
                      side: BorderSide(color: Color(0xFF45433F)),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  child: _cargando
                      ? const TrazoGiro(size: 34)
                      : TrazoLoop(progreso: p, size: 34),
                ),
              ),
            ),
          ),
        ),
      ],
    ));
  }
}

/// Al activarse (me gusta, aplauso), el cerco se cierra alrededor del icono y
/// este da un golpe. Solo al pasar a activo, no al pintar la lista.
class TrazoLatido extends StatefulWidget {
  const TrazoLatido({super.key, required this.activo, required this.child});
  final bool activo;
  final Widget child;

  @override
  State<TrazoLatido> createState() => _TrazoLatidoState();
}

class _TrazoLatidoState extends State<TrazoLatido>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 640), value: 1);

  @override
  void didUpdateWidget(TrazoLatido old) {
    super.didUpdateWidget(old);
    if (widget.activo && !old.activo) {
      Haptica.toque();
      if (!sinMovimiento(context)) _c.forward(from: 0);
    } else if (!widget.activo) {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, hijo) {
          final v = _c.value;
          final cierre = Curves.easeOutCubic.transform(math.min(1, v / 0.55));
          final golpe = math.sin(math.min(1, v / 0.7) * math.pi);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (v < 1)
                Positioned(
                  left: -11,
                  right: -11,
                  top: -11,
                  bottom: -11,
                  child: Opacity(
                    opacity: 1 - Curves.easeIn.transform(v),
                    child: FittedBox(
                      child: TrazoLoop(progreso: cierre, size: 41),
                    ),
                  ),
                ),
              Transform.scale(scale: 1 + 0.28 * golpe, child: hijo),
            ],
          );
        },
      );
}

/// Entrada de una maqueta: cae y se posa, una sola vez.
class Aterriza extends StatelessWidget {
  const Aterriza({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: sinMovimiento(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeOutBack,
        child: child,
        builder: (_, t, hijo) => Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, -22 * (1 - t)),
            child: hijo,
          ),
        ),
      );
}

/// Marca que viaja entre [total] huecos iguales: se estira al salir y se recoge
/// al llegar, como quien traza una línea de un nodo a otro.
class MarcaViajera extends StatelessWidget {
  const MarcaViajera({
    super.key,
    required this.actual,
    required this.total,
    required this.medio,
    this.nodosEnExtremos = false,
  });

  final int actual;
  final int total;

  /// Mitad del ancho de la línea en reposo; `null` ocupa todo el hueco.
  final double? medio;
  final bool nodosEnExtremos;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: actual.toDouble()),
          duration: Duration(milliseconds: sinMovimiento(context) ? 0 : 320),
          curve: Curves.easeInOutCubic,
          builder: (_, x, __) => CustomPaint(
            size: Size.infinite,
            painter: _PintorMarca(x, actual, total, medio, nodosEnExtremos),
          ),
        ),
      );
}

class _PintorMarca extends CustomPainter {
  const _PintorMarca(
      this.x, this.actual, this.total, this.medio, this.extremos);
  final double x;
  final int actual;
  final int total;
  final double? medio;
  final bool extremos;

  @override
  void paint(Canvas canvas, Size size) {
    final hueco = size.width / total;
    final m = medio ?? hueco / 2 - 3;
    final c = hueco * (x + 0.5);
    // Lo que falta por recorrer estira la línea hacia el destino.
    final tiron = (actual - x) * hueco * 0.45;
    final a = c - m + math.min(0, tiron), b = c + m + math.max(0, tiron);
    final y = extremos ? size.height - 4 : 1.5;
    final p = Paint()
      ..color = AppColors.trazo
      ..strokeWidth = 3;
    canvas.drawLine(Offset(a, y), Offset(b, y), p);
    if (extremos) {
      canvas
        ..drawCircle(Offset(a, y), 3.5, p)
        ..drawCircle(Offset(b, y), 3.5, p);
    } else {
      canvas.drawCircle(Offset(c, y + 1), 4, p);
    }
  }

  @override
  bool shouldRepaint(_PintorMarca o) =>
      o.x != x || o.actual != actual || o.total != total;
}
