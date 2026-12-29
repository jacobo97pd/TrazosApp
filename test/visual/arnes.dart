// Arnés visual: monta cada pantalla real con datos ficticios, sin Firebase, sin
// red y con un mapa pintado que dibuja las zonas, rutas y marcadores que la app
// manda al mapa de verdad.
// ignore_for_file: depend_on_referenced_packages, must_be_immutable
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:runrace/conquest/conquest_feed.dart';
import 'package:runrace/conquest/conquest_feed_providers.dart';
import 'package:runrace/conquest/conquest_feed_repository.dart';
import 'package:runrace/conquest/conquest_interaction_providers.dart';
import 'package:runrace/conquest/conquest_providers.dart';
import 'package:runrace/conquest/zone_conquest.dart';
import 'package:runrace/core/router.dart';
import 'package:runrace/core/theme.dart';
import 'package:runrace/l10n/app_localizations.dart';
import 'package:runrace/models/user_model.dart';
import 'package:runrace/progression/progression_providers.dart';
import 'package:runrace/providers/announcements_provider.dart';
import 'package:runrace/providers/auth_provider.dart';
import 'package:runrace/providers/club_chat_provider.dart';
import 'package:runrace/providers/club_provider.dart';
import 'package:runrace/providers/events_provider.dart';
import 'package:runrace/providers/run_provider.dart';
import 'package:runrace/providers/zones_provider.dart';
import 'package:runrace/screens/ranking_screen.dart';
import 'package:runrace/services/analytics_service.dart';
import 'package:runrace/services/strava_service.dart';
import 'package:runrace/shoes/shoe_providers.dart';
import 'package:runrace/social/follow_providers.dart';
import 'package:runrace/social/follow_repository.dart';
import 'package:runrace/social/social_privacy.dart';
import 'package:runrace/social/social_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'datos.dart' as datos;

/// Carpeta donde escribir los PNG. Sin este `--dart-define`, el arnés solo
/// comprueba que nada desborda ni falla (así corre en `flutter test`).
const carpetaCapturas = String.fromEnvironment('CAPTURAS');

