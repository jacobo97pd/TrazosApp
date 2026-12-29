import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';
import 'trazo.dart';

/// La protagonista de la entrada (arranque, bienvenida y acceso): la misma
/// manzana en todas las pantallas, con el trazo que se va cerrando alrededor.
///
/// Lo que pasa se cuenta con el trazo, no con texto: avanza con lo que se lleva
/// hecho ([progreso]), da vueltas mientras se espera ([esperando]) y retrocede
/// cuando algo falla ([fallos]). El reloj se para al llegar; con movimiento
/// reducido salta directamente al final.
class ManzanaTrazo extends StatefulWidget {
  const ManzanaTrazo({
    super.key,
    required this.progreso,
    this.desde,
    this.esperando = false,
    this.fallos = 0,
    this.alto = 180,
  });

  /// 0 (solo el nodo de salida) a 1 (cerco cerrado).
  final double progreso;

  /// Punto de partida al aparecer; sin él sale ya en [progreso].
  final double? desde;
  final bool esperando;

  /// Al subir, el trazo retrocede un instante y vuelve.
  final int fallos;
  final double alto;

  @override
  State<ManzanaTrazo> createState() => _ManzanaTrazoState();
}

class _ManzanaTrazoState extends State<ManzanaTrazo>
    with SingleTickerProviderStateMixin {
  static const _porSegundo = 0.95;
  static const _estela = 0.34;

  late final Ticker _reloj = createTicker(_tic);
  late double _t = widget.desde ?? widget.progreso;
  Duration _antes = Duration.zero;
  double _tropiezo = 0;
  double _vuelta = 0;
  bool _quieto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quieto = sinMovimiento(context);
    _despertar();
  }

  @override
  void didUpdateWidget(ManzanaTrazo old) {
    super.didUpdateWidget(old);
    if (widget.fallos > old.fallos) _tropiezo = 1;
    if (widget.esperando && !old.esperando) _vuelta = _t;
    _despertar();
  }

  bool get _pendiente =>
      _t != widget.progreso || _tropiezo > 0 || widget.esperando;

  void _despertar() {
    if (_quieto) {
      _reloj.stop();
      _t = widget.progreso;
      _tropiezo = 0;
    } else if (_pendiente && !_reloj.isActive) {
      _antes = Duration.zero;
      _reloj.start();
    }
  }

  void _tic(Duration ahora) {
    final dt = ((ahora - _antes).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _antes = ahora;
    setState(() {
      // Ritmo constante y frenada al final.
      final falta = widget.progreso - _t;
      final paso = math.min(falta.abs() * 6, _porSegundo) * dt;
      _t = falta.abs() < 0.004
          ? widget.progreso
          : _t + paso * (falta < 0 ? -1 : 1);
      _tropiezo = math.max(0, _tropiezo - dt / 0.55);
      if (widget.esperando) _vuelta = (_vuelta + dt * 0.6) % 1;
    });
    if (!_pendiente) _reloj.stop();
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salto = math.sin(_tropiezo * math.pi);
    final t = _t * (1 - 0.55 * salto);
    final gira = widget.esperando && !_quieto;
    final roja = RenderTrazos('manzana', alto: widget.alto);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Transform.translate(
          offset: Offset(math.sin(_tropiezo * math.pi * 5) * 6 * _tropiezo, 0),
          child: SizedBox(
            height: widget.alto,
            width: widget.alto * _Tramo.proporcion,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RenderTrazos('solar', alto: widget.alto),
                if (!gira && t >= 1)
                  roja
                else
                  // Mismo encuadre con el cerco rojo: se descubre siguiendo la
                  // ruta, y los edificios lo tapan donde toca.
                  ClipPath(
                    clipper: gira
                        ? _Tramo(_vuelta - _estela, _vuelta)
                        : _Tramo(0, t),
                    child: roja,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Franja que sigue el cerco del render entre dos puntos del recorrido.
class _Tramo extends CustomClipper<Path> {
  const _Tramo(this.a, this.b);
  final double a;
  final double b;

  static const proporcion = 909 / 657;

  /// Nodos del cerco en el render, de 0 a 1 (salen de `escenas.py`).
  static const _nodos = [
    Offset(0.0775, 0.3642),
    Offset(0.1063, 0.6540),
    Offset(0.3944, 0.8546),
    Offset(0.7329, 0.7487),
    Offset(0.9130, 0.4311),
    Offset(0.5745, 0.1580),
  ];

  @override
  Path getClip(Size size) {
    final pts = [
      for (final n in _nodos) Offset(n.dx * size.width, n.dy * size.height),
    ];
    final ruta = (Path()..addPolygon(pts, true)).computeMetrics().first;
    final total = ruta.length, r = size.width * 0.032;
    final franja = Path();
    void punto(double d) => franja.addOval(Rect.fromCircle(
        center: ruta.getTangentForOffset(d % total)!.position, radius: r));

    final ini = a * total, fin = b * total;
    final paso = r * 0.5;
    for (var d = ini; d < fin; d += paso) {
      punto(d);
    }
    punto(fin >= total ? total - 0.01 : fin);
    return franja;
  }

  @override
  bool shouldReclip(_Tramo old) => old.a != a || old.b != b;
}

/// Hoja de la entrada: pegada abajo, con las esquinas en chaflán de la marca.
class HojaTrazo extends StatelessWidget {
  const HojaTrazo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              24, 18, 24, 16 + MediaQuery.paddingOf(context).bottom),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        ),
      );
}

/// Pantalla de crear algo: la manzana arriba, que avanza con lo que se rellena,
/// y el formulario en la hoja.
class EscenaConHoja extends StatelessWidget {
  const EscenaConHoja({super.key, required this.escena, required this.hoja});
  final Widget escena;
  final Widget hoja;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox.shrink(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: escena,
                ),
                HojaTrazo(child: hoja),
              ],
            ),
          ),
        ),
      );
}
