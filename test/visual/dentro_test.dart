// La pieza viva dentro de la app: lo que se hace tiene que verse en el trazo.
//
//   flutter test test/visual/dentro_test.dart --dart-define=CAPTURAS=build/dentro
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runrace/services/zone_capture_service.dart';
import 'package:runrace/widgets/entrada.dart';
import 'package:runrace/widgets/trazo.dart';
import 'package:runrace/widgets/trazo_vivo.dart';

import 'arnes.dart';
import 'datos.dart' as datos;

void main() {
  setUpAll(prepararArnes);

  ManzanaTrazo pieza(WidgetTester t) =>
      t.widget<ManzanaTrazo>(find.byType(ManzanaTrazo));

  testWidgets('crear evento: cada campo obligatorio es un tramo', (t) async {
    await montar(t, '/club/events/new');
    expect(pieza(t).progreso, 0);
    await t.enterText(find.byType(TextField).at(0), 'Rodaje nocturno');
    await respirar(t);
    expect(pieza(t).progreso, closeTo(0.42, 0.001));
    await t.enterText(find.byType(TextField).at(1), 'Puerta del parque');
    await respirar(t);
    expect(pieza(t).progreso, closeTo(0.84, 0.001));
    await capturar(t, 'evento');
    await cerrar(t);
  });

  testWidgets('entrar en un club: crear o código', (t) async {
    await montar(t, '/home/club',
        overrides: dobles(perfil: datos.usuarioSinClub));
    await t.enterText(find.byType(TextField).at(0), 'Zancada Sur');
    await respirar(t);
    expect(pieza(t).progreso, closeTo(0.42, 0.001));
    await capturar(t, 'club');
    await t.enterText(find.byType(TextField).at(2), 'ZS4K9P');
    await respirar(t);
    expect(pieza(t).progreso, closeTo(0.84, 0.001));
    await cerrar(t);
  });

  for (final quieto in [false, true]) {
    testWidgets('refrescar cierra el cerco con el dedo · quieto: $quieto',
        (t) async {
      final datos = Completer<void>();
      var veces = 0;
      await t.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: quieto),
          child: Scaffold(
            body: TrazoRefresco(
              onRefresh: () {
                veces++;
                return datos.future;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [for (var i = 0; i < 40; i++) Text('fila $i')],
              ),
            ),
          ),
        ),
      ));
      TrazoLoop cerco() => t.widget<TrazoLoop>(find.descendant(
          of: find.byKey(const Key('trazo-refresco')),
          matching: find.byType(TrazoLoop)));

      // En reposo queda fuera, y recortado: no asoma sobre la cabecera.
      final caja = find.byKey(const Key('trazo-refresco'));
      expect(t.getBottomLeft(caja).dy, lessThanOrEqualTo(0));
      expect(find.ancestor(of: caja, matching: find.byType(ClipRect)),
          findsWidgets);

      // Un tirón corto no refresca y se recoge.
      var dedo = await t.startGesture(const Offset(200, 200));
      await dedo.moveBy(const Offset(0, 30));
      await dedo.moveBy(const Offset(0, 40));
      await t.pump();
      expect(cerco().progreso, inExclusiveRange(0.2, 0.95));
      await dedo.up();
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(veces, 0);
      expect(cerco().progreso, 0);

      // Uno entero, sí; y da vueltas hasta que llegan los datos.
      dedo = await t.startGesture(const Offset(200, 200));
      for (var i = 0; i < 6; i++) {
        await dedo.moveBy(const Offset(0, 40));
        await t.pump();
      }
      expect(cerco().progreso, 1);
      await dedo.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(veces, 1);
      expect(find.byType(TrazoGiro), findsOneWidget);
      datos.complete();
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      expect(find.byType(TrazoGiro), findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('el latido solo salta al activarse', (t) async {
    Future<void> pon(bool activo) => t.pumpWidget(MaterialApp(
        home: Center(
            child: TrazoLatido(
                activo: activo, child: const Icon(Icons.favorite)))));
    await pon(true);
    expect(find.byType(TrazoLoop), findsNothing);
    await pon(false);
    await t.pump();
    expect(find.byType(TrazoLoop), findsNothing);
    await pon(true);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(TrazoLoop), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(TrazoLoop), findsNothing);
  });

  for (final (n, r) in [
    ('comunidad', '/home/board'),
    ('retos', '/challenges')
  ]) {
    testWidgets('$n en reposo', (t) async {
      await montar(t, r);
      await respirar(t, veces: 20);
      await capturar(t, 'reposo-$n');
      await cerrar(t);
    });
  }

  testWidgets('conquista: a mitad y cerrada', (t) async {
    await montar(t, '/run',
        overrides:
            dobles(carrera: datos.carreraFin(ZoneCaptureResult.success)));
    await capturar(t, 'conquista-1');
    await respirar(t, veces: 14);
    await capturar(t, 'conquista-2');
    await cerrar(t);
  });
}
