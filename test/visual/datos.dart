// Datos FICTICIOS para el arnés visual. Ninguna persona, club o ruta es real.
import 'dart:convert';
import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:runrace/conquest/conquest_feed.dart';
import 'package:runrace/conquest/conquest_interaction.dart';
import 'package:runrace/conquest/conquest_post.dart';
import 'package:runrace/models/announcement_model.dart';
import 'package:runrace/models/chat_message.dart';
import 'package:runrace/models/club_model.dart';
import 'package:runrace/models/event_model.dart';
import 'package:runrace/models/user_model.dart';
import 'package:runrace/models/zone_model.dart';
import 'package:runrace/progression/runner_progress.dart';
import 'package:runrace/providers/run_provider.dart';
import 'package:runrace/services/zone_capture_service.dart';
import 'package:runrace/shoes/running_shoe.dart';
import 'package:runrace/social/runner_connection.dart';

const yo = 'u-yo';
const centro = LatLng(40.4168, -3.7038);
final DateTime ahora = DateTime.now();

UserModel _u(String id, String n, int nivel, double km, double m2, int zonas) =>
    UserModel(
      uid: id,
      displayName: n,
      email: '$id@ejemplo.test',
      level: nivel,
      totalKm: km,
      totalAreaM2: m2,
      capturedZones: List.generate(zonas, (i) => '$id-z$i'),
    );

final usuario = UserModel(
  uid: yo,
  displayName: 'Lola Marín',
  email: 'lola@ejemplo.test',
  level: 8,
  totalKm: 143.6,
  totalAreaM2: 412000,
  capturedZones: List.generate(12, (i) => 'z$i'),
  clubId: 'c1',
  stravaConnected: true,
  stravaId: '000000',
);

const usuarioSinClub = UserModel(
  uid: yo,
  displayName: 'Lola Marín',
  email: 'lola@ejemplo.test',
);

final corredores = <UserModel>[
  _u('u1', 'Bruno Ferrer', 14, 312.4, 1284000, 31),
  _u('u2', 'Inés Quiroga', 12, 268.9, 963000, 24),
  _u('u3', 'Teo Aldana', 11, 251.2, 618000, 19),
  usuario,
  _u('u5', 'Maximiliano Etxeberria Santamaría', 7, 98.1, 288000, 9),
  _u('u6', 'Noa Pastor', 6, 87.5, 141000, 6),
  _u('u7', 'Iker Solana', 4, 41.3, 36500, 3),
  _u('u8', 'Vega Lozano', 2, 12.7, 4300, 1),
];

UserModel? corredor(String id) =>
    corredores.where((u) => u.uid == id).firstOrNull;

final club = ClubModel(
  id: 'c1',
  name: 'Zancada Sur',
  city: 'Madrid',
  adminId: yo,
  inviteCode: 'ZS4K9P',
  members: List.generate(18, (i) => 'u$i'),
  totalZones: 46,
  totalKm: 1287.4,
);

final clubes = <ClubModel>[
  const ClubModel(
    id: 'c2',
    name: 'Ronda Norte',
    city: 'Madrid',
    adminId: 'u1',
    inviteCode: 'X',
    members: ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i'],
    totalZones: 71,
    totalKm: 1904.2,
  ),
  club,
  const ClubModel(
    id: 'c3',
    name: 'Asfalto y Café',
    city: 'Getafe',
    adminId: 'u2',
    inviteCode: 'X',
    members: ['a', 'b', 'c', 'd'],
    totalZones: 28,
    totalKm: 744,
  ),
  const ClubModel(
    id: 'c4',
    name: 'Las Tortugas',
    city: 'Leganés',
    adminId: 'u3',
    inviteCode: 'X',
    members: ['a'],
    totalZones: 9,
    totalKm: 201.5,
  ),
];

// ── Zonas ────────────────────────────────────────────────────────────────────
// Desplazamientos en metros (este, norte) desde el centro.
LatLng _m(double e, double n) => LatLng(
      centro.latitude + n / 111320,
      centro.longitude +
          e / (111320 * math.cos(centro.latitude * math.pi / 180)),
    );

String _geo(List<(double, double)> pts) {
  final ring = [for (final p in pts) _m(p.$1, p.$2)];
  ring.add(ring.first);
  return jsonEncode({
    'type': 'Polygon',
    'coordinates': [
      [
        for (final c in ring) [c.longitude, c.latitude],
      ],
    ],
  });
}

