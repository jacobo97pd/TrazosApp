import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import 'trazo_vivo.dart';

/// `true` si el sistema pide menos movimiento.
bool sinMovimiento(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Vértices del cerco de la marca, normalizados a 0..1.
const _vertices = [
  Offset(0.53, 0.08),
  Offset(0.90, 0.36),
  Offset(0.86, 0.75),
  Offset(0.56, 0.92),
  Offset(0.10, 0.54),
  Offset(0.18, 0.23),
];

/// La firma de Trazos: una línea roja con nodos que se dibuja y se cierra.
/// [progreso] va de 0 (solo el punto de salida) a 1 (cerco cerrado y relleno).
class TrazoLoop extends StatelessWidget {
  const TrazoLoop({
    super.key,
    required this.progreso,
    this.size = 96,
    this.grosor,
    this.child,
  });

  final double progreso;
  final double size;
  final double? grosor;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _PintorLoop(
            progreso.clamp(0.0, 1.0),
            grosor ?? math.max(2.5, size * 0.042),
          ),
          child: child == null ? null : Center(child: child),
        ),
      );
}

class _PintorLoop extends CustomPainter {
  const _PintorLoop(this.t, this.grosor);
  final double t;
  final double grosor;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [
      for (final v in _vertices) Offset(v.dx * size.width, v.dy * size.height),
    ];
    final camino = Path()..addPolygon(pts, true);
    final metrica = camino.computeMetrics().first;
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Lo que falta por recorrer, en puntos.
    if (t < 1) {
      final resto = linea..color = AppColors.zoneFree;
      const paso = 9.0;
      for (var d = metrica.length * t; d < metrica.length; d += paso) {
        final p = metrica.getTangentForOffset(d)!.position;
        canvas.drawCircle(p, grosor * 0.32, Paint()..color = resto.color);
      }
    } else {
      canvas.drawPath(
          camino, Paint()..color = AppColors.trazo.withValues(alpha: 0.22));
    }

    final hecho = metrica.length * t;
    if (t >= 1) {
      canvas.drawPath(camino, linea..color = AppColors.trazo);
    } else if (t > 0) {
      canvas.drawPath(
          metrica.extractPath(0, hecho), linea..color = AppColors.trazo);
    }

    // Nodos ya alcanzados; el de salida siempre está.
    final nodo = Paint()..color = AppColors.trazo;
    final centro = Paint()..color = AppColors.textPrimary;
    var recorrido = 0.0;
    for (var i = 0; i < pts.length; i++) {
      if (i > 0) recorrido += (pts[i] - pts[i - 1]).distance;
      if (recorrido > hecho + 0.5) break;
      canvas.drawCircle(pts[i], grosor * 1.25, nodo);
      canvas.drawCircle(pts[i], grosor * 0.55, centro);
    }
    // Punta del trazo.
    if (t > 0 && t < 1) {
      final p = metrica.getTangentForOffset(hecho)!.position;
      canvas.drawCircle(p, grosor * 1.5, centro);
      canvas.drawCircle(p, grosor * 0.8, nodo);
    }
  }

  @override
  bool shouldRepaint(_PintorLoop old) => old.t != t || old.grosor != grosor;
}

/// Dibuja el cerco de 0 a 1 una vez. Con movimiento reducido sale ya cerrado.
class TrazoQueSeCierra extends StatelessWidget {
  const TrazoQueSeCierra({
    super.key,
    this.size = 96,
    this.duracion = const Duration(milliseconds: 1100),
    this.alCerrar,
  });

  final double size;
  final Duration duracion;
  final VoidCallback? alCerrar;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: sinMovimiento(context) ? 1 : 0, end: 1),
        duration: sinMovimiento(context) ? Duration.zero : duracion,
        curve: Curves.easeInOutCubic,
        onEnd: alCerrar,
        builder: (_, t, __) => TrazoLoop(progreso: t, size: size),
      );
}

/// Espera: el cerco se dibuja en bucle. Con movimiento reducido queda quieto.
class TrazoCargando extends StatefulWidget {
  const TrazoCargando({super.key, this.size = 56, this.etiqueta});
  final double size;
  final String? etiqueta;

  @override
  State<TrazoCargando> createState() => _TrazoCargandoState();
}

