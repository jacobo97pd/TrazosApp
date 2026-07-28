import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../l10n/progression_localizations.dart';
import '../l10n/strava_localizations.dart';
import '../progression/achievement_engine.dart';
import '../progression/progression_providers.dart';
import '../progression/runner_level_calculator.dart';
import '../progression/runner_progress.dart';
import '../progression/runner_star_calculator.dart';
import '../widgets/star_rating.dart';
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
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text(l.errorWithDetails(e.toString()))),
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
        backgroundColor: AppColors.surface,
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

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
      children: [
        // ── Header ────────────────────────────────────────────────────────
        _ProfileHero(user: user),
        const SizedBox(height: 18),
        const _SocialSection(),
        const SizedBox(height: 26),
        _ProfileSectionTitle(
          icon: Icons.auto_graph_rounded,
          title: l.profileProgressTitle,
        ),
        const SizedBox(height: 10),
        const _ProgressionSection(),
        const SizedBox(height: 26),
        _ProfileSectionTitle(
          icon: Icons.insights_rounded,
          title: l.profileStatsTitle,
        ),
        const SizedBox(height: 10),

        // ── Stats ─────────────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
                child: _StatCard(
              label: l.profileZonesStatLabel,
              value: formatLocalizedNumber(l, user.capturedZones.length),
              color: AppColors.accent,
              icon: Icons.flag_rounded,
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
              label: l.profileTotalKilometersStatLabel,
              value: formatLocalizedNumber(l, user.totalKm),
              color: AppColors.cyan,
              icon: Icons.route_rounded,
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
              label: l.profileLevelStatLabel,
              value: '${user.level}',
              color: AppColors.gold,
              icon: Icons.star_rounded,
            )),
          ],
        ),
        const SizedBox(height: 26),
        _ProfileSectionTitle(
          icon: Icons.dashboard_customize_outlined,
          title: l.profileSpaceTitle,
        ),
        const SizedBox(height: 10),
        _ProfileDestinationCard(
          icon: Icons.landscape_outlined,
          title: l.profileMyConquestsTitle,
          subtitle: l.profileMyConquestsSubtitle,
          onTap: () => context.push(AppRoutes.myConquests),
        ),
        const SizedBox(height: 12),
        _ProfileDestinationCard(
          icon: Icons.person_off_outlined,
          title: l.blockedRunnersTitle,
          subtitle: l.profileBlockedRunnersSubtitle,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const BlockedRunnersScreen(),
            ),
          ),
        ),
        const SizedBox(height: 26),

        // ── Strava ────────────────────────────────────────────────────────
        _ProfileSectionTitle(
          icon: Icons.hub_outlined,
          title: l.profileServicesTitle,
        ),
        const SizedBox(height: 10),
        _StravaCard(user: user),
        const SizedBox(height: 26),

        // ── Historial de carreras TODO ─────────────────────────────────────
        _ProfileSectionTitle(
          icon: Icons.history_rounded,
          title: l.profileRecentRunsTitle,
        ),
        const SizedBox(height: 10),
        // TODO: StreamBuilder de runs/{runId} filtrado por userId
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.route_outlined,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l.profileRunHistoryComingSoon,
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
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
    final displayName = localizedRunnerName(l, user.displayName);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.15),
            AppColors.surface,
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.24),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D000000),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -34,
            top: -48,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.07),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                _ProfileAvatar(user: user),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineLarge.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 9),
                      _LevelBadge(level: user.level),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.15,
            ),
          ),
        ],
      );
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.profileCommunityTitle,
                      style: AppTextStyles.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.profileCommunitySubtitle,
                      style: AppTextStyles.caption.copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
              if (pending.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    formatLocalizedNumber(l, pending.length),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.onAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () => context.push('${AppRoutes.corredores}?focus=search'),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.profileFindPeopleAction,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CountButton(
                    value: followers,
                    label: l.followersLabel,
                    onTap: () => context.push('${AppRoutes.follows}/$uid'),
                  ),
                ),
                Container(width: 1, height: 34, color: AppColors.border),
                Expanded(
                  child: _CountButton(
                    value: following,
                    label: l.followingLabel,
                    onTap: () =>
                        context.push('${AppRoutes.follows}/$uid?tab=following'),
                  ),
                ),
              ],
            ),
          ),
          if (pending.isNotEmpty) ...[
            const SizedBox(height: 8),
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              onTap: () => context.push(AppRoutes.followRequests),
              leading: const Icon(
                Icons.person_add_alt_1_outlined,
                color: AppColors.accent,
              ),
              title: Text(
                l.followRequestsTitle,
                style: AppTextStyles.titleMedium,
              ),
              subtitle: Text(
                l.profilePendingFollowRequests(pending.length),
                style: AppTextStyles.caption,
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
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
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
                value == null
                    ? l.countUnavailable
                    : formatLocalizedNumber(l, value!),
                style: AppTextStyles.titleLarge),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

class _ProfileDestinationCard extends StatelessWidget {
  const _ProfileDestinationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: 0.22),
                        AppColors.accent.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.titleMedium),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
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
  static const double _size = 82;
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
    final url = widget.user.photoUrl;
    final initial = widget.user.displayName.isNotEmpty
        ? widget.user.displayName[0].toUpperCase()
        : '?';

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
            Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.15),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: (url != null && url.isNotEmpty)
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      // En web, usa un <img> HTML si el fetch con CORS falla
                      // (Firebase Storage / Strava no envían cabeceras CORS).
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (_, __, ___) => _initial(initial),
                    )
                  : _initial(initial),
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
                    size: 13, color: AppColors.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _initial(String initial) => Center(
        child: Text(
          initial,
          style: AppTextStyles.displayMedium.copyWith(color: AppColors.accent),
        ),
      );
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppColors.gradientGold,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        l.runnerLevel(level),
        style: AppTextStyles.labelMedium.copyWith(
          color: AppColors.background,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: AppTextStyles.statNumber
                  .copyWith(color: color, fontSize: 24)),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.statLabel.copyWith(fontSize: 9.5),
          ),
        ],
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
    const stravaOrange = Color(0xFFFC4C02);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: user.isStravaConnected
              ? stravaOrange.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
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

