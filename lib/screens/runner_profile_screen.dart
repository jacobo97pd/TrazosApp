import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../conquest/conquest_feed.dart';
import '../conquest/conquest_feed_providers.dart';
import '../core/haptics.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../social/follow_repository.dart';
import '../social/follow_providers.dart';
import '../social/social_providers.dart';
import '../widgets/trazo.dart';

/// Perfil público de otro corredor (se abre al tocar su avatar en el mapa).
class RunnerProfileScreen extends ConsumerWidget {
  const RunnerProfileScreen({super.key, required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.runnerProfileTitle)),
      body: ref.watch(userModelProvider(uid)).when(
            loading: () => const TrazoCargando(),
            error: (_, __) => EstadoVacioCentrado(
                child: EstadoVacio(titulo: l.runnerProfileNotFound)),
            data: (user) => user == null
                ? EstadoVacioCentrado(
                    child: EstadoVacio(titulo: l.runnerProfileNotFound))
                : _Content(uid: uid, user: user),
          ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.uid, required this.user});
  final String uid;
  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final myUid = ref.watch(authStateProvider).valueOrNull?.uid;
    final isSelf = myUid == uid;
    final status =
        ref.watch(followStatusProvider(uid)).valueOrNull ?? FollowStatus.none;
    final isPrivate =
        ref.watch(runnerIsPrivateProvider(uid)).valueOrNull ?? false;
    final canSeeContent =
        isSelf || !isPrivate || status == FollowStatus.accepted;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 4, 16, MediaQuery.paddingOf(context).bottom + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AvatarTrazos(
                nombre: localizedRunnerName(l, user.displayName),
                foto: user.photoUrl,
                size: 88,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(localizedRunnerName(l, user.displayName),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppTextStyles.displayLarge.copyWith(fontSize: 38)),
                    const SizedBox(height: 4),
                    Text(
                      isPrivate
                          ? l.runnerProfilePrivateLevel(user.level)
                          : l.runnerLevel(user.level),
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _CountsRow(uid: uid),
          if (!isSelf) ...[
            const SizedBox(height: 16),
            _FollowButton(uid: uid, status: status),
          ],
          const SizedBox(height: 24),
          if (canSeeContent) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Dato(
                    valor: localizedArea(l, user.totalAreaM2),
                    etiqueta: l.runnerProfileTerritoryStatLabel,
                    tamano: 46,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Dato(
                    valor: formatLocalizedNumber(
                      l,
                      user.totalKm,
                      decimalDigits: user.totalKm >= 100 ? 0 : 1,
                    ),
                    etiqueta: l.profileTotalKilometersStatLabel,
                    tamano: 46,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _StoriesRow(stories: ref.watch(runnerStoriesProvider(uid))),
          ] else
            const _PrivateWall(),
        ],
      ),
    );
  }
}

/// Contadores de seguidores/seguidos, tocables para ver las listas.
class _CountsRow extends ConsumerWidget {
  const _CountsRow({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final followers = ref.watch(followerCountProvider(uid)).valueOrNull;
    final following = ref.watch(followingCountProvider(uid)).valueOrNull;
    return Row(
      children: [
        Expanded(
            child: _CountChip(
          value: followers,
          label: l.followersLabel,
          onTap: () => context.push('${AppRoutes.follows}/$uid'),
        )),
        const SizedBox(width: 12),
        Expanded(
            child: _CountChip(
          value: following,
          label: l.followingLabel,
          onTap: () => context.push('${AppRoutes.follows}/$uid?tab=following'),
        )),
      ],
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip(
      {required this.value, required this.label, required this.onTap});
  final int? value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Panel(
      padding: const EdgeInsets.all(14),
      onTap: conToque(onTap),
      child: Dato(
        valor: value == null
            ? l.countUnavailable
            : formatLocalizedNumber(l, value!),
        etiqueta: label,
        tamano: 28,
      ),
    );
  }
}

class _PrivateWall extends StatelessWidget {
  const _PrivateWall();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacio(
      titulo: l.runnerProfilePrivateAccountTitle,
      detalle: l.runnerProfilePrivateAccountBody,
      render: 'candado',
    );
  }
}

class _FollowButton extends ConsumerWidget {
  const _FollowButton({required this.uid, required this.status});
  final String uid;
  final FollowStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    Future<void> toggle() =>
        ref.read(followControllerProvider).toggle(uid, status);

    final button = switch (status) {
      FollowStatus.accepted => OutlinedButton.icon(
          onPressed: conToque(toggle, Haptica.accion),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: Text(l.followingLabel),
        ),
      FollowStatus.pending => OutlinedButton.icon(
          onPressed: conToque(toggle, Haptica.accion),
          icon: const Icon(Icons.hourglass_top_rounded, size: 18),
          label: Text(l.runnerProfileFollowRequestedAction),
        ),
      FollowStatus.none => ElevatedButton.icon(
          onPressed: conToque(toggle, Haptica.accion),
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
          label: Text(l.runnerProfileFollowAction),
        ),
    };
    return SizedBox(width: double.infinity, child: button);
  }
}

class _StoriesRow extends StatelessWidget {
  const _StoriesRow({required this.stories});
  final AsyncValue<List<ConquestFeedItem>> stories;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return stories.maybeWhen(
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TituloSeccion(l.runnerProfileStoriesTitle),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _StoryTile(item: items[i]),
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.item});
  final ConquestFeedItem item;

  @override
  Widget build(BuildContext context) {
    final imageUrl = [item.post.thumbnailUrl, item.post.mediaUrl]
        .whereType<String>()
        .where((v) => v.isNotEmpty)
        .firstOrNull;
    return InkWell(
      onTap: () => context.push('${AppRoutes.conquests}/${item.post.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 72,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accent, width: 2),
        ),
        child: CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.surfaceAlt,
          foregroundImage:
              imageUrl == null ? null : CachedNetworkImageProvider(imageUrl),
          onForegroundImageError: imageUrl == null ? null : (_, __) {},
          child:
              RenderTrazos(renderDeZona(item.post.distanceSnapshot), ancho: 46),
        ),
      ),
    );
  }
}