class _TrazoCargandoState extends State<TrazoCargando>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (sinMovimiento(context)) {
      _c
        ..stop()
        ..value = 0.7;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Semantics(
          label: widget.etiqueta ??
              MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (_, __) => TrazoLoop(
                  progreso: Curves.easeInOut.transform(_c.value),
                  size: widget.size,
                ),
              ),
              if (widget.etiqueta != null) ...[
                const SizedBox(height: 12),
                Text(widget.etiqueta!,
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      );
}

/// Espera pequeña, para botones y filas: un tramo que recorre el cerco.
class TrazoGiro extends StatefulWidget {
  const TrazoGiro({super.key, this.size = 20, this.color});
  final double size;
  final Color? color;

  @override
  State<TrazoGiro> createState() => _TrazoGiroState();
}

class _TrazoGiroState extends State<TrazoGiro>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (sinMovimiento(context)) {
      _c
        ..stop()
        ..value = 0.7;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: CustomPaint(
              painter: _PintorGiro(_c, widget.color ?? AppColors.trazo)),
        ),
      );
}

class _PintorGiro extends CustomPainter {
  _PintorGiro(this.t, this.color) : super(repaint: t);
  final Animation<double> t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final m = (Path()
          ..addPolygon([
            for (final v in _vertices)
              Offset(v.dx * size.width, v.dy * size.height),
          ], true))
        .computeMetrics()
        .first;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, size.width * 0.09)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        m.extractPath(0, m.length), p..color = color.withValues(alpha: 0.24));
    final a = t.value * m.length, b = a + m.length * 0.36;
    p.color = color;
    canvas.drawPath(m.extractPath(a, math.min(b, m.length)), p);
    if (b > m.length) canvas.drawPath(m.extractPath(0, b - m.length), p);
  }

  @override
  bool shouldRepaint(_PintorGiro o) => o.color != color;
}

/// Barra de progreso: línea con nodo en la punta.
class TrazoBarra extends StatelessWidget {
  const TrazoBarra({
    super.key,
    required this.valor,
    this.alto = 5,
    this.color = AppColors.trazo,
    this.etiqueta,
  });

  final double valor;
  final double alto;
  final Color color;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) => Semantics(
        label: etiqueta,
        value: '${(valor.clamp(0.0, 1.0) * 100).round()} %',
        child: SizedBox(
          height: alto * 2.8,
          width: double.infinity,
          // Al aparecer se recorre desde cero.
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: valor.clamp(0.0, 1.0)),
            duration: Duration(milliseconds: sinMovimiento(context) ? 0 : 800),
            curve: Curves.easeInOutCubic,
            builder: (_, v, __) =>
                CustomPaint(painter: _PintorBarra(v, alto, color)),
          ),
        ),
      );
}

class _PintorBarra extends CustomPainter {
  const _PintorBarra(this.v, this.alto, this.color);
  final double v;
  final double alto;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2, r = alto * 1.35;
    final x0 = r, x1 = size.width - r;
    final x = ui.lerpDouble(x0, x1, v)!;
    final p = Paint()
      ..strokeWidth = alto
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(x0, y), Offset(x1, y), p..color = const Color(0xFF3A3A3F));
    if (v > 0) canvas.drawLine(Offset(x0, y), Offset(x, y), p..color = color);
    canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
    canvas.drawCircle(
        Offset(x, y), r * 0.45, Paint()..color = AppColors.textPrimary);
  }

  @override
  bool shouldRepaint(_PintorBarra o) =>
      o.v != v || o.alto != alto || o.color != color;
}

/// Título de sección, con acción opcional a la derecha.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(texto, style: AppTextStyles.headlineMedium),
              ),
            ),
            if (accion != null) accion!,
          ],
        ),
      );
}

/// Superficie plana. Es un [Material], así que admite ListTile y tinta dentro.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.surface,
    this.onTap,
    this.borde,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final Color? borde;

  @override
  Widget build(BuildContext context) {
    final contenido = Padding(padding: padding, child: child);
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: borde == null
            ? BorderSide.none
            : BorderSide(color: borde!, width: 1.5),
      ),
      child:
          onTap == null ? contenido : InkWell(onTap: onTap, child: contenido),
    );
  }
}

/// Render de la app (carpeta assets/renders), sin nombre no aporta semántica.
class RenderTrazos extends StatelessWidget {
  const RenderTrazos(this.nombre, {super.key, this.ancho, this.alto});
  final String nombre;
  final double? ancho;
  final double? alto;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/renders/$nombre.webp',
        width: ancho,
        height: alto,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
}

