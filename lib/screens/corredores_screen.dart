import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/haptics.dart';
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
import '../widgets/trazo.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.runnersSearchTitle, style: AppTextStyles.displayMedium),
        const SizedBox(height: 4),
        Text(l.runnersSearchSubtitle,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 14),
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
          ),
        ),
      ],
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
        render: 'corte',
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
    Haptica.accion();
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

    // Con texto grande o pantalla estrecha, el botón baja a su propia línea.
    final accion = _FollowAction(
      status: status,
      busy: _busy || statusAsync.isLoading,
      onPressed: () => _toggle(status),
    );
    final apilar = MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(10) > 11.5;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push('${AppRoutes.runner}/${user.uid}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AvatarTrazos(nombre: name, foto: user.photoUrl, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium),
                      const SizedBox(height: 2),
                      Text(l.runnerLevel(user.level),
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                if (!apilar) ...[const SizedBox(width: 8), accion],
              ],
            ),
            if (apilar) ...[const SizedBox(height: 10), accion],
          ],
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
      height: 48,
      child: TextButton.icon(
        onPressed: busy ? null : onPressed,
        style: TextButton.styleFrom(
          foregroundColor:
              selected ? AppColors.textPrimary : AppColors.onAccent,
          backgroundColor: selected ? AppColors.surfaceAlt : AppColors.accent,
          disabledForegroundColor: AppColors.textDisabled,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          shape: formaTrazo,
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
        Panel(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            value: privacy?.discoverable ?? false,
            onChanged: (myUid == null || privacy == null)
                ? null
                : (value) {
                    Haptica.seleccion();
                    ref
                        .read(connectionControllerProvider)
                        .setDiscoverable(value);
                  },
            secondary: const Icon(Icons.travel_explore_rounded,
                color: AppColors.textPrimary),
            title: Text(l.runnersDiscoverableTitle),
            subtitle: Text(l.runnersDiscoverableSubtitle),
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
                      color: AppColors.accent,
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
            render: 'gente',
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
                tooltip: l.moreOptions,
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
            render: 'corte',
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
      useRootNavigator: true,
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
  Widget build(BuildContext context) => TituloSeccion(text);
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
    this.icon,
    this.render,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData? icon;
  final String? render;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Panel(
        child: Row(
          children: [
            if (render != null)
              RenderTrazos(render!, ancho: 76)
            else
              Icon(icon, size: 26, color: AppColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: AppTextStyles.caption),
                  ],
                  if (action != null) action!,
                ],
              ),
            ),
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: EdgeInsets.zero,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 12, right: 4),
          minTileHeight: 66,
          onTap: onTap,
          leading: AvatarTrazos(nombre: name, foto: runner?.photoUrl, size: 44),
          title: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: trailing,
        ),
      ),
    );
  }
}