final zonas = <ZoneModel>[
  ZoneModel(
    id: 'z-mia',
    geometryJson: _geo(const [
      (-310, 60), (-150, 190), (60, 160), (150, 20), (90, -130), //
      (-90, -170), (-280, -90),
    ]),
    ownerId: yo,
    ownerName: 'Lola Marín',
    ownerType: OwnerType.solo,
    areaM2: 118000,
    expiresAt: ahora.add(const Duration(days: 12)),
  ),
  ZoneModel(
    id: 'z-rival',
    geometryJson: _geo(const [
      (190, 330), (420, 380), (560, 210), (420, 60), (230, 90), //
    ]),
    ownerId: 'u1',
    ownerName: 'Bruno Ferrer',
    ownerType: OwnerType.solo,
    areaM2: 84000,
    expiresAt: ahora.add(const Duration(days: 20)),
  ),
  ZoneModel(
    id: 'z-club',
    geometryJson: _geo(const [
      (-520, -260), (-300, -210), (-210, -390), (-330, -560), (-560, -470), //
    ]),
    ownerId: 'u2',
    ownerName: 'Inés Quiroga',
    ownerType: OwnerType.club,
    areaM2: 76000,
    expiresAt: ahora.add(const Duration(days: 9)),
  ),
  ZoneModel(
    id: 'z-caduca',
    geometryJson: _geo(const [
      (120, -300), (330, -250), (380, -450), (210, -540), (90, -430), //
    ]),
    ownerId: 'u3',
    ownerName: 'Teo Aldana',
    ownerType: OwnerType.solo,
    areaM2: 41000,
    expiresAt: ahora.add(const Duration(hours: 9)),
  ),
];

// ── Carrera ──────────────────────────────────────────────────────────────────
List<LatLng> _ruta(double fraccion) {
  const vert = <(double, double)>[
    (0, 0), (-10, 130), (-150, 210), (-260, 120), (-300, -40), //
    (-210, -190), (-60, -230), (60, -150), (45, -30), (0, 0),
  ];
  final out = <LatLng>[];
  final tramos = vert.length - 1;
  final total = (tramos * 8 * fraccion).round();
  for (var i = 0; i <= total; i++) {
    final t = i / 8;
    final k = math.min(t.floor(), tramos - 1);
    final f = t - k;
    final a = vert[k], b = vert[k + 1];
    out.add(_m(a.$1 + (b.$1 - a.$1) * f, a.$2 + (b.$2 - a.$2) * f));
  }
  return out;
}

RunState carreraInicio() {
  final r = _ruta(0.22);
  return RunState(
    isRunning: true,
    route: r,
    currentPosition: r.last,
    distanceMeters: 312,
    durationSeconds: 107,
    distanceToStartMeters: 214,
  );
}

RunState carreraCierre() {
  final r = _ruta(0.86);
  return RunState(
    isRunning: true,
    route: r,
    currentPosition: r.last,
    distanceMeters: 4830,
    durationSeconds: 1604,
    distanceToStartMeters: 148,
  );
}

RunState carreraCapturando() {
  final r = _ruta(1);
  return RunState(
    isRunning: true,
    route: r,
    polygon: r,
    isPolygonClosed: true,
    isCapturing: true,
    currentPosition: r.last,
    distanceMeters: 5210,
    durationSeconds: 1739,
  );
}

RunState carreraFin(ZoneCaptureResult res) {
  final r = _ruta(1);
  return RunState(
    isRunning: true,
    route: r,
    polygon: r,
    isPolygonClosed: true,
    currentPosition: r.last,
    distanceMeters: 5210,
    durationSeconds: 1739,
    captureResult: res,
    capturedAreaM2: res == ZoneCaptureResult.success ? 118400 : null,
  );
}

// ── Social ───────────────────────────────────────────────────────────────────
ConquestFeedItem _post(
  String id,
  String uid,
  String nombre,
  String texto,
  Duration hace, {
  double km = 0,
  int seg = 0,
  int likes = 0,
  int aplausos = 0,
  int comentarios = 0,
  bool historia = false,
  ReactionType? mia,
  String zona = 'Territorio',
}) =>
    ConquestFeedItem(
      post: ConquestPost(
        id: id,
        userId: uid,
        type: ConquestType.zoneConquest,
        visibility: ConquestVisibility.public,
        createdAt: ahora.subtract(hace),
        caption: texto,
        zoneNameSnapshot: zona,
        distanceSnapshot: km * 1000,
        durationSnapshot: seg,
        likesCount: likes,
        applauseCount: aplausos,
        commentsCount: comentarios,
        expiresAt: historia ? ahora.add(const Duration(hours: 8)) : null,
      ),
      author: ConquestAuthor(userId: uid, displayName: nombre),
      myReaction: mia,
    );

final feed = <ConquestFeedItem>[
  _post(
      'p1',
      'u1',
      'Bruno Ferrer',
      'Vuelta larga por el río. El último tramo, a oscuras.',
      const Duration(hours: 2),
      km: 8.4,
      seg: 2520,
      likes: 23,
      aplausos: 9,
      comentarios: 4,
      mia: ReactionType.like),
  _post('p2', yo, 'Lola Marín', 'Mi barrio, cerrado antes de desayunar.',
      const Duration(hours: 7),
      km: 5.2, seg: 1739, likes: 14, aplausos: 6, comentarios: 2),
  _post('p3', 'u2', 'Inés Quiroga', '', const Duration(days: 1),
      km: 11.1, seg: 3480, likes: 41, aplausos: 17, comentarios: 8),
];

