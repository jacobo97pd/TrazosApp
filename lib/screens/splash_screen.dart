import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../core/constants.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../services/strava_service.dart';
import '../widgets/trazo.dart';
import '../widgets/trazos_wordmark.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  bool _connectingStrava = false;

  Future<void> _navigate() async {
    final strava = ref.read(stravaServiceProvider);

    // Web: si volvemos del redirect OAuth de Strava, completa el login mostrando
    // feedback (la función puede tardar por cold start; sin feedback el usuario
    // cree que está colgado y refresca, gastando el code de un solo uso).
    if (strava.hasPendingWebStravaLogin) {
      setState(() => _connectingStrava = true);
      await strava.completeWebStravaLoginIfPending();
      if (!mounted) return;
    } else {
      // Splash normal con su animación
      await Future.delayed(const Duration(milliseconds: 2200));
      if (!mounted) return;
    }

    final prefs = await SharedPreferences.getInstance();
    final onboardingDone =
        prefs.getBool(AppConstants.prefOnboardingDone) ?? false;
    // currentUser refleja al instante el login con custom token de Strava
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    if (!mounted) return;
    if (isLoggedIn) {
      context.go(AppRoutes.map);
    } else if (_connectingStrava) {
      // El login de Strava falló (code caducado, error de red…)
      context.go(AppRoutes.auth);
    } else if (!onboardingDone) {
      context.go(AppRoutes.onboarding);
    } else {
      context.go(AppRoutes.auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TrazoQueSeCierra(size: 168),
                const SizedBox(height: 28),
                const TrazosWordmark(width: 210),
                const SizedBox(height: 14),
                Text(l.splashTagline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.textSecondary)),
                if (_connectingStrava) ...[
                  const SizedBox(height: 32),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: AppColors.strava),
                  ),
                  const SizedBox(height: 12),
                  Text(l.connectingWithStrava, style: AppTextStyles.bodyMedium),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
