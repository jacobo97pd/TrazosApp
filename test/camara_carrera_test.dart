import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runrace/widgets/adaptive_map.dart';
import 'package:runrace/widgets/camara_carrera.dart';

const _lat = 40.4168, _lng = -3.7038;

MapPoint _m(double este, double norte) => MapPoint(
      _lat + norte / 111320,
      _lng + este / (111320 * math.cos(_lat * math.pi / 180)),
    );

void main() {
  test('el rumbo sigue los puntos cardinales', () {
    double r(double e, double n) => rumboCarrera([_m(0, 0), _m(e, n)])!;
    expect(r(0, 50), closeTo(0, 0.5));
    expect(r(50, 0), closeTo(90, 0.5));
    expect(r(0, -50), closeTo(180, 0.5));
    expect(r(-50, 0), closeTo(270, 0.5));
  });

  test('sin avance suficiente no hay rumbo', () {
    expect(rumboCarrera([]), isNull);
    expect(rumboCarrera([_m(0, 0)]), isNull);
    expect(rumboCarrera([_m(0, 0), _m(3, 2), _m(1, 4)]), isNull);
  });

  test('un salto corto del GPS no gira el mapa', () {
    final ruta = [for (var n = 0; n <= 100; n += 5) _m(0, n.toDouble())];
    final r = rumboCarrera([...ruta, _m(3, 104)])!;
    expect(rumboEstable(0, r), 0);
  });

  test('los giros pequeños se ignoran también al cruzar el norte', () {
    expect(rumboEstable(358, 3), 358);
    expect(rumboEstable(350, 10), 10);
    expect(rumboEstable(null, 42), 42);
  });

  test('la persecución mira por delante del corredor', () {
    final c = camaraPersecucion(_m(0, 0), 90);
    expect(c.target.longitude, greaterThan(_lng));
    expect(c.target.latitude, closeTo(_lat, 1e-9));
    expect(c.bearing, 90);
    expect(c.tilt, greaterThan(0));
    expect(camaraPersecucion(_m(0, 0), null).target.latitude, _lat);
  });

  test('la vista cenital mete toda la ruta en el hueco', () {
    const hueco = Size(390, 400);
    final c = camaraCenital([_m(-600, 0), _m(600, 0), _m(0, 900)], hueco);
    final mpp = 156543.03392 *
        math.cos(c.target.latitude * math.pi / 180) /
        math.pow(2, c.zoom);
    expect(1200 / mpp, lessThanOrEqualTo(hueco.width));
    expect(900 / mpp, lessThanOrEqualTo(hueco.height));
    expect(c.tilt, 0);
    expect(c.bearing, 0);
  });

  test('una ruta de un solo punto o sin hueco no rompe el zoom', () {
    expect(camaraCenital([_m(0, 0)], const Size(390, 400)).zoom, 17);
    expect(
        camaraCenital([_m(0, 0), _m(100, 0)], Size.zero).zoom.isFinite, isTrue);
  });
}