final historias = <ConquestFeedItem>[
  _post('h1', 'u3', 'Teo Aldana', '', const Duration(hours: 1),
      km: 9.6, seg: 3010, historia: true),
  _post('h2', 'u6', 'Noa Pastor', '', const Duration(hours: 3),
      km: 4.1, seg: 1390, historia: true),
  _post('h3', 'u5', 'Maximiliano Etxeberria', '', const Duration(hours: 5),
      km: 16.2, seg: 5240, historia: true),
];

final comentarios = <ConquestComment>[
  ConquestComment(
      id: 'k1',
      postId: 'p1',
      authorId: 'u2',
      authorName: 'Inés Quiroga',
      text: 'Ese cerco me ha quitado media manzana. Vuelvo el jueves.',
      createdAt: ahora.subtract(const Duration(minutes: 48))),
  ConquestComment(
      id: 'k2',
      postId: 'p1',
      authorId: yo,
      authorName: 'Lola Marín',
      text: 'Ritmazo.',
      createdAt: ahora.subtract(const Duration(minutes: 20))),
];

final eventos = <EventModel>[
  EventModel(
    id: 'e1',
    clubId: 'c1',
    clubName: 'Zancada Sur',
    title: 'Cerco nocturno por Madrid Río',
    location: 'Puente de Toledo',
    dateTime: ahora.add(const Duration(days: 2)),
    createdBy: yo,
    notes: 'Ritmo tranquilo, 6 km. Lleva luz.',
    isPublic: true,
    attendees: const {
      yo: 'Lola Marín',
      'u1': 'Bruno Ferrer',
      'u2': 'Inés Quiroga',
      'u3': 'Teo Aldana',
      'u6': 'Noa Pastor',
    },
  ),
  EventModel(
    id: 'e2',
    clubId: 'c2',
    clubName: 'Ronda Norte',
    title: 'Series en la pista',
    location: 'Polideportivo municipal',
    dateTime: ahora.add(const Duration(days: 5)),
    createdBy: 'u1',
    isPublic: true,
    attendees: const {'u1': 'Bruno Ferrer'},
  ),
];

final anuncios = <AnnouncementModel>[
  const AnnouncementModel(
    id: 'a1',
    title: 'Nueva semana, nuevo mapa',
    body: 'Las zonas sin defender durante 30 días quedan libres.',
    type: AnnouncementType.aviso,
  ),
];

final mensajes = <ChatMessage>[
  const ChatMessage(
      id: 'm4', senderId: yo, senderName: 'Lola Marín', text: 'Voy con luz.'),
  const ChatMessage(
      id: 'm3',
      senderId: 'u1',
      senderName: 'Bruno Ferrer',
      text: 'A las ocho en el puente. Quien llegue tarde, corre detrás.'),
  const ChatMessage(
      id: 'm2', senderId: yo, senderName: 'Lola Marín', text: '¿Quedamos hoy?'),
  const ChatMessage(
      id: 'm1',
      senderId: 'u2',
      senderName: 'Inés Quiroga',
      text: 'Nos han quitado la zona del parque.'),
];

final progreso = RunnerProgress(
  totalXp: 1830,
  processedChallengeIds: const {'ch.km_5', 'ch.km_20'},
  achievementUnlockDates: {
    for (final id in const [
      'distance.first_km',
      'distance.first_5k',
      'distance.first_10k',
      'distance.km_100',
      'distance.half_marathon',
      'consistency.first_week',
      'consistency.streak_3',
      'exploration.first_street',
      'exploration.streets_100',
      'challenges.first',
      'conquest.first',
      'conquest.ten',
      'strava.first_import',
      'challenges.fifty',
      'exploration.first_country',
    ])
      id: ahora.subtract(const Duration(days: 9)),
  },
);

RunningShoe _z(String id, String marca, String modelo, double km,
        {bool principal = false, ShoeSource src = ShoeSource.strava}) =>
    RunningShoe(
      id: id,
      userId: yo,
      source: src,
      brand: marca,
      model: modelo,
      syncedDistanceMeters: km * 1000,
      isPrimary: principal,
      createdAt: ahora,
      updatedAt: ahora,
    );

final zapatillas = <RunningShoe>[
  _z('s1', 'Marca', 'Rodaje 3', 412, principal: true),
  _z('s2', 'Marca', 'Ritmo', 706),
  _z('s3', 'Marca', 'Montaña', 38, src: ShoeSource.manual),
];

RunnerConnection _c(String otro, ConnectionStatus st, {bool mio = false}) =>
    RunnerConnection(
      id: RunnerConnection.idFor(yo, otro),
      requesterUserId: mio ? yo : otro,
      recipientUserId: mio ? otro : yo,
      status: st,
      source: ConnectionSource.club,
      createdAt: ahora,
      updatedAt: ahora,
      blockedBy: st == ConnectionStatus.blocked ? yo : null,
    );

final conexiones = <RunnerConnection>[
  _c('u6', ConnectionStatus.pending),
  _c('u1', ConnectionStatus.accepted, mio: true),
  _c('u2', ConnectionStatus.accepted),
  _c('u8', ConnectionStatus.blocked, mio: true),
];
