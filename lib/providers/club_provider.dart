import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/club_model.dart';

/// Club en vivo. Vive en un provider (y no en un `StreamBuilder` dentro de
/// `build`) para no abrir una suscripción nueva en cada repintado.
final clubProvider =
    StreamProvider.autoDispose.family<ClubModel?, String>((ref, clubId) {
  return FirebaseFirestore.instance
      .collection('clubs')
      .doc(clubId)
      .withConverter<ClubModel>(
        fromFirestore: (s, _) => ClubModel.fromFirestore(s),
        toFirestore: (m, _) => m.toFirestore(),
      )
      .snapshots()
      .map((s) => s.data());
});
