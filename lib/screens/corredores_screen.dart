import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../social/follow_providers.dart';
import '../social/follow_repository.dart';
import '../social/runner_connection.dart';
import '../social/runner_directory_search.dart';
import '../social/social_providers.dart';
import '../widgets/avatar_marker.dart';

/// Centro social accesible desde Perfil: búsqueda, seguimiento, conexiones y
/// sugerencias, sin añadir una pestaña a la navegación principal.
class CorredoresScreen extends ConsumerStatefulWidget {
  const CorredoresScreen({super.key, this.focusSearch = false});

  final bool focusSearch;

  @override
  ConsumerState<CorredoresScreen> createState() => _CorredoresScreenState();
}

class _CorredoresScreenState extends ConsumerState<CorredoresScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    if (widget.focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final normalizedQuery = RunnerDirectorySearch.normalize(_query);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.runnersTitle)),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          _SearchHero(
            controller: _searchController,
            focusNode: _searchFocusNode,
            query: _query,
            onChanged: (value) => setState(() => _query = value),
            onClear: _clearSearch,
          ),
          const SizedBox(height: 20),
          if (normalizedQuery.isEmpty)
            const _SocialOverview()
          else if (normalizedQuery.length < 2)
            _SearchMessage(
              icon: Icons.keyboard_alt_outlined,
              title: l.runnersSearchMinChars,
            )
          else
            _SearchResults(query: _query),
        ],
      ),
    );
  }
}

class _SearchHero extends StatelessWidget {
  const _SearchHero({
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.13),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.28),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x42000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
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
                  gradient: AppColors.gradientAccent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_search_rounded,
                  color: AppColors.onAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.runnersSearchTitle,
                      style: AppTextStyles.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.runnersSearchSubtitle,
                      style: AppTextStyles.caption.copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: l.runnersSearchHint,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textSecondary,
              ),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClear,
                      tooltip: l.runnersSearchClearTooltip,
                      icon: const Icon(Icons.close_rounded),
                    ),
              fillColor: AppColors.background.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final results = ref.watch(runnerSearchProvider(query));

    return results.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 52),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      ),
      error: (_, __) => _SearchMessage(
        icon: Icons.cloud_off_outlined,
        title: l.runnersSearchLoadError,
        action: TextButton.icon(
          onPressed: () {
            ref.invalidate(myConnectionsProvider);
            ref.invalidate(discoverableRunnersProvider);
          },
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l.retryAction),
        ),
      ),
      data: (runners) {
        if (runners.isEmpty) {
          return _SearchMessage(
            icon: Icons.person_search_outlined,
            title: l.runnersSearchEmpty,
            subtitle: l.runnersSearchPrivacyHint,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(l.runnersSearchResults(runners.length)),
            const SizedBox(height: 2),
            for (final runner in runners) _SearchRunnerCard(user: runner),
          ],
        );
      },
    );
  }
}

class _SearchRunnerCard extends ConsumerStatefulWidget {
  const _SearchRunnerCard({required this.user});

  final UserModel user;

  @override
  ConsumerState<_SearchRunnerCard> createState() => _SearchRunnerCardState();
}

class _SearchRunnerCardState extends ConsumerState<_SearchRunnerCard> {
  bool _busy = false;

  Future<void> _toggle(FollowStatus status) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(followControllerProvider).toggle(widget.user.uid, status);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).runnersFollowUpdateError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = widget.user;
    final statusAsync = ref.watch(followStatusProvider(user.uid));
    final status = statusAsync.valueOrNull ?? FollowStatus.none;
    final name = user.displayName.trim().isEmpty
        ? l.runnerFallbackName
        : user.displayName.trim();
    final photo = user.photoUrl?.trim();
    final hasPhoto = photo != null && photo.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => context.push('${AppRoutes.runner}/${user.uid}'),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.gradientAccent,
                  ),
                  child: CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.surfaceAlt,
                    backgroundImage: hasPhoto ? NetworkImage(photo) : null,
                    child: hasPhoto
                        ? null
                        : Text(
                            initialsOf(name),
                            style: AppTextStyles.labelLarge,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.runnerLevel(user.level),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _FollowAction(
                  status: status,
                  busy: _busy || statusAsync.isLoading,
                  onPressed: () => _toggle(status),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FollowAction extends StatelessWidget {
  const _FollowAction({
    required this.status,
    required this.busy,
    required this.onPressed,
  });

  final FollowStatus status;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = status != FollowStatus.none;
    final label = switch (status) {
      FollowStatus.none => l.runnerProfileFollowAction,
      FollowStatus.pending => l.runnerProfileFollowRequestedAction,
      FollowStatus.accepted => l.followingLabel,
    };
    final icon = switch (status) {
      FollowStatus.none => Icons.person_add_alt_1_rounded,
      FollowStatus.pending => Icons.schedule_rounded,
      FollowStatus.accepted => Icons.check_rounded,
    };

    return SizedBox(
      height: 44,
      child: TextButton.icon(
        onPressed: busy ? null : onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.accent : AppColors.onAccent,
          backgroundColor: selected ? AppColors.surfaceAlt : AppColors.accent,
          disabledForegroundColor: AppColors.textDisabled,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? AppColors.border : Colors.transparent,
            ),
          ),
        ),
        icon: busy
            ? const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 17),
        label: Text(label),
      ),
    );
  }
}

