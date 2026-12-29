// La entrada por estados: el trazo tiene que contar lo que pasa.
//
//   flutter test test/visual/entrada_test.dart --dart-define=CAPTURAS=build/entrada
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runrace/providers/auth_provider.dart';
import 'package:runrace/screens/auth_screen.dart';
import 'package:runrace/widgets/entrada.dart';

import 'arnes.dart';

class _Acceso extends AuthNotifier {
  _Acceso(this.respuesta);
  Completer<void> respuesta;
  int intentos = 0;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    intentos++;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => respuesta.future);
  }
}

void main() {
  setUpAll(prepararArnes);

  ManzanaTrazo pieza(WidgetTester t) =>
      t.widget<ManzanaTrazo>(find.byType(ManzanaTrazo));

  for (final (nombre, tam, texto, quieto) in [
    ('movil', const Size(390, 844), 1.0, false),
    ('estrecha', const Size(320, 640), 1.3, false),
    ('quieta', const Size(390, 844), 1.0, true),
  ]) {
    testWidgets('acceso · $nombre', (t) async {
      final acceso = _Acceso(Completer());
      await montar(t, '/auth',
          overrides: [
            ...dobles(sesion: false),
            authNotifierProvider.overrideWith(() => acceso),
          ],
          tam: tam,
          texto: texto,
          sinMovimiento: quieto);
      Future<void> tocar(Finder f) async {
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await t.pump();
      }

      expect(pieza(t).progreso, 0);

      // Enviar vacío: la pieza acusa el fallo y no se llama al servidor.
      await tocar(find.byKey(const Key('auth-entrar')));
      expect(pieza(t).fallos, 1);
      expect(acceso.intentos, 0);

      await t.enterText(find.byType(TextFormField).at(0), 'lola@ejemplo.test');
      await respirar(t, veces: 12);
      expect(pieza(t).progreso, closeTo(0.42, 0.001));
      expect(find.text('Email no válido'), findsNothing);
      await capturar(t, 'auth-1-email-$nombre');

      await t.enterText(find.byType(TextFormField).at(1), 'secreta1');
      await respirar(t, veces: 12);
      expect(pieza(t).progreso, closeTo(0.84, 0.001));

      // Cambiar de pestaña no borra lo escrito.
      await tocar(find.text('Cuenta nueva'));
      await respirar(t);
      expect(find.text('lola@ejemplo.test'), findsOneWidget);
      await tocar(find.text('Tengo cuenta'));
      await respirar(t);

      await tocar(find.byKey(const Key('auth-entrar')));
      await tocar(find.byKey(const Key('auth-entrar')));
      expect(acceso.intentos, 1);
      expect(pieza(t).esperando, isTrue);
      await respirar(t, veces: 6);
      await capturar(t, 'auth-2-esperando-$nombre');

      acceso.respuesta
          .completeError(FirebaseAuthException(code: 'invalid-credential'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(pieza(t).esperando, isFalse);
      expect(pieza(t).fallos, 2);
      expect(find.byKey(const Key('auth-error')), findsOneWidget);
      expect(find.textContaining('firebase'), findsNothing);
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 45));
      }
      await capturar(t, 'auth-3-error-$nombre');
      await respirar(t, veces: 12);

      // Cancelar no es un error.
      acceso.respuesta = Completer();
      await tocar(find.byKey(const Key('auth-entrar')));
      acceso.respuesta
          .completeError(FirebaseAuthException(code: 'web-context-canceled'));
      await respirar(t);
      expect(pieza(t).esperando, isFalse);
      expect(find.byKey(const Key('auth-error')), findsNothing);
      await cerrar(t);
    });
  }

  testWidgets('tras entrar, el arranque retoma el trazo', (t) async {
    await montar(t, '/', overrides: [
      ...dobles(),
      accesoEnMarchaProvider.overrideWith((_) => true),
    ]);
    expect(find.text('Estás dentro'), findsOneWidget);
    await capturar(t, 'entrada-dentro');
    await cerrar(t);
  });

  testWidgets('arranque y bienvenida, a medio trazo', (t) async {
    await montar(t, '/', overrides: dobles(sesion: false));
    await respirar(t);
    expect(find.text('Conquista la ciudad corriendo'), findsOneWidget);
    await capturar(t, 'entrada-arranque');
    await cerrar(t);
  });
}