// ── Dobles ───────────────────────────────────────────────────────────────────
class _Usuario implements User {
  @override
  String get uid => datos.yo;
  @override
  String? get email => 'lola@ejemplo.test';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _AuthPlataforma extends FirebaseAuthPlatform {
  _AuthPlataforma() : super();
  UserPlatform? usuario;

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseAuthPlatform setInitialValues({
    PigeonUserDetails? currentUser,
    String? languageCode,
  }) =>
      this;
  @override
  UserPlatform? get currentUser => usuario;
  @override
  Stream<UserPlatform?> authStateChanges() => Stream.value(usuario);
  @override
  Stream<UserPlatform?> idTokenChanges() => Stream.value(usuario);
  @override
  Stream<UserPlatform?> userChanges() => Stream.value(usuario);
}

class _MultiFactor extends MultiFactorPlatform {
  _MultiFactor(super.auth);
}

class _UsuarioPlataforma extends UserPlatform {
  _UsuarioPlataforma(super.auth, super.multiFactor, super.user);
}

class _Strava implements StravaService {
  @override
  bool get hasPendingWebStravaLogin => false;
  @override
  void dispose() {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FeedRepo implements ConquestFeedRepository {
  _FeedRepo({required this.vacio});
  final bool vacio;
  @override
  Future<ConquestFeedPage> fetchPage({
    ConquestFeedCursor? cursor,
    int limit = 20,
  }) async =>
      ConquestFeedPage(items: vacio ? const [] : datos.feed, hasMore: false);
  @override
  Future<List<ConquestFeedItem>> fetchStories({
    int limit = 20,
    String? userId,
  }) async =>
      vacio ? const [] : datos.historias;
  @override
  Future<ConquestFeedItem> fetchDetail(String postId) async =>
      datos.feed.firstWhere((p) => p.post.id == postId);
}

class CarreraFija extends RunNotifier {
  CarreraFija(this.estado);
  final RunState estado;
  @override
  RunState build() => estado;
  @override
  Future<void> startRun({
    required String notificationTitle,
    required String notificationText,
  }) async {}
  @override
  Future<void> stopRun() async {}
}

class _Geo extends GeolocatorPlatform {
  Position get _p => Position(
        latitude: datos.centro.latitude - 0.0006,
        longitude: datos.centro.longitude - 0.0008,
        timestamp: DateTime.now(),
        accuracy: 5,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async =>
      _p;
  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async =>
      _p;
  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      const Stream.empty();
}

// ── Mapa pintado ─────────────────────────────────────────────────────────────
class _MapaPintado extends GoogleMapsFlutterPlatform {
  @override
  Future<void> init(int mapId) async {}
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    final oscuro = (mapConfiguration.style ?? '').isNotEmpty;
    return LayoutBuilder(builder: (context, c) {
      final v = _Vista(widgetConfiguration.initialCameraPosition,
          mapConfiguration.padding ?? EdgeInsets.zero, c.biggest);
      return Stack(children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _PintorMapa(v, mapObjects, oscuro,
                mapConfiguration.buildingsEnabled ?? false),
          ),
        ),
        for (final m in mapObjects.markers)
          if (v.punto(m.position) case final p?)
            if (m.icon is BytesMapBitmap)
              Positioned(
                left: p.dx - _lado(m) / 2,
                top: p.dy - _lado(m) / 2,
                width: _lado(m),
                height: _lado(m),
                child: Image.memory(
                  (m.icon as BytesMapBitmap).byteData,
                  fit: BoxFit.contain,
                ),
              )
            else
              Positioned(
                left: p.dx - 14,
                top: p.dy - 28,
                child: const Icon(Icons.location_on,
                    size: 28, color: Color(0xFF34C759)),
              ),
      ]);
    });
  }
}

// Iconos de 64, 264 y 132 px a densidad 3.
double _lado(Marker m) => switch (m.markerId.value) {
      'start' => 21,
      'me' => m.icon is BytesMapBitmap ? 88 : 44,
      _ => 44,
    };

/// Cámara con rumbo e inclinación, como la de los mapas de verdad.
class _Vista {
  _Vista(this.cam, EdgeInsets tapado, Size tam)
      : centro = tapado.deflateRect(Offset.zero & tam).center,
        foco = tam.height * 1.3,
        esc = math.pow(2, cam.zoom) /
            (156543.03392 * math.cos(cam.target.latitude * math.pi / 180));
  final CameraPosition cam;
  final Offset centro;
  final double foco;
  final double esc; // px por metro

  Offset metros(LatLng g) => Offset(
        (g.longitude - cam.target.longitude) *
            111320 *
            math.cos(cam.target.latitude * math.pi / 180),
        (g.latitude - cam.target.latitude) * 111320,
      );

  Offset? punto(LatLng g) => proyecta(metros(g));

  /// De metros (este, norte, altura) a pantalla; null si queda tras la cámara.
  Offset? proyecta(Offset m, [double alto = 0]) {
    final r = cam.bearing * math.pi / 180, t = cam.tilt * math.pi / 180;
    final x = (m.dx * math.cos(r) - m.dy * math.sin(r)) * esc;
    final y = (m.dx * math.sin(r) + m.dy * math.cos(r)) * esc;
    final z = alto * esc;
    final prof = foco + y * math.sin(t) - z * math.cos(t);
    if (prof < foco * 0.25) return null;
    final s = foco / prof;
    return centro + Offset(x * s, -(y * math.cos(t) + z * math.sin(t)) * s);
  }

  Path? poligono(List<Offset> pts, [double alto = 0]) {
    final out = [for (final q in pts) proyecta(q, alto)];
    if (out.contains(null)) return null;
    return Path()..addPolygon(out.cast<Offset>(), true);
  }
}

