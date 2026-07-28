import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../conquest/image_sanitization_service.dart';
import '../models/event_model.dart';

final _events = FirebaseFirestore.instance.collection('events');

List<EventModel> _parseSorted(QuerySnapshot<Map<String, dynamic>> snap) {
  final list = snap.docs
      .map((d) => EventModel.fromFirestore(
          d as DocumentSnapshot<Map<String, dynamic>>))
      .toList();
  // Orden en cliente (por fecha asc) para no exigir índices compuestos.
  list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return list;
}

// Eventos de un club concreto.
final clubEventsProvider =
    StreamProvider.autoDispose.family<List<EventModel>, String>((ref, clubId) {
  return _events.where('clubId', isEqualTo: clubId).snapshots().map(_parseSorted);
});

// Eventos públicos (para el tablón general).
final publicEventsProvider =
    StreamProvider.autoDispose<List<EventModel>>((ref) {
  return _events.where('isPublic', isEqualTo: true).snapshots().map(_parseSorted);
});

// ── Acciones sobre eventos ────────────────────────────────────────────────────
class EventsService {
  EventsService._();

  static Future<void> create({
    required String clubId,
    required String clubName,
    required String title,
    required String location,
    required DateTime dateTime,
    required String notes,
    required bool isPublic,
    required String creatorUid,
    required String creatorName,
    String? imageUrl,
    String? imageStoragePath,
  }) {
    final model = EventModel(
      id:        '',
      clubId:    clubId,
      clubName:  clubName,
      title:     title,
      location:  location,
      dateTime:  dateTime,
      createdBy: creatorUid,
      notes:     notes,
      isPublic:  isPublic,
      attendees: {creatorUid: creatorName}, // el creador se apunta automáticamente
      imageUrl:         imageUrl,
      imageStoragePath: imageStoragePath,
    );
    return _events.add(model.toFirestore());
  }

  static Future<void> join(EventModel e, String uid, String name) =>
      _events.doc(e.id).update({'attendees.$uid': name});

  static Future<void> leave(EventModel e, String uid) =>
      _events.doc(e.id).update({'attendees.$uid': FieldValue.delete()});

  // Sube (saneada, sin EXIF) la portada del evento y devuelve url + ruta.
  static Future<({String url, String path})> uploadImage({
    required String uid,
    required Uint8List bytes,
  }) async {
    final sanitized = const ImageSanitizationService().sanitize(bytes);
    final path = 'event_media/$uid/${const Uuid().v4()}.jpg';
    final ref = FirebaseStorage.instance.ref(path);
    await ref.putData(
      sanitized.bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return (url: await ref.getDownloadURL(), path: path);
  }

  // Borra el evento y, si tenía portada, también la imagen de Storage.
  static Future<void> delete(EventModel e) async {
    final path = e.imageStoragePath;
    if (path != null && path.isNotEmpty) {
      try {
        await FirebaseStorage.instance.ref(path).delete();
      } catch (_) {
        // La imagen puede no existir; no bloquea el borrado del evento.
      }
    }
    await _events.doc(e.id).delete();
  }
}
