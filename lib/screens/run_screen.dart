import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../core/constants.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../providers/run_provider.dart';
import '../providers/zones_provider.dart';
import 'create_post_sheet.dart';
import '../services/gps_service.dart';
import '../services/zone_capture_service.dart';
import '../widgets/adaptive_map.dart';
import '../widgets/avatar_marker.dart';
import '../widgets/camara_carrera.dart';
import '../widgets/location_disclosure.dart';
import '../widgets/trazo.dart';

class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  final _mapController = AdaptiveMapController();
  late final ConfettiController _confetti;
  late final AppLifecycleListener _ciclo;
  String? _estiloMapa;
  Uint8List? _nodoSalida;
  Uint8List? _corredor;
  Uint8List? _corredorConHaz;
  double? _rumbo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
        onResume: () => ref.read(gpsServiceProvider).reanimar());
    rootBundle.loadString('assets/map_style_dark.json').then((e) {
      if (mounted) setState(() => _estiloMapa = e);
    });
    buildNodeMarker().then((b) {
      if (mounted) setState(() => _nodoSalida = b);
    });
    buildRunnerMarker(haz: false).then((b) {
      if (mounted) setState(() => _corredor = b);
    });
    buildRunnerMarker(haz: true).then((b) {
      if (mounted) setState(() => _corredorConHaz = b);
    });
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Prominent Disclosure (Google Play): avisa del uso de ubicación en
      // segundo plano ANTES de pedir el permiso. Si lo rechaza, no corre.
      final accepted = await ensureLocationDisclosure(context);
      if (!mounted) return;
      if (!accepted) {
        context.go(AppRoutes.map);
        return;
      }
      final l = AppLocalizations.of(context);
      ref.read(runProvider.notifier).startRun(
            notificationTitle: l.runForegroundNotificationTitle,
            notificationText: l.runForegroundNotificationText,
          );
    });
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _confetti.dispose();
    _mapController.dispose();
    super.dispose();
  }

  static MapPoint _punto(LatLng p) => MapPoint(p.latitude, p.longitude);

  // Lo que tapan el marcador de arriba y el panel de abajo.
  EdgeInsets _tapado() {
    final seguro = MediaQuery.paddingOf(context);
    final bajo = MediaQuery.sizeOf(context).height < 700;
    return EdgeInsets.only(
      top: seguro.top + (bajo ? 160 : 215),
      bottom: seguro.bottom + 180,
    );
  }

  /// Corriendo, la cámara va detrás del corredor y gira con él. En pausa o con
  /// el cerco cerrado sube para enseñar el trazo entero.
  MapCamera _camara(RunState run) {
    final pos = run.currentPosition;
    if (pos == null) {
      return const MapCamera(target: MapPoint(40.4168, -3.7038), zoom: 16.5);
    }
    if ((run.isPaused || run.isPolygonClosed) && run.route.length > 1) {
      return camaraCenital([for (final p in run.route) _punto(p)],
          _tapado().deflateSize(MediaQuery.sizeOf(context)));
    }
    if (sinMovimiento(context)) {
      return MapCamera(target: _punto(pos), zoom: 16.5);
    }
    final rumbo = rumboCarrera([for (final p in run.route) _punto(p)]);
    if (rumbo != null) _rumbo = rumboEstable(_rumbo, rumbo);
    return camaraPersecucion(_punto(pos), _rumbo);
  }

  Future<void> _finish() async {
    await ref.read(runProvider.notifier).stopRun();
    if (!mounted) return;
    context.go(AppRoutes.map);
  }

  // Terminar con el cerco abierto pierde la zona: se pregunta antes.
  Future<void> _confirmarFin() async {
    final run = ref.read(runProvider);
    if (!run.isPolygonClosed && run.distanceMeters > 0) {
      final l = AppLocalizations.of(context);
      final terminar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.runFinishTitle),
          content: Text(l.runFinishBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style:
                  TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
              child: Text(l.finishRun),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.runKeepRunning),
            ),
          ],
        ),
      );
      if (terminar != true || !mounted) return;
    }
    Haptica.accion();
    await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final run = ref.watch(runProvider);
    final zones = ref.watch(zonePolygonsProvider);

    // Seguir al usuario en el mapa
    ref.listen(
        runProvider.select(
            (s) => (s.currentPosition, s.isPaused, s.isPolygonClosed)), (_, s) {
      if (s.$1 == null) return;
      _mapController.moveTo(_camara(ref.read(runProvider)),
          animate: !sinMovimiento(context));
    });

    // Confeti al capturar con éxito
    ref.listen(runProvider.select((s) => s.captureResult), (_, result) {
      if (result == null) return;
      if (result == ZoneCaptureResult.success) {
        Haptica.hito();
        if (!sinMovimiento(context)) _confetti.play();
      } else {
        Haptica.accion();
      }
    });
    ref.listen(runProvider.select((s) => s.isPolygonClosed), (_, cerrado) {
      if (cerrado) Haptica.hito();
    });

    final start = run.currentPosition;
    final ruta = [for (final p in run.route) _punto(p)];
    final lines = [
      if (ruta.length > 1) ...[
        // Resplandor bajo el trazo.
        MapLineData(
          id: 'route-glow',
          points: ruta,
          color: AppColors.trazo.withValues(alpha: 0.26),
          width: 20,
        ),
        MapLineData(
          id: 'route',
          points: ruta,
          color: AppColors.trazo,
          width: 7,
          zIndex: 5,
        ),
      ],
      // Lo que falta para cerrar, en línea recta hasta la salida.
      if (run.reachedMinDistance && !run.isPolygonClosed && start != null)
        MapLineData(
          id: 'closing',
          points: [_punto(start), ruta.first],
          color: AppColors.textPrimary.withValues(alpha: 0.75),
          width: 5,
          zIndex: 4,
          dotted: true,
        ),
    ];

    // Al cerrarse el cerco, pintamos el area conquistada con relleno
    // semitransparente (deja ver el mapa por debajo).
    final closedRing = run.polygon ?? run.route;
    final cerco = [
      if (run.isPolygonClosed && closedRing.length > 2)
        MapPolygonData(
          id: 'cerco',
          points: [
            for (final p in closedRing) MapPoint(p.latitude, p.longitude),
          ],
          fillColor: AppColors.trazo.withValues(alpha: 0.34),
          strokeColor: AppColors.trazo,
          strokeWidth: 5,
        ),
    ];

    // La luz apunta hacia arriba: solo vale si el mapa gira con el corredor.
    // En web el mapa no gira.
    final conHaz = !kIsWeb &&
        !run.isPaused &&
        !sinMovimiento(context) &&
        rumboCarrera(ruta) != null;
    final corredor = conHaz ? _corredorConHaz : _corredor;
    final markers = [
      if (run.route.isNotEmpty)
        MapMarkerData(
          id: 'start',
          point: MapPoint(run.route.first.latitude, run.route.first.longitude),
          kind: MapMarkerKind.start,
          iconBytes: _nodoSalida,
        ),
      if (start != null && !run.isPolygonClosed && corredor != null)
        MapMarkerData(id: 'me', point: _punto(start), iconBytes: corredor),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Mapa (NO interactivo; la cámara sigue al corredor por código) ──
          IgnorePointer(
            // Espera al estilo para no abrir con un fogonazo de mapa claro.
            child: _estiloMapa == null
                ? const SizedBox.expand()
                : AdaptiveMap(
                    controller: _mapController,
                    initialCamera: _camara(run),
                    padding: _tapado(),
                    buildings: true,
                    googleDarkStyle: _estiloMapa,
                    // El punto azul, solo hasta que haya primera posición.
                    myLocationEnabled: start == null,
                    lines: lines,
                    polygons: [...zones, ...cerco],
                    markers: markers,
                    gesturesEnabled: false,
                  ),
          ),

          // ── HUD superior ───────────────────────────────────────────────────
          // En pantallas bajas el resultado lo taparía a medias: se retira.
          if (run.captureResult == null ||
              MediaQuery.sizeOf(context).height >= 700)
            Positioned(top: 0, left: 0, right: 0, child: _RunHud(run: run)),

          // ── Zona inferior ──────────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: run.captureResult != null
                ? _ResultCard(
                    result: run.captureResult!,
                    areaM2: run.capturedAreaM2,
                    onFinish: _finish,
                    onLeaveMark: () => showCreatePostSheet(
                      context,
                      ConquestContext(
                        activityId: run.lastSaved?.id,
                        distanceMeters: run.distanceMeters,
                        durationSeconds: run.durationSeconds,
                        paceMinPerKm: run.avgPaceMinPerKm,
                      ),
                    ),
                  )
                : _RunBottom(
                    run: run,
                    onPause: () {
                      final n = ref.read(runProvider.notifier);
                      Haptica.accion();
                      run.isPaused ? n.resumeRun() : n.pauseRun();
                    },
                    onStop: _confirmarFin,
                  ),
          ),

          // ── Confetti ───────────────────────────────────────────────────────
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                AppColors.accent,
                AppColors.trazo,
                AppColors.textPrimary,
              ],
              numberOfParticles: 36,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Marcador superior: la distancia manda ─────────────────────────────────────