class _PintorMapa extends CustomPainter {
  _PintorMapa(this.v, this.o, this.oscuro, this.relieve);
  final _Vista v;
  final MapObjects o;
  final bool oscuro;
  final bool relieve;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(
        oscuro ? const Color(0xFF26262A) : Colors.white, BlendMode.src);
    final suelo = Paint()
      ..color = oscuro ? const Color(0xFF0E0E10) : const Color(0xFFE9E6DF);
    final tejado = Paint()..color = const Color(0xFF19191D);
    final pared = Paint()..color = const Color(0xFF141417);
    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF34343A);
    // Manzanas de 92 x 74 m, giradas y ancladas al terreno.
    const px = 92.0, py = 74.0;
    final alcance = size.longestSide / v.esc * (v.cam.tilt > 0 ? 1.6 : 0.8);
    Offset gira(double x, double y) => Offset(
        x * math.cos(.21) - y * math.sin(.21),
        x * math.sin(.21) + y * math.cos(.21));
    final base = v.metros(const LatLng(40.4168, -3.7038));
    final ci = (-base.dx / px).round(), cj = (-base.dy / py).round();
    final n = (alcance / py).ceil() + 1;
    final altos = <(double, List<Offset>, double)>[];
    for (var i = ci - n; i <= ci + n; i++) {
      for (var j = cj - n; j <= cj + n; j++) {
        List<Offset> caja(double a, double b, double c, double d) => [
              base + gira(i * px + a, j * py + b),
              base + gira(i * px + c, j * py + b),
              base + gira(i * px + c, j * py + d),
              base + gira(i * px + a, j * py + d),
            ];
        final ancho = i % 4 == 0 ? 9.0 : 4.5;
        final path = v.poligono(caja(ancho, 4.5, px - 4.5, py - 4.5));
        if (path == null) continue;
        canvas.drawPath(path, suelo);
        if (!relieve || v.cam.zoom < 17 || (i * 7 + j * 3) % 11 == 0) continue;
        for (var k = 0; k < 4; k++) {
          final a = ancho + 3 + (k % 2) * 40, b = 8.0 + (k ~/ 2) * 32;
          final q = caja(a, b, a + 36, b + 27);
          final lejos = v.proyecta(q[0])?.dy;
          if (lejos == null) continue;
          altos.add((lejos, q, 9.0 + ((i * 5 + j * 11 + k * 3) % 6) * 3));
        }
      }
    }
    void zonas() {
      for (final g in o.polygons) {
        final path = v.poligono([for (final q in g.points) v.metros(q)]);
        if (path == null) continue;
        canvas.drawPath(path, Paint()..color = g.fillColor);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = g.strokeWidth.toDouble()
            ..strokeJoin = StrokeJoin.round
            ..color = g.strokeColor,
        );
      }
    }

    // De lejos a cerca, para que los de delante tapen.
    altos.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, q, h) in altos) {
      final arriba = [for (final e in q) v.proyecta(e, h)];
      final abajo = [for (final e in q) v.proyecta(e)];
      if (arriba.contains(null) || abajo.contains(null)) continue;
      for (var k = 0; k < 4; k++) {
        final m = (k + 1) % 4;
        canvas.drawPath(
            Path()
              ..addPolygon(
                  [abajo[k]!, abajo[m]!, arriba[m]!, arriba[k]!], true),
            pared);
      }
      final techo = Path()..addPolygon(arriba.cast<Offset>(), true);
      canvas
        ..drawPath(techo, tejado)
        ..drawPath(techo, borde);
    }
    zonas();
    final lineas = o.polylines.toList()
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
    for (final l in lineas) {
      final pincel = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = l.width.toDouble()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = l.color;
      final path = Path();
      var sigue = false;
      for (var i = 0; i + 1 < l.points.length; i++) {
        final a = v.metros(l.points[i]), b = v.metros(l.points[i + 1]);
        final pasos = math.max(1, ((b - a).distance / 4).ceil());
        for (var k = 0; k <= pasos; k++) {
          final q = v.proyecta(Offset.lerp(a, b, k / pasos)!);
          if (q == null) {
            sigue = false;
          } else if (sigue) {
            path.lineTo(q.dx, q.dy);
          } else {
            path.moveTo(q.dx, q.dy);
            sigue = true;
          }
        }
      }
      if (l.patterns.isEmpty) {
        canvas.drawPath(path, pincel);
      } else {
        for (final m in path.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 12 + l.width) {
            canvas.drawCircle(m.getTangentForOffset(d)!.position, l.width / 2,
                Paint()..color = l.color);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// ── Preparación ──────────────────────────────────────────────────────────────
final _auth = _AuthPlataforma();

Future<void> _fuente(String familia, List<String> rutas) async {
  final l = FontLoader(familia);
  for (final r in rutas) {
    final f = File(r);
    if (!f.existsSync()) return;
    l.addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await l.load();
}

Future<void> prepararArnes() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  await Firebase.initializeApp();
  FirebaseAuthPlatform.instance = _auth;
  _auth.usuario = _UsuarioPlataforma(
    _auth,
    _MultiFactor(_auth),
    PigeonUserDetails(
      userInfo: PigeonUserInfo(
        uid: datos.yo,
        email: 'lola@ejemplo.test',
        displayName: 'Lola Marín',
        isAnonymous: false,
        isEmailVerified: true,
      ),
      providerData: const [],
    ),
  );
  GoogleMapsFlutterPlatform.instance = _MapaPintado();
  GeolocatorPlatform.instance = _Geo();
  PackageInfo.setMockInitialValues(
    appName: 'Trazos',
    packageName: 'com.ejemplo.trazos',
    version: '1.0.34',
    buildNumber: '43',
    buildSignature: '',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (c) async => c.method == 'requestPermissions'
        ? {for (final i in c.arguments as List) i: 1}
        : 1,
  );

  final flutter = Platform.environment['FLUTTER_ROOT'] ?? 'C:/dev/flutter';
  await _fuente('MaterialIcons', [
    '$flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  ]);
  await _fuente('Archivo', ['assets/fonts/Archivo-VF.ttf']);
}

List<Override> dobles({
  UserModel? perfil,
  RunState? carrera,
  bool vacio = false,
  bool sesion = true,
}) =>
    [
      authStateProvider
          .overrideWith((_) => Stream.value(sesion ? _Usuario() : null)),
      userProfileProvider
          .overrideWith((_) => Stream.value(perfil ?? datos.usuario)),
      stravaServiceProvider.overrideWithValue(_Strava()),
      analyticsServiceProvider.overrideWithValue(const NoopAnalyticsService()),
      zonesProvider
          .overrideWith((_) => Stream.value(vacio ? const [] : datos.zonas)),
      soloRankingProvider.overrideWith(
          (_) => Stream.value(vacio ? const [] : datos.corredores)),
      clubRankingProvider
          .overrideWith((_) => Stream.value(vacio ? const [] : datos.clubes)),
      clubProvider.overrideWith((_, __) => Stream.value(datos.club)),
      runnerProgressProvider.overrideWith((_) => Stream.value(datos.progreso)),
      myConquestsProvider
          .overrideWith((_) => Stream.value(const <ZoneConquest>[])),
      myPostsProvider.overrideWith((_) => Stream.value(vacio
          ? const []
          : [
              for (final p in datos.feed)
                if (p.post.userId == datos.yo) p.post,
            ])),
      conquestFeedRepositoryProvider.overrideWithValue(_FeedRepo(vacio: vacio)),
      myConquestReactionProvider.overrideWith((_, __) => Stream.value(null)),
      conquestCommentsProvider.overrideWith(
          (_, __) => Stream.value(vacio ? const [] : datos.comentarios)),
      storyViewCountProvider.overrideWith((_, __) => 0),
      publicEventsProvider
          .overrideWith((_) => Stream.value(vacio ? const [] : datos.eventos)),
      clubEventsProvider.overrideWith(
          (_, __) => Stream.value(vacio ? const [] : datos.eventos)),
      announcementsProvider
          .overrideWith((_) => Stream.value(vacio ? const [] : datos.anuncios)),
      clubMessagesProvider.overrideWith(
          (_, __) => Stream.value(vacio ? const [] : datos.mensajes)),
      shoesProvider.overrideWith(
          (_) => Stream.value(vacio ? const [] : datos.zapatillas)),
      myConnectionsProvider.overrideWith(
          (_) => Stream.value(vacio ? const [] : datos.conexiones)),
      socialPrivacyProvider.overrideWith(
          (_) => Stream.value(SocialPrivacy(discoverable: !vacio))),
      suggestionsProvider.overrideWith((_) async =>
          vacio ? const [] : [datos.corredores[2], datos.corredores[4]]),
      discoverableRunnersProvider
          .overrideWith((_) async => vacio ? const [] : datos.corredores),
      userModelProvider.overrideWith((_, id) async => datos.corredor(id)),
      runnerIsPrivateProvider.overrideWith((_, __) async => false),
      runnerStoriesProvider.overrideWith((_, __) async => datos.historias),
      followStatusProvider
          .overrideWith((_, __) => Stream.value(FollowStatus.none)),
      followerCountProvider.overrideWith((_, __) async => 128),
      followingCountProvider.overrideWith((_, __) async => 74),
      followersProvider.overrideWith(
          (_, __) => Stream.value(vacio ? const [] : ['u1', 'u2', 'u3', 'u5'])),
      followingProvider.overrideWith(
          (_, __) => Stream.value(vacio ? const [] : ['u1', 'u6'])),
      myPendingRequestsProvider
          .overrideWith((_) => Stream.value(vacio ? const [] : ['u6', 'u7'])),
      if (carrera != null) runProvider.overrideWith(() => CarreraFija(carrera)),
    ];

final _tema = buildAppTheme();
final _marco = GlobalKey();

/// Deja correr E/S real (decodificar imágenes, cargar assets) entre frames.
Future<void> respirar(WidgetTester t, {int veces = 6, int ms = 90}) async {
  for (var i = 0; i < veces; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
    await t.pump(Duration(milliseconds: ms));
  }
}

Future<GoRouter> montar(
  WidgetTester t,
  String ruta, {
  List<Override>? overrides,
  Size tam = const Size(390, 844),
  double texto = 1,
  EdgeInsets margen = const EdgeInsets.only(top: 47, bottom: 34),
  Locale idioma = const Locale('es'),
  bool sinMovimiento = false,
}) async {
  // La caché guarda futuros del reloj falso del test anterior, que ya no acaban.
  rootBundle.clear();
  SharedPreferences.setMockInitialValues({
    'location_disclosure_accepted_v1': true,
    'onboarding_done': true,
  });
  t.view.physicalSize = tam * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final c = ProviderContainer(overrides: overrides ?? dobles());
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: ruta,
    routes: c.read(routerProvider).configuration.routes,
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: RepaintBoundary(
        key: _marco,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: _tema,
          locale: idioma,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: margen,
              viewPadding: margen,
              textScaler: TextScaler.linear(texto),
              disableAnimations: sinMovimiento,
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await respirar(t);
  return router;
}

Future<void> capturar(WidgetTester t, String nombre) async {
  if (carpetaCapturas.isEmpty) return;
  final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await t.runAsync(() async {
    final img = await b.toImage(pixelRatio: 2);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final f = File('$carpetaCapturas/$nombre.png');
    await f.parent.create(recursive: true);
    await f.writeAsBytes(data!.buffer.asUint8List());
    img.dispose();
  });
}

/// Desmonta y agota temporizadores pendientes (p. ej. el del splash).
Future<void> cerrar(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 6));
}
