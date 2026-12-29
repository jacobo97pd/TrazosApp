import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../conquest/conquest_feed.dart';
import '../conquest/conquest_interaction.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import 'trazo.dart';
import 'trazo_vivo.dart';

class ConquestPostCard extends StatelessWidget {
  const ConquestPostCard({
    super.key,
    required this.item,
    this.onTap,
    this.onReaction,
    this.onComments,
    this.onMore,
    this.showActions = true,
    this.useThumbnail = false,
  });

  final ConquestFeedItem item;
  final VoidCallback? onTap;
  final ValueChanged<ReactionType?>? onReaction;
  final VoidCallback? onComments;
  final VoidCallback? onMore;
  final bool showActions;
  final bool useThumbnail;

  bool get _sinFoto =>
      (item.post.mediaUrl ?? '').isEmpty &&
      (!useThumbnail || (item.post.thumbnailUrl ?? '').isEmpty);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final post = item.post;
    final authorName = localizedRunnerName(l, item.author.displayName);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
              child: Row(
                children: [
                  _AuthorAvatar(
                    name: authorName,
                    photoUrl: item.author.photoUrl,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authorName,
                          style: AppTextStyles.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          DateFormat.MMMd(l.localeName)
                              .add_jm()
                              .format(post.createdAt),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  if (post.isStory) const _StoryBadge(),
                  if (post.isStory && onMore != null) const SizedBox(width: 2),
                  if (onMore != null)
                    IconButton(
                      onPressed: onMore,
                      tooltip: l.moreOptions,
                      icon: const Icon(Icons.more_horiz_rounded),
                    ),
                ],
              ),
            ),
            if ((useThumbnail &&
                        post.thumbnailUrl != null &&
                        post.thumbnailUrl!.isNotEmpty
                    ? post.thumbnailUrl
                    : post.mediaUrl)
                case final mediaUrl?)
              if (mediaUrl.isNotEmpty)
                Semantics(
                  image: true,
                  label: l.conquestImageSemantics(
                    authorName,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: mediaUrl,
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const SizedBox(
                      height: 260,
                      child: TrazoCargando(),
                    ),
                    errorWidget: (_, __, ___) => const SizedBox(
                      height: 160,
                      child: Center(
                        child: RenderTrazos('corte', alto: 120),
                      ),
                    ),
                  ),
                ),
            if (post.caption.isNotEmpty ||
                post.zoneNameSnapshot.isNotEmpty ||
                post.distanceSnapshot > 0)
              Padding(
                padding: EdgeInsets.fromLTRB(14, 12, 14, showActions ? 4 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (post.caption.isNotEmpty)
                      Text(post.caption, style: AppTextStyles.bodyMedium),
                    if (post.caption.isNotEmpty &&
                        (post.zoneNameSnapshot.isNotEmpty ||
                            post.distanceSnapshot > 0))
                      const SizedBox(height: 10),
                    if (_sinFoto &&
                        (post.zoneNameSnapshot.isNotEmpty ||
                            post.distanceSnapshot > 0))
                      Row(
                        children: [
                          Expanded(child: _PostMetadata(item: item)),
                          const SizedBox(width: 12),
                          RenderTrazos(renderDeZona(post.distanceSnapshot),
                              ancho: 116),
                        ],
                      )
                    else
                      _PostMetadata(item: item),
                  ],
                ),
              ),
            if (showActions)
              ConquestActionsRow(
                item: item,
                onReaction: onReaction,
                onComments: onComments,
              ),
          ],
        ),
      ),
    );
  }
}

class ConquestActionsRow extends StatelessWidget {
  const ConquestActionsRow({
    super.key,
    required this.item,
    this.onReaction,
    this.onComments,
  });

  final ConquestFeedItem item;
  final ValueChanged<ReactionType?>? onReaction;
  final VoidCallback? onComments;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final post = item.post;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
      child: Row(
        children: [
          _ActionButton(
            icon: item.myReaction == ReactionType.like
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: formatLocalizedNumber(l, post.likesCount),
            selected: item.myReaction == ReactionType.like,
            isToggle: true,
            tooltip: l.likeAction,
            semanticsLabel: l.likeCountSemantics(post.likesCount),
            onPressed: onReaction == null
                ? null
                : () => onReaction!(item.myReaction == ReactionType.like
                    ? null
                    : ReactionType.like),
          ),
          _ActionButton(
            icon: Icons.front_hand_rounded,
            label: formatLocalizedNumber(l, post.applauseCount),
            selected: item.myReaction == ReactionType.applause,
            isToggle: true,
            tooltip: l.applauseAction,
            semanticsLabel: l.applauseCountSemantics(post.applauseCount),
            onPressed: onReaction == null
                ? null
                : () => onReaction!(item.myReaction == ReactionType.applause
                    ? null
                    : ReactionType.applause),
          ),
          _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: formatLocalizedNumber(l, post.commentsCount),
            tooltip: l.commentsTitle,
            semanticsLabel: l.commentsCountSemantics(post.commentsCount),
            onPressed: onComments,
          ),
          const Spacer(),
          if (post.zoneNameSnapshot.isNotEmpty)
            const Icon(
              Icons.location_on_outlined,
              size: 17,
              color: AppColors.textSecondary,
            ),
        ],
      ),
    );
  }
}

class _PostMetadata extends StatelessWidget {
  const _PostMetadata({required this.item});
  final ConquestFeedItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final post = item.post;
    final zoneName = post.zoneNameSnapshot == 'Territorio'
        ? l.territoryFallbackName
        : post.zoneNameSnapshot;
    final parts = <String>[
      if (zoneName.isNotEmpty) zoneName,
      if (post.distanceSnapshot > 0)
        l.distanceKilometers(
          formatLocalizedNumber(
            l,
            post.distanceSnapshot / 1000,
            decimalDigits: 1,
          ),
        ),
      if (post.durationSnapshot > 0)
        l.durationMinutes((post.durationSnapshot / 60).round()),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Text(parts.join(' · '), style: AppTextStyles.titleLarge);
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({required this.name, this.photoUrl});
  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final displayName =
        name.trim().isEmpty ? l.runnerFallbackName : name.trim();
    return Semantics(
      container: true,
      image: true,
      label: l.avatarSemantics(displayName),
      excludeSemantics: true,
      child: AvatarTrazos(nombre: displayName, foto: photoUrl, size: 42),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.semanticsLabel,
    this.selected = false,
    this.isToggle = false,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final String semanticsLabel;
  final bool selected;
  final bool isToggle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textSecondary;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      toggled: isToggle ? selected : null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(48, 48),
        ),
        icon: TrazoLatido(
          activo: isToggle && selected,
          child: Icon(icon, size: 19, color: color),
        ),
        label: Text(label,
            style: AppTextStyles.labelMedium.copyWith(color: color)),
      ),
    );
  }
}

class _StoryBadge extends StatelessWidget {
  const _StoryBadge();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        l.storyBadge,
        style: AppTextStyles.labelMedium,
      ),
    );
  }
}
