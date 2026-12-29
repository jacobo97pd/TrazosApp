import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Único dueño del GPS de la app.
///
/// Geolocator solo mantiene un seguimiento a la vez: si ya hay uno abierto,
/// `getPositionStream` devuelve ese e IGNORA los ajustes nuevos. Si el mapa lo
/// tenía abierto, la carrera se quedaba sin servicio en primer plano y dejaba
/// de grabar al bloquear el móvil. Por eso nadie más debe llamar a
/// `getPositionStream`: aquí se cierra el del mapa antes de abrir el de carrera.
class GpsService {
  GpsService() {
    _posiciones = StreamController<Position>.broadcast(
      onListen: _abrirMapa,
      onCancel: _cerrarMapa,
    );
  }

  static const _ajustesMapa =
      LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 8);

  late final StreamController<Position> _posiciones;
  StreamSubscription<Position>? _mapa;
  StreamSubscription<Position>? _carrera;
  LocationSettings? _ajustesCarrera;
  void Function(Position)? _alMover;
  bool _huboError = false;

  /// Posición para pintar el puntero. Durante una carrera reparte la de esta.
  Stream<Position> get posiciones => _posiciones.stream;

  bool get _enCarrera => _ajustesCarrera != null;

  void _abrirMapa() {
    if (_enCarrera || _mapa != null) return;
    _mapa = Geolocator.getPositionStream(locationSettings: _ajustesMapa)
        .listen(_posiciones.add, onError: _error);
  }

  Future<void> _cerrarMapa() async {
    final s = _mapa;
    _mapa = null;
    await s?.cancel();
  }

  Future<void> empezarCarrera(
    LocationSettings ajustes,
    void Function(Position) alMover,
  ) async {
    _ajustesCarrera = ajustes;
    _alMover = alMover;
    await _cerrarMapa();
    await _abrirCarrera();
  }

  Future<void> _abrirCarrera() async {
    final anterior = _carrera;
    _carrera = null;
    await anterior?.cancel();
    final ajustes = _ajustesCarrera;
    // Pudo terminar mientras se cerraba el anterior.
    if (ajustes == null || _carrera != null) return;
    _huboError = false;
    _carrera = Geolocator.getPositionStream(locationSettings: ajustes).listen(
      (p) {
        _huboError = false;
        _alMover?.call(p);
        if (_posiciones.hasListener) _posiciones.add(p);
      },
      onError: _error,
    );
  }

  // Un error suelto (GPS apagado un momento) no cierra el seguimiento: el
  // sistema sigue enviando posiciones cuando vuelve.
  void _error(Object e) {
    _huboError = true;
    debugPrint('GPS: $e');
  }

  /// Al volver a la app: si el GPS falló y no ha vuelto, lo abre de nuevo.
  /// Solo con la app delante, porque Android no deja arrancar el servicio desde
  /// segundo plano.
  Future<void> reanimar() async {
    if (_enCarrera && _huboError) await _abrirCarrera();
  }

  Future<void> terminarCarrera() async {
    if (!_enCarrera) return;
    _ajustesCarrera = null;
    _alMover = null;
    final s = _carrera;
    _carrera = null;
    await s?.cancel();
    if (_posiciones.hasListener) _abrirMapa();
  }

  void dispose() {
    _ajustesCarrera = null;
    _carrera?.cancel();
    _mapa?.cancel();
    _posiciones.close();
  }
}

final gpsServiceProvider = Provider<GpsService>((ref) {
  final gps = GpsService();
  ref.onDispose(gps.dispose);
  return gps;
});