class _SocialOverview extends ConsumerWidget {
  const _SocialOverview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final myUid = ref.watch(authStateProvider).valueOrNull?.uid;
    final privacy = ref.watch(socialPrivacyProvider).valueOrNull;
    final connections =
        ref.watch(myConnectionsProvider).valueOrNull ?? const [];
    final suggestions = ref.watch(suggestionsProvider);

    final pending = connections
        .where(
          (connection) =>
              connection.status == ConnectionStatus.pending &&
              connection.recipientUserId == myUid,
        )
        .toList();
    final accepted = connections
        .where((connection) => connection.status == ConnectionStatus.accepted)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: SwitchListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            activeThumbColor: AppColors.accent,
            value: privacy?.discoverable ?? false,
            onChanged: (myUid == null || privacy == null)
                ? null
                : (value) => ref
                    .read(connectionControllerProvider)
                    .setDiscoverable(value),
            secondary: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                color: AppColors.accent,
              ),
            ),
            title: Text(
              l.runnersDiscoverableTitle,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              l.runnersDiscoverableSubtitle,
              style: AppTextStyles.caption.copyWith(height: 1.35),
            ),
          ),
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 24),
          _Header(l.runnersRequests),
          for (final connection in pending)
            _RunnerTile(
              uid: connection.requesterUserId,
              onTap: () => context.push(
                '${AppRoutes.runner}/${connection.requesterUserId}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () =>
                        _controller(ref).accept(connection.requesterUserId),
                    tooltip: l.runnersAccept,
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.green,
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        _controller(ref).decline(connection.requesterUserId),
                    tooltip: l.runnersIgnore,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 24),
        _Header(l.runnersConnections),
        if (accepted.isEmpty)
          _SearchMessage(
            icon: Icons.people_outline_rounded,
            title: l.runnersNoConnections,
          )
        else
          for (final connection in accepted)
            _RunnerTile(
              uid: connection.other(myUid ?? ''),
              onTap: () => context.push(
                '${AppRoutes.runner}/${connection.other(myUid ?? '')}',
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.more_horiz,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => _connectionMenu(
                  context,
                  ref,
                  connection.other(myUid ?? ''),
                ),
              ),
            ),
        const SizedBox(height: 24),
        _Header(l.runnersSuggestions),
        suggestions.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          ),
          error: (_, __) => _SearchMessage(
            icon: Icons.cloud_off_outlined,
            title: l.runnersSuggestionsLoadError,
          ),
          data: (users) {
            if (privacy?.discoverable != true) {
              return _SearchMessage(
                icon: Icons.visibility_off_outlined,
                title: l.runnersEnableDiscovery,
              );
            }
            if (users.isEmpty) {
              return _SearchMessage(
                icon: Icons.auto_awesome_outlined,
                title: l.runnersNoSuggestions,
              );
            }
            return Column(
              children: [
                for (final user in users) _SearchRunnerCard(user: user),
              ],
            );
          },
        ),
      ],
    );
  }

  ConnectionController _controller(WidgetRef ref) =>
      ref.read(connectionControllerProvider);

  void _connectionMenu(
    BuildContext context,
    WidgetRef ref,
    String otherUserId,
  ) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_remove_outlined),
              title: Text(l.runnersRemoveConnection),
              onTap: () {
                _controller(ref).remove(otherUserId);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: AppColors.accent),
              title: Text(l.runnersBlock),
              onTap: () {
                _controller(ref).block(otherUserId);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 10),
        child: Text(
          text.toUpperCase(),
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      );
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 38, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: AppTextStyles.caption.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 8),
              action!,
            ],
          ],
        ),
      );
}

class _RunnerTile extends ConsumerWidget {
  const _RunnerTile({
    required this.uid,
    this.trailing,
    this.onTap,
  });

  final String uid;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final runner = ref.watch(userModelProvider(uid)).valueOrNull;
    final name = runner?.displayName.trim().isNotEmpty == true
        ? runner!.displayName.trim()
        : l.runnerFallbackName;
    final photo = runner?.photoUrl?.trim();
    final hasPhoto = photo != null && photo.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          contentPadding: const EdgeInsets.only(left: 12, right: 6),
          onTap: onTap,
          leading: CircleAvatar(
            radius: 21,
            backgroundColor: AppColors.surfaceAlt,
            backgroundImage: hasPhoto ? NetworkImage(photo) : null,
            child: hasPhoto
                ? null
                : Text(initialsOf(name), style: AppTextStyles.labelMedium),
          ),
          title: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyLarge,
          ),
          trailing: trailing,
        ),
      ),
    );
  }
}
