import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'adaptive_map.dart';

const _metrosPorGrado = 111320.0;
const _zoomPersecucion = 17.6;
const _inclinacion = 55.0;

/// Metros hacia el este y el norte para ir de [a] a [b] (distancias cortas).
Offset _metros(MapPoint a, MapPoint b) => Offset(
      (b.longitude - a.longitude) *
          _metrosPorGrado *
          math.cos(a.latitude * math.pi / 180),
      (b.latitude - a.latitude) * _metrosPorGrado,
    );

/// Hacia dónde se corre, en grados desde el norte. Mira los últimos
/// [tramoMetros] y no solo el último punto, para que el ruido del GPS no haga
/// girar el mapa. Null si aún no se ha avanzado lo suficiente.
double? rumboCarrera(List<MapPoint> ruta, {double tramoMetros = 25}) {
  if (ruta.length < 2) return null;
  for (var i = ruta.length - 2; i >= 0; i--) {
    final d = _metros(ruta[i], ruta.last);
    if (d.distance >= tramoMetros) {
      return (math.atan2(d.dx, d.dy) * 180 / math.pi + 360) % 360;
    }
  }
  return null;
}

/// Mantiene [anterior] si el giro es pequeño: en recta, el mapa no baila.
double rumboEstable(double? anterior, double nuevo, {double margen = 8}) {
  if (anterior == null) return nuevo;
  final giro = ((nuevo - anterior + 540) % 360) - 180;
  return giro.abs() < margen ? anterior : nuevo;
}

/// Detrás del corredor, inclinada y mirando un poco por delante de él.
MapCamera camaraPersecucion(MapPoint corredor, double? rumbo) {
  final r = (rumbo ?? 0) * math.pi / 180;
  final delante = rumbo == null ? 0.0 : 35.0;
  return MapCamera(
    target: MapPoint(
      corredor.latitude + delante * math.cos(r) / _metrosPorGrado,
      corredor.longitude +
          delante *
              math.sin(r) /
              (_metrosPorGrado * math.cos(corredor.latitude * math.pi / 180)),
    ),
    zoom: _zoomPersecucion,
    bearing: rumbo ?? 0,
    tilt: _inclinacion,
  );
}

/// Desde arriba, con toda la ruta dentro de [hueco] (la parte de mapa visible).
MapCamera camaraCenital(List<MapPoint> ruta, Size hueco) {
  assert(ruta.isNotEmpty);
  var sur = ruta.first.latitude, norte = sur;
  var oeste = ruta.first.longitude, este = oeste;
  for (final p in ruta) {
    sur = math.min(sur, p.latitude);
    norte = math.max(norte, p.latitude);
    oeste = math.min(oeste, p.longitude);
    este = math.max(este, p.longitude);
  }
  final centro = MapPoint((sur + norte) / 2, (oeste + este) / 2);
  final lado = _metros(MapPoint(sur, oeste), MapPoint(norte, este));
  const margen = 64.0;
  final metrosPorPunto = math.max(
    lado.dx / math.max(80, hueco.width - margen),
    lado.dy / math.max(80, hueco.height - margen),
  );
  final ecuador = 156543.03392 * math.cos(centro.latitude * math.pi / 180);
  final zoom = metrosPorPunto <= 0
      ? 17.0
      : math.log(ecuador / metrosPorPunto) / math.ln2;
  return MapCamera(target: centro, zoom: zoom.clamp(3.0, 17.0).toDouble());
}
