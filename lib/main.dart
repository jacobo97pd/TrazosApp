import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'services/notification_service.dart';
import 'services/strava_service.dart';

// Manejador de mensajes FCM en background — debe ser top-level
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // TODO: mostrar notificación local si la app está en background/terminada
  debugPrint('FCM background: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Captura el ?code= del callback OAuth de Strava (web) ANTES de que el router
  // normalice la URL y lo borre. Imprescindible para cerrar el login.
  StravaService.captureWebStravaCallback();

  // Orientación solo portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Barra de estado transparente sobre el mapa
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
    ),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // El tracking en segundo plano lo gestiona geolocator con un foreground
  // service de localización (ver RunNotifier._locationSettings): el GPS sigue
  // registrando con la app en background o el móvil bloqueado.

  runApp(
    const ProviderScope(
      child: TrazosApp(),
    ),
  );
}

class TrazosApp extends ConsumerWidget {
  const TrazosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // Inicializa notificaciones push en cuanto haya usuario. Con `watch` (no
    // `listen`) también cubre el arranque en frío ya logueado; initialize() es
    // idempotente, así que los rebuilds no la relanzan.
    final authenticated = ref.watch(authStateProvider).valueOrNull != null;
    final profileReady =
        authenticated && ref.watch(userProfileProvider).valueOrNull != null;

    return MaterialApp.router(
      title: 'Trazos',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      // Idioma automático según el dispositivo: español si el móvil está en
      // español; inglés en cualquier otro caso.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supported) =>
          locale?.languageCode == 'es'
              ? const Locale('es')
              : const Locale('en'),
      builder: (context, child) {
        if (profileReady) {
          NotificationService.initialize(
            languageCode: Localizations.localeOf(context).languageCode,
          );
        }
        // Respeta el tamaño de texto del sistema hasta 1,3x, que es lo que las
        // pantallas aguantan sin cortar nada (ver test/visual).
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler:
                MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
