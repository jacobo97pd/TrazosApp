// Capturas de todas las pantallas con datos ficticios.
//
//   flutter test test/visual --dart-define=CAPTURAS=docs/design/rediseno-trazo/despues
//
// Sin CAPTURAS no escribe nada: sirve de red de seguridad contra desbordes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runrace/progression/achievement_catalog.dart';
import 'package:runrace/progression/runner_progress.dart';
import 'package:runrace/progression/runner_star_calculator.dart';
import 'package:runrace/screens/blocked_runners_screen.dart';
import 'package:runrace/screens/create_post_sheet.dart';
import 'package:runrace/services/zone_capture_service.dart';
import 'package:runrace/widgets/celebration_sheet.dart';
import 'package:runrace/widgets/conquest_comments_sheet.dart';
import 'package:runrace/widgets/conquest_report_sheet.dart';

import 'arnes.dart';
import 'datos.dart' as datos;

typedef Accion = Future<void> Function(WidgetTester t);

void main() {
  setUpAll(prepararArnes);

  void pantalla(
    String nombre,
    String ruta, {
    List<Override> Function()? con,
    Size tam = const Size(390, 844),
    double texto = 1,
    Locale idioma = const Locale('es'),
    bool quieto = false,
    Accion? accion,
  }) {
    testWidgets(nombre, (t) async {
      await montar(t, ruta,
          overrides: con?.call(),
          tam: tam,
          texto: texto,
          idioma: idioma,
          sinMovimiento: quieto);
      if (accion != null) {
        await accion(t);
        await respirar(t);
      }
      await capturar(t, nombre);
      await cerrar(t);
    });
  }

  BuildContext ctx(WidgetTester t) => t.element(find.byType(Scaffold).last);

  Future<void> pagina(WidgetTester t, int n) async {
    for (var i = 0; i < n; i++) {
      await t.tap(find.byType(ElevatedButton).last);
      await respirar(t);
    }
  }

  // ── Entrada ────────────────────────────────────────────────────────────────
  pantalla('01-splash', '/', accion: (t) => respirar(t, veces: 8));
  pantalla('02-onboarding-1', '/onboarding');
  pantalla('02-onboarding-2', '/onboarding', accion: (t) => pagina(t, 1));
  pantalla('02-onboarding-3', '/onboarding', accion: (t) => pagina(t, 2));
  pantalla('03-auth', '/auth', con: () => dobles(sesion: false));
  pantalla('03-auth-registro', '/auth',
      con: () => dobles(sesion: false),
      accion: (t) async {
        final f = find.byKey(const Key('auth-cambiar-modo'));
        final b = f.evaluate().isNotEmpty ? f : find.byType(TextButton).last;
        await t.ensureVisible(b);
        await t.tap(b);
      });

  // ── Mapa y carrera ─────────────────────────────────────────────────────────
  pantalla('04-mapa', '/home/map');
  pantalla('04-mapa-sin-zonas', '/home/map',
      con: () => dobles(perfil: datos.usuarioSinClub, vacio: true));
  pantalla('05-carrera-inicio', '/run',
      con: () => dobles(carrera: datos.carreraInicio()));
  pantalla('05-carrera-cierre', '/run',
      con: () => dobles(carrera: datos.carreraCierre()));
  pantalla('05-carrera-pausa', '/run',
      con: () =>
          dobles(carrera: datos.carreraCierre().copyWith(isPaused: true)));
  pantalla('05-carrera-sin-movimiento', '/run',
      con: () => dobles(carrera: datos.carreraCierre()), quieto: true);
  pantalla('05-carrera-capturando', '/run',
      con: () => dobles(carrera: datos.carreraCapturando()));
  pantalla('06-captura', '/run',
      con: () => dobles(carrera: datos.carreraFin(ZoneCaptureResult.success)),
      accion: (t) => respirar(t, veces: 14));
  pantalla('06-captura-fallida', '/run',
      con: () =>
          dobles(carrera: datos.carreraFin(ZoneCaptureResult.areaTooSmall)));

  pantalla('05-carrera-terminar', '/run',
      con: () => dobles(carrera: datos.carreraCierre()),
      accion: (t) => t.tap(find.text('Finalizar')));
  // Con movimiento reducido, el final se ve en el primer fotograma.
  pantalla('06-captura-sin-movimiento', '/run',
      con: () => dobles(carrera: datos.carreraFin(ZoneCaptureResult.success)),
      quieto: true);

  // ── Ranking ────────────────────────────────────────────────────────────────
  pantalla('07-ranking-clubes', '/home/ranking');
  pantalla('07-ranking-solos', '/home/ranking',
      accion: (t) => t.tap(find.text('Solos')));
  pantalla('07-ranking-vacio', '/home/ranking', con: () => dobles(vacio: true));

  // ── Perfil ─────────────────────────────────────────────────────────────────
  pantalla('08-perfil', '/home/profile');
  pantalla('08-perfil-entero', '/home/profile', tam: const Size(390, 2300));

  pantalla('08-medallas', '/home/profile',
      accion: (t) => t.tap(find.text('Ver todo')));
  pantalla('08-medalla', '/home/profile',
      accion: (t) => t.tap(find.text('Media maratón')));

  // ── Club ───────────────────────────────────────────────────────────────────
  pantalla('09-club', '/home/club');
  pantalla('09-club-sin-club', '/home/club',
      con: () => dobles(perfil: datos.usuarioSinClub));
  pantalla('09-club-chat', '/club/chat');
  pantalla('09-club-chat-vacio', '/club/chat', con: () => dobles(vacio: true));
  pantalla('09-club-eventos', '/club/events');
  pantalla('09-club-eventos-vacio', '/club/events',
      con: () => dobles(vacio: true));
  pantalla('09-club-crear-evento', '/club/events/new');

  // ── Comunidad ──────────────────────────────────────────────────────────────
  pantalla('10-comunidad', '/home/board');
  pantalla('10-comunidad-vacia', '/home/board', con: () => dobles(vacio: true));
  pantalla('10-comunidad-tablon', '/home/board',
      accion: (t) => t.tap(find.text('Tablón')));
  pantalla('10-comunidad-tablon-vacio', '/home/board',
      con: () => dobles(vacio: true),
      accion: (t) => t.tap(find.text('Tablón')));
  pantalla('10-mis-conquistas', '/conquests/mine');
  pantalla('10-mis-conquistas-vacio', '/conquests/mine',
      con: () => dobles(vacio: true));
  pantalla('10-conquista-detalle', '/conquests/p1');

  // ── Retos y zapatillas ─────────────────────────────────────────────────────
  pantalla('11-retos', '/challenges');
  pantalla('11-retos-celebracion', '/challenges', accion: (t) async {
    showCelebration(
      ctx(t),
      CelebrationSummary(
        xpGained: 300,
        leveledUp: true,
        fromLevel: 5,
        toLevel: 6,
        fromStar: const RunnerStarCalculator().forLevel(5),
        toStar: const RunnerStarCalculator().forLevel(6),
        newAchievements: [
          kAchievementsCatalog.firstWhere((a) => a.id == 'distance.km_100'),
          kAchievementsCatalog.firstWhere((a) => a.id == 'distance.marathon'),
        ],
      ),
    );
    await respirar(t, veces: 10);
  });
  pantalla('12-zapatillas', '/shoes');
  pantalla('12-zapatillas-vacio', '/shoes', con: () => dobles(vacio: true));

  // ── Corredores ─────────────────────────────────────────────────────────────
  pantalla('13-corredores', '/corredores');
  pantalla('13-corredores-vacio', '/corredores',
      con: () => dobles(vacio: true));
  pantalla('13-corredor-perfil', '/runner/u1');
  pantalla('13-seguidores', '/follows/u1');
  pantalla('13-seguidores-vacio', '/follows/u1',
      con: () => dobles(vacio: true));
  pantalla('13-solicitudes', '/follow-requests');
  pantalla('13-bloqueados-vacio', '/settings',
      con: () => dobles(vacio: true),
      accion: (t) async {
        Navigator.of(ctx(t)).push(
          MaterialPageRoute<void>(builder: (_) => const BlockedRunnersScreen()),
        );
      });
  pantalla('13-bloqueados', '/settings', accion: (t) async {
    Navigator.of(ctx(t)).push(
      MaterialPageRoute<void>(builder: (_) => const BlockedRunnersScreen()),
    );
  });

  // ── Ajustes y hojas ────────────────────────────────────────────────────────
  pantalla('14-ajustes', '/settings');
  pantalla('15-hoja-publicar', '/settings', accion: (t) async {
    showCreatePostSheet(ctx(t),
        const ConquestContext(distanceMeters: 5210, durationSeconds: 1739));
  });
  pantalla('15-hoja-comentarios', '/settings', accion: (t) async {
    showConquestCommentsSheet(ctx(t), postId: 'p1', postOwnerId: 'u1');
  });
  pantalla('15-hoja-comentarios-vacia', '/settings',
      con: () => dobles(vacio: true),
      accion: (t) async {
        showConquestCommentsSheet(ctx(t), postId: 'p1', postOwnerId: 'u1');
      });
  pantalla('15-hoja-denunciar', '/settings', accion: (t) async {
    showConquestReportSheet(ctx(t), postId: 'p1');
  });

  // ── Pantalla estrecha con texto grande ─────────────────────────────────────
  const estrecha = Size(320, 640);
  for (final (n, r, con) in <(String, String, List<Override> Function()?)>[
    ('onboarding', '/onboarding', null),
    ('auth', '/auth', () => dobles(sesion: false)),
    ('mapa', '/home/map', null),
    ('carrera', '/run', () => dobles(carrera: datos.carreraCierre())),
    (
      'captura',
      '/run',
      () => dobles(carrera: datos.carreraFin(ZoneCaptureResult.success))
    ),
    ('ranking', '/home/ranking', null),
    ('perfil', '/home/profile', null),
    ('club', '/home/club', null),
    ('comunidad', '/home/board', null),
    ('retos', '/challenges', null),
    ('zapatillas', '/shoes', null),
    ('corredores', '/corredores', null),
    ('eventos', '/club/events', null),
    ('ajustes', '/settings', null),
  ]) {
    // El recuento de la conquista tarda: se captura ya terminado.
    final Accion? fin = n == 'captura' ? (t) => respirar(t, veces: 30) : null;
    pantalla('320-$n', r, con: con, tam: estrecha, texto: 1.3, accion: fin);
    pantalla('320-en-$n', r,
        con: con,
        tam: estrecha,
        texto: 1.3,
        idioma: const Locale('en'),
        accion: fin);
  }
}
