import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:apple_maps_flutter/apple_maps_flutter.dart' as amap;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmap;

/// En iOS usamos Apple Maps (MapKit nativo): no necesita API key, ni billing,
/// ni configuración en Google Cloud. En Android y web seguimos con Google Maps.
/// Así el mapa siempre se ve en iPhone aunque la key de Google no esté
/// habilitada para "Maps SDK for iOS".
bool get useAppleMaps => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

// ── Tipos neutrales (no atan el resto de la app a un paquete de mapas) ────────

@immutable
class MapPoint {
  const MapPoint(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

/// Encuadre del mapa. [bearing] son grados desde el norte y [tilt], la
/// inclinación (0 = desde arriba).
@immutable
class MapCamera {
  const MapCamera({
    required this.target,
    required this.zoom,
    this.bearing = 0,
    this.tilt = 0,
  });
  final MapPoint target;
  final double zoom;
  final double bearing;
  final double tilt;

  gmap.CameraPosition get _google => gmap.CameraPosition(
        target: gmap.LatLng(target.latitude, target.longitude),
        zoom: zoom,
        bearing: bearing,
        tilt: tilt,
      );

  amap.CameraPosition get _apple => amap.CameraPosition(
        target: amap.LatLng(target.latitude, target.longitude),
        zoom: zoom,
        heading: bearing,
        pitch: tilt,
      );
}

class MapPolygonData {
  const MapPolygonData({
    required this.id,
    required this.points,
    required this.fillColor,
    required this.strokeColor,
    this.strokeWidth = 2,
    this.holes = const [],
  });
  final String id;
  final List<MapPoint> points;
  final Color fillColor;
  final Color strokeColor;
  final int strokeWidth;

  /// Anillos interiores (agujeros). Solo se pintan en Google Maps; Apple Maps
  /// no los soporta y se ignoran (se ve el contorno exterior relleno).
  final List<List<MapPoint>> holes;
}

class MapLineData {
  const MapLineData({
    required this.id,
    required this.points,
    required this.color,
    this.width = 5,
    this.zIndex = 3,
    this.dotted = false,
  });
  final String id;
  final List<MapPoint> points;
  final Color color;
  final int width;

  /// Los polígonos van en el 2: por defecto, las líneas quedan encima.
  final int zIndex;

  /// Línea de puntos (en web sale continua: no lo soporta).
  final bool dotted;
}

enum MapMarkerKind { start, custom }

class MapMarkerData {
  const MapMarkerData({
    required this.id,
    required this.point,
    this.kind = MapMarkerKind.custom,
    this.iconBytes,
    this.onTap,
  });
  final String id;
  final MapPoint point;
  final MapMarkerKind kind;
  final VoidCallback? onTap;

  /// PNG del icono (p. ej. el puntero del corredor). Si es null se usa el pin
  /// por defecto (o rojo para [MapMarkerKind.start]).
  final Uint8List? iconBytes;
}

/// Controla la cámara con independencia del backend de mapa.
class AdaptiveMapController {
  gmap.GoogleMapController? _google;
  amap.AppleMapController? _apple;

  void moveTo(MapCamera c, {bool animate = true}) {
    final g = gmap.CameraUpdate.newCameraPosition(c._google);
    final a = amap.CameraUpdate.newCameraPosition(c._apple);
    if (animate) {
      _google?.animateCamera(g, duration: const Duration(milliseconds: 1200));
      _apple?.animateCamera(a);
    } else {
      _google?.moveCamera(g);
      _apple?.moveCamera(a);
    }
  }

  void dispose() {
    _google?.dispose();
    _google = null;
    _apple = null;
  }
}

// ── Widget adaptativo ─────────────────────────────────────────────────────────

class AdaptiveMap extends StatelessWidget {
  const AdaptiveMap({
    super.key,
    required this.initialCamera,
    this.polygons = const [],
    this.lines = const [],
    this.markers = const [],
    this.myLocationEnabled = false,
    this.gesturesEnabled = true,
    this.googleDarkStyle,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.buildings = false,
  });

  final MapCamera initialCamera;
  final List<MapPolygonData> polygons;
  final List<MapLineData> lines;
  final List<MapMarkerData> markers;
  final bool myLocationEnabled;
  final bool gesturesEnabled;

  /// Estilo oscuro JSON (solo Google Maps). Apple Maps sigue el modo del sistema.
  final String? googleDarkStyle;

  /// Si se pasa, se rellena con el controlador real al crear el mapa.
  final AdaptiveMapController? controller;

  /// Parte del mapa tapada por la interfaz: la cámara centra en lo que se ve.
  final EdgeInsets padding;

  /// Edificios en relieve (se notan con la cámara inclinada). Apple Maps los
  /// enseña siempre.
  final bool buildings;

  @override
  Widget build(BuildContext context) =>
      useAppleMaps ? _buildApple() : _buildGoogle();

  // ── Google Maps (Android / web) ─────────────────────────────────────────────
  Widget _buildGoogle() {
    return gmap.GoogleMap(
      initialCameraPosition: initialCamera._google,
      padding: padding,
      onMapCreated: (c) => controller?._google = c,
      style: googleDarkStyle,
      polygons: {
        for (final p in polygons)
          gmap.Polygon(
            polygonId: gmap.PolygonId(p.id),
            points: [
              for (final pt in p.points) gmap.LatLng(pt.latitude, pt.longitude),
            ],
            holes: [
              for (final hole in p.holes)
                [for (final pt in hole) gmap.LatLng(pt.latitude, pt.longitude)],
            ],
            fillColor: p.fillColor,
            strokeColor: p.strokeColor,
            strokeWidth: p.strokeWidth,
            zIndex: 2,
            consumeTapEvents: false,
          ),
      },
      polylines: {
        for (final l in lines)
          gmap.Polyline(
            polylineId: gmap.PolylineId(l.id),
            points: [
              for (final pt in l.points) gmap.LatLng(pt.latitude, pt.longitude),
            ],
            color: l.color,
            width: l.width,
            jointType: gmap.JointType.round,
            zIndex: l.zIndex,
            patterns: l.dotted
                ? [gmap.PatternItem.dot, gmap.PatternItem.gap(12)]
                : const [],
            startCap: gmap.Cap.roundCap,
            endCap: gmap.Cap.roundCap,
          ),
      },
      markers: {
        for (final m in markers)
          gmap.Marker(
            markerId: gmap.MarkerId(m.id),
            position: gmap.LatLng(m.point.latitude, m.point.longitude),
            icon: m.iconBytes != null
                ? gmap.BitmapDescriptor.bytes(m.iconBytes!)
                : (m.kind == MapMarkerKind.start
                    ? gmap.BitmapDescriptor.defaultMarkerWithHue(
                        gmap.BitmapDescriptor.hueRed)
                    : gmap.BitmapDescriptor.defaultMarker),
            anchor: const Offset(0.5, 0.5),
            flat: m.iconBytes != null,
            onTap: m.onTap,
          ),
      },
      myLocationEnabled: myLocationEnabled,
      gestureRecognizers: gesturesEnabled
          ? const {
              Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
            }
          : const {},
      scrollGesturesEnabled: gesturesEnabled,
      zoomGesturesEnabled: gesturesEnabled,
      tiltGesturesEnabled: false,
      rotateGesturesEnabled: false,
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      buildingsEnabled: buildings,
    );
  }

  // ── Apple Maps (iOS) ────────────────────────────────────────────────────────
  Widget _buildApple() {
    return amap.AppleMap(
      initialCameraPosition: initialCamera._apple,
      padding: padding,
      onMapCreated: (c) => controller?._apple = c,
      polygons: {
        for (final p in polygons)
          amap.Polygon(
            polygonId: amap.PolygonId(p.id),
            points: [
              for (final pt in p.points) amap.LatLng(pt.latitude, pt.longitude),
            ],
            fillColor: p.fillColor,
            strokeColor: p.strokeColor,
            strokeWidth: p.strokeWidth,
            zIndex: 2,
          ),
      },
      polylines: {
        for (final l in lines)
          amap.Polyline(
            polylineId: amap.PolylineId(l.id),
            points: [
              for (final pt in l.points) amap.LatLng(pt.latitude, pt.longitude),
            ],
            color: l.color,
            width: l.width,
            jointType: amap.JointType.round,
            zIndex: l.zIndex,
            patterns: l.dotted
                ? [amap.PatternItem.dot, amap.PatternItem.gap(12)]
                : const [],
            polylineCap: amap.Cap.roundCap,
          ),
      },
      annotations: {
        for (final m in markers)
          amap.Annotation(
            annotationId: amap.AnnotationId(m.id),
            position: amap.LatLng(m.point.latitude, m.point.longitude),
            icon: m.iconBytes != null
                ? amap.BitmapDescriptor.fromBytes(m.iconBytes!)
                : (m.kind == MapMarkerKind.start
                    ? amap.BitmapDescriptor.markerAnnotationWithHue(
                        amap.BitmapDescriptor.hueRed)
                    : amap.BitmapDescriptor.defaultAnnotation),
            anchor: const Offset(0.5, 0.5),
            onTap: m.onTap,
          ),
      },
      myLocationEnabled: myLocationEnabled,
      scrollGesturesEnabled: gesturesEnabled,
      zoomGesturesEnabled: gesturesEnabled,
      pitchGesturesEnabled: false,
      rotateGesturesEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: false,
    );
  }
}