// ── Progresión (nivel, estrellas, XP, logros, acceso a Retos) ─────────────────
class _ProgressionSection extends ConsumerWidget {
  const _ProgressionSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress =
        ref.watch(runnerProgressProvider).valueOrNull ?? const RunnerProgress();
    final stats = ref.watch(runnerStatsProvider);
    const levelCalc = RunnerLevelCalculator();
    const starCalc = RunnerStarCalculator();
    final lvl = levelCalc.fromTotalXp(progress.totalXp);
    final star = starCalc.forLevel(lvl.level);

    final statuses = const AchievementEngine()
        .evaluate(stats, unlockedAt: progress.achievementUnlockDates);
    final unlocked = statuses.where((s) => s.unlocked).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceAlt.withValues(alpha: 0.95),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l.runnerLevel(lvl.level), style: AppTextStyles.titleLarge),
              const SizedBox(width: 10),
              StarRating(stars: star.stars, size: 18),
              const Spacer(),
              Text(_localizedRunnerTier(l, star.stars),
                  style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: lvl.progress,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(l.profileXpProgress(lvl.xpIntoLevel, lvl.xpForLevel),
              style: AppTextStyles.caption),
          const SizedBox(height: 14),
          // Logros (icono en oro si desbloqueado).
          Text(l.profileAchievementsProgress(unlocked, statuses.length),
              style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in statuses)
                _AchievementIcon(
                  id: s.achievement.id,
                  icon: s.achievement.icon,
                  unlocked: s.unlocked,
                ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final challenges = OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.challenges),
                icon: const Icon(Icons.emoji_events_outlined, size: 18),
                label: Text(l.profileChallengesAction),
              );
              final shoes = OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.shoes),
                icon: const Icon(Icons.directions_walk_rounded, size: 18),
                label: Text(l.profileShoesAction),
              );

              if (constraints.maxWidth < 300) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    challenges,
                    const SizedBox(height: 10),
                    shoes,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: challenges),
                  const SizedBox(width: 10),
                  Expanded(child: shoes),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AchievementIcon extends StatelessWidget {
  const _AchievementIcon({
    required this.id,
    required this.icon,
    required this.unlocked,
  });

  final String id;
  final IconData icon;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = localizedAchievementName(l, id);
    final description = localizedAchievementDescription(l, id);
    return Tooltip(
      message: '$name\n$description',
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: 22,
          color: unlocked ? AppColors.gold : AppColors.border,
        ),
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
