import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/router.dart';
import '../l10n/app_localizations.dart';

class NotificationService {
  NotificationService._();

  // Los listeners se registran una sola vez, pero token/idioma se sincronizan
  // de nuevo si cambia el usuario o el idioma del sistema.
  static bool _listenersRegistered = false;
  static Future<void>? _listenersInitialization;
  static String? _lastSyncedUserId;
  static String? _lastSyncedLanguageCode;
  static String? _latestRequestedUserId;
  static String? _latestRequestedLanguageCode;
  static final Set<String> _syncsInFlight = <String>{};

  static Future<void> initialize({required String languageCode}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final resolvedLanguageCode = languageCode == 'es' ? 'es' : 'en';
    _latestRequestedUserId = uid;
    _latestRequestedLanguageCode = resolvedLanguageCode;

    if (_listenersRegistered &&
        uid == _lastSyncedUserId &&
        resolvedLanguageCode == _lastSyncedLanguageCode) {
      return;
    }

    final syncKey = '$uid:$resolvedLanguageCode';
    if (!_syncsInFlight.add(syncKey)) return;

    var completed = false;
    var becameStale = false;
    try {
      final messaging = FirebaseMessaging.instance;
      await _ensureListeners(messaging);

      // Guardar token FCM e idioma resuelto en el perfil que inició esta sync.
      final token = await messaging.getToken();
      await Future.wait([
        _saveTokenFor(uid, token),
        _saveLanguageCodeFor(uid, resolvedLanguageCode),
      ]);
      completed = true;

      becameStale = uid != _latestRequestedUserId ||
          resolvedLanguageCode != _latestRequestedLanguageCode;
      if (becameStale) {
        // Una sincronización más antigua pudo terminar después de la actual.
        _lastSyncedUserId = null;
        _lastSyncedLanguageCode = null;
      } else {
        _lastSyncedUserId = uid;
        _lastSyncedLanguageCode = resolvedLanguageCode;
      }
    } catch (error) {
      // Es best effort: al no marcarla como completada, un próximo rebuild
      // volverá a intentar la sincronización cuando haya conexión.
      debugPrint('Notification initialization failed: $error');
    } finally {
      _syncsInFlight.remove(syncKey);
      if (completed && becameStale) {
        final latestUserId = _latestRequestedUserId;
        final latestLanguageCode = _latestRequestedLanguageCode;
        final currentUserId = FirebaseAuth.instance.currentUser?.uid;
        if (latestUserId != null &&
            latestUserId == currentUserId &&
            latestLanguageCode != null &&
            !_syncsInFlight.contains('$latestUserId:$latestLanguageCode')) {
          unawaited(initialize(languageCode: latestLanguageCode));
        }
      }
    }
  }

  static Future<void> _ensureListeners(FirebaseMessaging messaging) async {
    if (_listenersRegistered) return;
    final currentInitialization = _listenersInitialization;
    if (currentInitialization != null) {
      await currentInitialization;
      return;
    }

    final initialization = _registerListeners(messaging);
    _listenersInitialization = initialization;
    try {
      await initialization;
      _listenersRegistered = true;
    } finally {
      if (identical(_listenersInitialization, initialization)) {
        _listenersInitialization = null;
      }
    }
  }

  static Future<void> _registerListeners(FirebaseMessaging messaging) async {
    // Pedir permiso (iOS / Android 13+).
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Completar primero las operaciones que pueden fallar para no duplicar
    // listeners si hay que reintentar la inicialización.
    final initial = await messaging.getInitialMessage();

    messaging.onTokenRefresh.listen(_saveToken);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    if (initial != null) {
      try {
        _handleNotificationTap(initial);
      } catch (error) {
        debugPrint('Initial notification navigation failed: $error');
      }
    }
  }

  static Future<void> _saveToken(String? token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _saveTokenFor(uid, token);
  }

  static Future<void> _saveTokenFor(String uid, String? token) async {
    if (token == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({'fcmToken': token});
  }

  static Future<void> _saveLanguageCodeFor(
    String uid,
    String languageCode,
  ) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'languageCode': languageCode == 'es' ? 'es' : 'en',
    });
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    // SnackBar in-app usando el contexto del navigator raíz
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;
    final l = AppLocalizations.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          notification.title ?? notification.body ?? l.newNotification,
        ),
        action: message.data.isNotEmpty
            ? SnackBarAction(
                label: l.view,
                onPressed: () => _navigateForData(message.data),
              )
            : null,
      ),
    );
  }

  static void _handleNotificationTap(RemoteMessage message) =>
      _navigateForData(message.data);

  // Navega a la pantalla correcta según data['type'] de la notificación.
  static void _navigateForData(Map<String, dynamic> data) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    switch (data['type']) {
      case 'zone_captured':
      case 'zone_expired':
      case 'zone_expiring':
      case 'territory_taken':
        context.go(AppRoutes.map);
      case 'club_joined':
      case 'club_invite':
        context.go(AppRoutes.club);
      case 'post_like':
      case 'post_comment':
        final postId = data['postId'] as String?;
        if (postId != null && postId.isNotEmpty) {
          context.push('${AppRoutes.conquests}/$postId');
        } else {
          context.go(AppRoutes.board);
        }
      case 'new_follower':
      case 'follow_accepted':
        final runnerId = data['runnerId'] as String?;
        if (runnerId != null && runnerId.isNotEmpty) {
          context.push('${AppRoutes.runner}/$runnerId');
        } else {
          context.go(AppRoutes.board);
        }
      case 'follow_request':
        context.push(AppRoutes.followRequests);
      default:
        context.go(AppRoutes.home);
    }
  }
}
