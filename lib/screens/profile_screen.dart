import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../l10n/strava_localizations.dart';
import '../progression/achievement_engine.dart';
import '../progression/progression_providers.dart';
import '../progression/runner_level_calculator.dart';
import '../progression/runner_progress.dart';
import '../progression/runner_star_calculator.dart';
import '../widgets/medalla.dart';
import '../widgets/star_rating.dart';
import '../widgets/trazo.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../services/strava_service.dart';
import '../social/follow_providers.dart';
import 'blocked_runners_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l.profileTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
            tooltip: l.settingsTitle,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _confirmSignOut(context, ref),
            tooltip: l.profileSignOutAction,
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const TrazoCargando(),
        error: (e, _) => EstadoVacioCentrado(
            child: EstadoVacio(titulo: l.errorWithDetails(e.toString()))),
        data: (user) => user != null
            ? _ProfileContent(user: user)
            : Center(child: Text(l.profileNoUserData)),
      ),
    );
  }

  // Confirma antes de cerrar sesión para evitar toques accidentales.
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.profileSignOutDialogTitle),
        content: Text(l.profileSignOutDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            child: Text(l.profileSignOutAction),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress =
        ref.watch(runnerProgressProvider).valueOrNull ?? const RunnerProgress();
    final medallas = const AchievementEngine().evaluate(
      ref.watch(runnerStatsProvider),
      unlockedAt: progress.achievementUnlockDates,
    );
    final conseguidas = medallas.where((s) => s.unlocked).length;

    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 4, 16, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        _ProfileHero(user: user),
        const SizedBox(height: 20),
        _Nivel(xp: progress.totalXp),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Dato(
                valor: localizedArea(l, user.totalAreaM2),
                etiqueta: l.runnerProfileTerritoryStatLabel,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Dato(
                valor: formatLocalizedNumber(l, user.capturedZones.length),
                etiqueta: l.profileZonesStatLabel,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Dato(
                valor: formatLocalizedNumber(l, user.totalKm),
                etiqueta: l.profileTotalKilometersStatLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        TituloSeccion(
          '${l.medalsTitle}  $conseguidas/${medallas.length}',
          accion: TextButton(
            onPressed: conToque(() => mostrarMedallas(context, medallas)),
            child: Text(l.seeAllAction),
          ),
        ),
        RejillaMedallas(estados: medallas, maximo: 8),
        const SizedBox(height: 30),
        const _SocialSection(),
        const SizedBox(height: 26),
        TituloSeccion(l.profileSpaceTitle),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              _Destino(
                icon: Icons.emoji_events_outlined,
                title: l.profileChallengesAction,
                onTap: () => context.push(AppRoutes.challenges),
              ),
              _Destino(
                icon: Icons.directions_walk_rounded,
                title: l.profileShoesAction,
                onTap: () => context.push(AppRoutes.shoes),
              ),
              _Destino(
                icon: Icons.landscape_outlined,
                title: l.profileMyConquestsTitle,
                subtitle: l.profileMyConquestsSubtitle,
                onTap: () => context.push(AppRoutes.myConquests),
              ),
              _Destino(
                icon: Icons.person_off_outlined,
                title: l.blockedRunnersTitle,
                subtitle: l.profileBlockedRunnersSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BlockedRunnersScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        TituloSeccion(l.profileServicesTitle),
        _StravaCard(user: user),
      ],
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        _ProfileAvatar(user: user),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            localizedRunnerName(l, user.displayName),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.displayLarge.copyWith(fontSize: 38),
          ),
        ),
      ],
    );
  }
}

