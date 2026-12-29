// Con la librería Geolocator real y el canal nativo simulado: comprueba qué
// ajustes llegan de verdad a Android y a iOS.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geolocator_android/geolocator_android.dart';
import 'package:geolocator_apple/geolocator_apple.dart';
import 'package:runrace/providers/run_provider.dart';
import 'package:runrace/services/gps_service.dart';

void main() {
  final msg =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const codec = StandardMethodCodec();
  late String canal;
  late List<MethodCall> llamadas;
  late ProviderContainer c;

  void preparar(TargetPlatform p) {
    debugDefaultTargetPlatformOverride = p;
    final apple = p == TargetPlatform.iOS;
    GeolocatorPlatform.instance =
        apple ? GeolocatorApple() : GeolocatorAndroid();
    final s = apple ? 'apple' : 'android';
    canal = 'flutter.baseflow.com/geolocator_updates_$s';
    llamadas = [];
    msg.setMockMethodCallHandler(
        MethodChannel('flutter.baseflow.com/geolocator_$s'),
        (_) async => LocationPermission.whileInUse.index);
    msg.setMockMethodCallHandler(MethodChannel(canal), (m) async {
      llamadas.add(m);
      return null;
    });
    c = ProviderContainer();
  }

  Future<void> cerrar() async {
    await pumpEventQueue();
    c.dispose();
    await pumpEventQueue();
    debugDefaultTargetPlatformOverride = null;
  }

  // Un punto a [norte] metros de la salida, [seg] segundos después.
  Future<void> punto(double norte, int seg) async {
    await msg.handlePlatformMessage(
      canal,
      codec.encodeSuccessEnvelope({
        'latitude': 40.4168 + norte / 111320,
        'longitude': -3.7038,
        'timestamp': 1798500000000 + seg * 1000,
        'accuracy': 5.0,
      }),
      (_) {},
    );
    await pumpEventQueue();
  }

  Future<void> empezar() async {
    await c
        .read(runProvider.notifier)
        .startRun(notificationTitle: 'Carrera', notificationText: 'Grabando');
    await pumpEventQueue();
  }

  Map<dynamic, dynamic> ultimaEscucha() =>
      llamadas.lastWhere((m) => m.method == 'listen').arguments as Map;

  test('la librería ignora los ajustes nuevos si ya hay un seguimiento',
      () async {
    preparar(TargetPlatform.android);
    final mapa = Geolocator.getPositionStream(
            locationSettings: const LocationSettings(distanceFilter: 8))
        .listen((_) {});
    final carrera = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationTitle: 'a', notificationText: 'b'),
      ),
    ).listen((_) {});
    await pumpEventQueue();
    expect(llamadas.where((m) => m.method == 'listen'), hasLength(1));
    expect(ultimaEscucha()['foregroundNotificationConfig'], isNull);
    await mapa.cancel();
    await carrera.cancel();
    await cerrar();
  });

  test('Android: con el mapa abierto, la carrera activa el primer plano',
      () async {
    preparar(TargetPlatform.android);
    final vistas = <Position>[];
    final mapa = c.read(gpsServiceProvider).posiciones.listen(vistas.add);
    await pumpEventQueue();
    await empezar();
    expect(llamadas.map((m) => m.method), ['listen', 'cancel', 'listen']);
    final aviso = ultimaEscucha()['foregroundNotificationConfig'] as Map;
    expect(aviso['enableWakeLock'], isTrue);

    await punto(0, 0);
    await punto(30, 10);
    expect(c.read(runProvider).distanceMeters, closeTo(30, 1));
    expect(vistas, hasLength(2), reason: 'el puntero del mapa sigue vivo');

    await c.read(gpsServiceProvider).terminarCarrera();
    await pumpEventQueue();
    expect(ultimaEscucha()['foregroundNotificationConfig'], isNull);
    await mapa.cancel();
    await cerrar();
  });

  test('iOS: con el mapa abierto, la carrera pide segundo plano', () async {
    preparar(TargetPlatform.iOS);
    final mapa = c.read(gpsServiceProvider).posiciones.listen((_) {});
    await pumpEventQueue();
    expect(ultimaEscucha()['allowBackgroundLocationUpdates'], isNot(true));
    await empezar();
    expect(ultimaEscucha()['allowBackgroundLocationUpdates'], isTrue);
    expect(ultimaEscucha()['pauseLocationUpdatesAutomatically'], isFalse);
    await mapa.cancel();
    await cerrar();
  });

  test('en pausa no suma metros y el GPS no se cierra', () async {
    preparar(TargetPlatform.android);
    await empezar();
    await punto(0, 0);
    await punto(30, 10);
    c.read(runProvider.notifier).pauseRun();
    await punto(60, 20);
    c.read(runProvider.notifier).resumeRun();
    await punto(90, 30);
    expect(c.read(runProvider).distanceMeters, closeTo(30, 1));
    await punto(120, 40);
    expect(c.read(runProvider).distanceMeters, closeTo(60, 1));
    expect(llamadas.map((m) => m.method), ['listen']);
    await cerrar();
  });

  test('volver a la pantalla de carrera no borra lo corrido', () async {
    preparar(TargetPlatform.android);
    await empezar();
    await punto(0, 0);
    await punto(30, 10);
    await empezar();
    expect(c.read(runProvider).distanceMeters, closeTo(30, 1));
    expect(llamadas.where((m) => m.method == 'listen'), hasLength(1));
    await cerrar();
  });

  test('tras un error del GPS sigue escuchando y al volver lo reabre',
      () async {
    preparar(TargetPlatform.android);
    await empezar();
    Future<void> fallo() async {
      await msg.handlePlatformMessage(
          canal,
          codec.encodeErrorEnvelope(code: 'LOCATION_SERVICES_DISABLED'),
          (_) {});
      await pumpEventQueue();
    }

    await fallo();
    await punto(0, 0);
    expect(c.read(runProvider).route, hasLength(1));
    await c.read(gpsServiceProvider).reanimar();
    expect(llamadas.where((m) => m.method == 'listen'), hasLength(1));
    await fallo();
    await c.read(gpsServiceProvider).reanimar();
    await pumpEventQueue();
    expect(llamadas.where((m) => m.method == 'listen'), hasLength(2));
    expect(ultimaEscucha()['foregroundNotificationConfig'], isNotNull);
    await cerrar();
  });
}