class _RunHud extends StatelessWidget {
  const _RunHud({required this.run});
  final RunState run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bajo = MediaQuery.sizeOf(context).height < 700;
    return Container(
      color: AppColors.background,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.paddingOf(context).top + 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatLocalizedNumber(l, run.distanceKm,
                          decimalDigits: 2),
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: AppTextStyles.cifra(bajo ? 88 : 128)
                          .copyWith(height: 0.9),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: EdgeInsets.only(bottom: bajo ? 8 : 12),
                  child: Text('km',
                      style: AppTextStyles.displayMedium
                          .copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
          SizedBox(height: bajo ? 4 : 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Dato(
                  valor: formatRunDuration(run.durationSeconds),
                  etiqueta: l.runTimeStat,
                  tamano: bajo ? 34 : 44,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Dato(
                  valor: formatPace(run.avgPaceMinPerKm),
                  etiqueta: l.runPaceStat,
                  tamano: bajo ? 34 : 44,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Panel inferior: cuánto falta para cerrar y controles ──────────────────────
class _RunBottom extends StatelessWidget {
  const _RunBottom(
      {required this.run, required this.onPause, required this.onStop});
  final RunState run;
  final VoidCallback onPause;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, MediaQuery.paddingOf(context).bottom + 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _EstadoCerco(run: run),
          if (!run.isCapturing) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: run.isPaused ? l.runResumeAction : l.runPauseAction,
                    child: OutlinedButton(
                      onPressed: onPause,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(64),
                        backgroundColor: run.isPaused ? AppColors.accent : null,
                        foregroundColor: run.isPaused
                            ? AppColors.onAccent
                            : AppColors.textPrimary,
                        side: run.isPaused ? BorderSide.none : null,
                      ),
                      child: Icon(
                          run.isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                          size: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: onStop,
                    icon: const Icon(Icons.stop_rounded, size: 24),
                    label: FittedBox(
                        fit: BoxFit.scaleDown, child: Text(l.finishRun)),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(64)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Cuánto cerco llevas dibujado. Hasta la distancia mínima cuenta los metros que
/// faltan; después compara lo corrido con lo que queda para volver al inicio.
double progresoCerco(RunState run) {
  if (run.isPolygonClosed) return 1;
  if (!run.reachedMinDistance) {
    return (run.distanceMeters / AppConstants.minRunDistanceMeters) * 0.5;
  }
  final total = run.distanceMeters + run.distanceToStartMeters;
  return total <= 0
      ? 0.5
      : math.min(0.97, math.max(0.5, run.distanceMeters / total));
}

class _EstadoCerco extends StatelessWidget {
  const _EstadoCerco({required this.run});
  final RunState run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String metros(num m) => formatLocalizedNumber(l, math.max(0, m).ceil());

    final (titulo, detalle) = switch (run) {
      _ when run.isCapturing => (l.runCapturing, null),
      _ when run.isPaused => (l.runPaused, l.runResumeAction),
      _ when run.route.isEmpty => (l.runWaitingGps, null),
      _ when !run.reachedMinDistance => (
          l.runCloseLoop,
          l.runMinimumLeft(
              metros(AppConstants.minRunDistanceMeters - run.distanceMeters)),
        ),
      _ => (
          l.runCloseLoop,
          l.runDistanceToStart(metros(run.distanceToStartMeters)),
        ),
    };

    return Semantics(
      liveRegion: run.isCapturing || run.isPaused,
      child: Row(
        children: [
          if (run.isCapturing)
            const ExcludeSemantics(child: TrazoCargando(size: 72))
          else
            TweenAnimationBuilder<double>(
              tween: Tween(end: progresoCerco(run)),
              duration:
                  Duration(milliseconds: sinMovimiento(context) ? 0 : 600),
              curve: Curves.easeOutCubic,
              builder: (_, t, __) => TrazoLoop(progreso: t, size: 72),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: AppTextStyles.headlineLarge),
                if (detalle != null) ...[
                  const SizedBox(height: 3),
                  Text(detalle,
                      style: AppTextStyles.titleMedium
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Resultado del cerco ───────────────────────────────────────────────────────
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.areaM2,
    required this.onFinish,
    this.onLeaveMark,
  });
  final ZoneCaptureResult result;
  final int? areaM2;
  final VoidCallback onFinish;
  final VoidCallback? onLeaveMark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final success = result == ZoneCaptureResult.success;
    final alto = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: BoxConstraints(maxHeight: alto * 0.8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 16, 20, MediaQuery.paddingOf(context).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (success)
              _Conquista(area: areaM2 ?? 0, altoRender: alto < 700 ? 130 : 210)
            else ...[
              RenderTrazos('abierta', alto: alto < 700 ? 110 : 170),
              const SizedBox(height: 10),
              Text(l.enclosureClosedTitle,
                  style: AppTextStyles.displayMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(_captureMessage(l, result),
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
            ],
            const SizedBox(height: 20),
            if (success && onLeaveMark != null) ...[
              ElevatedButton.icon(
                onPressed: conToque(onLeaveMark),
                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                label: Text(l.leaveMyMark),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                  onPressed: conToque(onFinish), child: Text(l.backToMap)),
            ] else
              ElevatedButton(
                  onPressed: conToque(onFinish), child: Text(l.backToMap)),
          ],
        ),
      ),
    );
  }
}

/// El trazo se cierra, aparece la manzana conquistada y sube la cifra.
class _Conquista extends StatefulWidget {
  const _Conquista({required this.area, required this.altoRender});
  final int area;
  final double altoRender;

  @override
  State<_Conquista> createState() => _ConquistaState();
}

class _ConquistaState extends State<_Conquista>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (sinMovimiento(context)) {
      _c.value = 1;
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _tramo(double a, double b, Curve curva) =>
      curva.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l.territoryConqueredTitle} '
          '${l.territoryConqueredMessage(localizedArea(l, widget.area))}',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final traza = _tramo(0, 0.5, Curves.easeInOutCubic);
          final sale = _tramo(0.48, 0.66, Curves.easeOut);
          final cifra = _tramo(0.5, 1, Curves.easeOutCubic);
          return Column(
            children: [
              SizedBox(
                height: widget.altoRender,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (sale < 1)
                      Opacity(
                        opacity: 1 - sale,
                        child: TrazoLoop(
                            progreso: traza, size: widget.altoRender * 0.86),
                      ),
                    Opacity(
                      opacity: sale,
                      child: Transform.scale(
                        scale: 0.9 + 0.1 * sale,
                        child: RenderTrazos('manzana', alto: widget.altoRender),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(l.territoryConqueredTitle,
                  style: AppTextStyles.headlineLarge,
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  // La unidad es la del valor final, para que no salte.
                  widget.area >= 10000
                      ? l.areaSquareKilometers(formatLocalizedNumber(
                          l, widget.area * cifra / 1000000,
                          decimalDigits: 2))
                      : localizedArea(l, (widget.area * cifra).round()),
                  maxLines: 1,
                  style: AppTextStyles.cifra(76, color: AppColors.accent),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _captureMessage(
  AppLocalizations l,
  ZoneCaptureResult result,
) =>
    switch (result) {
      ZoneCaptureResult.success => l.territoryConqueredTitle,
      ZoneCaptureResult.insufficientDistance => l.captureInsufficientDistance,
      ZoneCaptureResult.invalidSpeed => l.captureInvalidSpeed,
      ZoneCaptureResult.areaTooSmall => l.captureAreaTooSmall,
      ZoneCaptureResult.invalidPolygon => l.captureInvalidPolygon,
      ZoneCaptureResult.serverError => l.captureServerError,
    };