/// Nivel con el cerco como medidor de XP: al cerrarse, subes.
class _Nivel extends StatelessWidget {
  const _Nivel({required this.xp});
  final int xp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lvl = const RunnerLevelCalculator().fromTotalXp(xp);
    final star = const RunnerStarCalculator().forLevel(lvl.level);
    return Panel(
      child: MergeSemantics(
        child: Row(
          children: [
            TrazoLoop(
              progreso: lvl.progress,
              size: 104,
              child: ExcludeSemantics(
                child: Text('${lvl.level}',
                    textScaler: TextScaler.noScaling,
                    style: AppTextStyles.cifra(46)),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.runnerLevel(lvl.level),
                      style: AppTextStyles.headlineLarge),
                  Text(_localizedRunnerTier(l, star.stars),
                      style: AppTextStyles.titleMedium
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  StarRating(stars: star.stars, size: 24),
                  const SizedBox(height: 8),
                  Text(l.profileXpProgress(lvl.xpIntoLevel, lvl.xpForLevel),
                      style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Contadores de seguidores/seguidos + acceso a solicitudes pendientes.
class _SocialSection extends ConsumerWidget {
  const _SocialSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    if (uid == null) return const SizedBox.shrink();
    final followers = ref.watch(followerCountProvider(uid)).valueOrNull;
    final following = ref.watch(followingCountProvider(uid)).valueOrNull;
    final pending =
        ref.watch(myPendingRequestsProvider).valueOrNull ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloSeccion(l.profileCommunityTitle),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _CountButton(
                        value: followers,
                        label: l.followersLabel,
                        onTap: () => context.push('${AppRoutes.follows}/$uid'),
                      ),
                    ),
                    const VerticalDivider(indent: 14, endIndent: 14),
                    Expanded(
                      child: _CountButton(
                        value: following,
                        label: l.followingLabel,
                        onTap: () => context
                            .push('${AppRoutes.follows}/$uid?tab=following'),
                      ),
                    ),
                  ],
                ),
              ),
              if (pending.isNotEmpty)
                _Destino(
                  icon: Icons.person_add_alt_1_outlined,
                  title: l.followRequestsTitle,
                  subtitle: l.profilePendingFollowRequests(pending.length),
                  destacado: true,
                  onTap: () => context.push(AppRoutes.followRequests),
                ),
              _Destino(
                icon: Icons.search_rounded,
                title: l.profileFindPeopleAction,
                onTap: () =>
                    context.push('${AppRoutes.corredores}?focus=search'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton(
      {required this.value, required this.label, required this.onTap});
  final int? value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: conToque(onTap),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Dato(
          valor: value == null
              ? l.countUnavailable
              : formatLocalizedNumber(l, value!),
          etiqueta: label,
          tamano: 30,
        ),
      ),
    );
  }
}

class _Destino extends StatelessWidget {
  const _Destino({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destacado = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool destacado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        minTileHeight: 58,
        leading: Icon(icon,
            color: destacado ? AppColors.accent : AppColors.textPrimary),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: conToque(onTap),
      );
}

// Avatar tocable: muestra la foto (Strava o subida) con fallback a la inicial,
// y al tocarlo permite subir una imagen propia a Firebase Storage.
class _ProfileAvatar extends ConsumerStatefulWidget {
  const _ProfileAvatar({required this.user});
  final UserModel user;

  @override
  ConsumerState<_ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends ConsumerState<_ProfileAvatar> {
  static const double _size = 88;
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    if (_uploading) return;
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file == null) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final ref = FirebaseStorage.instance.ref('avatars/$uid/avatar.jpg');
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'photoUrl': url});
      if (mounted) {
        _snack(AppLocalizations.of(context).profilePhotoUpdatedMessage);
      }
    } catch (e) {
      if (mounted) {
        _snack(
          AppLocalizations.of(context).profilePhotoUploadError(e.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Semantics(
      button: true,
      enabled: !_uploading,
      label: l.profileChangePhotoAction,
      onTap: _uploading ? null : _pickAndUpload,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: _pickAndUpload,
        child: Stack(
          children: [
            AvatarTrazos(
              nombre: widget.user.displayName,
              foto: widget.user.photoUrl,
              size: _size,
            ),

            // Indicador de subida
            if (_uploading)
              Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background.withValues(alpha: 0.6),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: AppColors.accent),
                  ),
                ),
              ),

            // Badge de cámara
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    size: 15, color: AppColors.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StravaCard extends ConsumerStatefulWidget {
  const _StravaCard({required this.user});
  final UserModel user;

  @override
  ConsumerState<_StravaCard> createState() => _StravaCardState();
}

class _StravaCardState extends ConsumerState<_StravaCard> {
  bool _busy = false;

  Future<void> _connect() async {
    setState(() => _busy = true);
    try {
      final service = ref.read(stravaServiceProvider);
      final tokens = await service.connectStrava();
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      if (tokens == null) {
        _snack(l.profileStravaConnectionCancelled);
      } else {
        _snack(l.profileStravaConnectedAs(tokens.athleteName));
        // Importa el historial de km en segundo plano (idempotente)
        unawaited(service.importStravaHistory());
      }
    } catch (e) {
      if (mounted) {
        _snack(
          AppLocalizations.of(context).profileStravaConnectionError(
            localizedStravaErrorDetails(AppLocalizations.of(context), e),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    setState(() => _busy = true);
    try {
      await ref.read(stravaServiceProvider).disconnectStrava();
      if (mounted) {
        _snack(AppLocalizations.of(context).profileStravaDisconnected);
      }
    } catch (e) {
      if (mounted) {
        _snack(
          AppLocalizations.of(context).profileStravaDisconnectionError(
            localizedStravaErrorDetails(AppLocalizations.of(context), e),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = widget.user;
    const stravaOrange = AppColors.strava;
    return Panel(
      child: Row(
        children: [
          Icon(Icons.directions_run_rounded,
              color: user.isStravaConnected
                  ? stravaOrange
                  : AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.profileStravaTitle, style: AppTextStyles.titleMedium),
                Text(
                  user.isStravaConnected
                      ? l.profileStravaConnectedId(user.stravaId!)
                      : l.profileStravaNotConnected,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (_busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: stravaOrange),
            )
          else
            TextButton(
              onPressed: user.isStravaConnected ? _disconnect : _connect,
              style: TextButton.styleFrom(
                foregroundColor: user.isStravaConnected
                    ? AppColors.textSecondary
                    : stravaOrange,
              ),
              child: Text(
                user.isStravaConnected
                    ? l.profileStravaDisconnectAction
                    : l.profileStravaConnectAction,
              ),
            ),
        ],
      ),
    );
  }
}

String _localizedRunnerTier(AppLocalizations l, int stars) => switch (stars) {
      1 => l.runnerTierBeginner,
      2 => l.runnerTierConsistent,
      3 => l.runnerTierExperienced,
      4 => l.runnerTierAdvanced,
      5 => l.runnerTierElite,
      _ => l.runnerTierUnknown,
    };