/// Maqueta de una conquista sin foto: crece con los kilómetros corridos.
String renderDeZona(double metros) => switch (metros) {
      < 5000 => 'zona_1',
      < 8000 => 'zona_2',
      < 15000 => 'zona_3',
      _ => 'zona_4',
    };

/// Estado vacío o de error con maqueta, explicación y salida. Cada sección
/// tiene su pieza; sin indicarla sale el trazo roto, que es el de los errores.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.titulo,
    this.detalle,
    this.render = 'corte',
    this.accion,
    this.compacto = false,
  });

  final String titulo;
  final String? detalle;
  final String render;
  final Widget? accion;
  final bool compacto;

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.symmetric(horizontal: 28, vertical: compacto ? 12 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Aterriza(child: RenderTrazos(render, alto: compacto ? 110 : 160)),
            const SizedBox(height: 14),
            Text(titulo,
                style: AppTextStyles.headlineLarge,
                textAlign: TextAlign.center),
            if (detalle != null) ...[
              const SizedBox(height: 6),
              Text(detalle!,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
            ],
            if (accion != null) ...[const SizedBox(height: 18), accion!],
          ],
        ),
      );
}

/// [EstadoVacio] centrado que se puede desplazar si no cabe (texto grande).
class EstadoVacioCentrado extends StatelessWidget {
  const EstadoVacioCentrado({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding:
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          child: child,
        ),
      );
}

/// Dato con cifra grande y etiqueta debajo. Encoge la cifra antes que cortarla.
class Dato extends StatelessWidget {
  const Dato({
    super.key,
    required this.valor,
    required this.etiqueta,
    this.tamano = 34,
    this.color = AppColors.textPrimary,
    this.alineacion = CrossAxisAlignment.start,
  });

  final String valor;
  final String etiqueta;
  final double tamano;
  final Color color;
  final CrossAxisAlignment alineacion;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(
          crossAxisAlignment: alineacion,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(valor,
                  maxLines: 1,
                  style: AppTextStyles.cifra(tamano, color: color)),
            ),
            const SizedBox(height: 3),
            Text(etiqueta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.statLabel),
          ],
        ),
      );
}

/// Avatar con foto o iniciales; el anillo solo se pinta si se pide.
class AvatarTrazos extends StatelessWidget {
  const AvatarTrazos({
    super.key,
    required this.nombre,
    this.foto,
    this.size = 44,
    this.anillo,
  });

  final String nombre;
  final String? foto;
  final double size;
  final Color? anillo;

  @override
  Widget build(BuildContext context) {
    final palabras =
        nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final iniciales =
        palabras.take(2).map((p) => p.characters.first.toUpperCase()).join();
    final reserva = Center(
      child: Text(iniciales.isEmpty ? '?' : iniciales,
          textScaler: TextScaler.noScaling,
          style: AppTextStyles.cifra(size * 0.4)),
    );
    final url = foto?.trim() ?? '';
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(anillo == null ? 0 : math.max(2, size * 0.045)),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: anillo ?? AppColors.surfaceAlt,
        ),
        child: ClipOval(
          child: ColoredBox(
            color: const Color(0xFF2B2B2F),
            child: url.isEmpty
                ? reserva
                : Image.network(url,
                    fit: BoxFit.cover,
                    // En web usa un <img> HTML si el fetch con CORS falla.
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (_, __, ___) => reserva),
          ),
        ),
      ),
    );
  }
}

/// Selector de vistas: texto grande con la línea roja bajo el activo.
class PestanasTrazo extends StatelessWidget {
  const PestanasTrazo({
    super.key,
    required this.textos,
    required this.activa,
    required this.onCambio,
  });

  final List<String> textos;
  final int activa;
  final ValueChanged<int> onCambio;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Stack(children: [
          Row(
            children: [
              for (final (i, t) in textos.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == activa,
                    child: InkWell(
                      onTap: i == activa
                          ? null
                          : () {
                              Haptica.seleccion();
                              onCambio(i);
                            },
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(t,
                              style: AppTextStyles.titleLarge.copyWith(
                                  color: i == activa
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Positioned.fill(
            child: MarcaViajera(
              actual: activa,
              total: textos.length,
              medio: null,
              nodosEnExtremos: true,
            ),
          ),
        ]),
      );
}
