import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/haptics.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/announcement_model.dart';
import '../models/event_model.dart';
import '../providers/announcements_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/trazo.dart';
import 'conquest_feed_view.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  int _tab = 0; // 0 = Conquistas, 1 = Tablón

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.communityTitle)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PestanasTrazo(
                textos: [l.communityConquestsTab, l.communityBoardTab],
                activa: _tab,
                onCambio: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child:
                  _tab == 0 ? const ConquestFeedView() : const _TablonBoard(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tablón: eventos abiertos + anuncios ──────────────────────────────────────
enum _EventFilter { todos, apuntado, mios }

class _TablonBoard extends ConsumerStatefulWidget {
  const _TablonBoard();

  @override
  ConsumerState<_TablonBoard> createState() => _TablonBoardState();
}

class _TablonBoardState extends ConsumerState<_TablonBoard> {
  _EventFilter _filter = _EventFilter.todos;

  String _filterLabel(AppLocalizations l) => switch (_filter) {
        _EventFilter.todos => l.communityFilterAll,
        _EventFilter.apuntado => l.communityFilterAttending,
        _EventFilter.mios => l.communityFilterMine,
      };

  List<EventModel> _apply(List<EventModel> events, String? uid) {
    final upcoming = events.where((e) => !e.isPast).toList();
    return switch (_filter) {
      _EventFilter.todos => upcoming,
      _EventFilter.apuntado =>
        upcoming.where((e) => uid != null && e.isAttending(uid)).toList(),
      _EventFilter.mios =>
        upcoming.where((e) => uid != null && e.createdBy == uid).toList(),
    };
  }

  Future<void> _createEvent() async {
    final l = AppLocalizations.of(context);
    final user = ref.read(userProfileProvider).valueOrNull;
    final clubId = user?.clubId;
    if (clubId == null || clubId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.communityJoinClubToCreateEvents),
        ),
      );
      return;
    }
    context.push(AppRoutes.createEvent);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final eventsAsync = ref.watch(publicEventsProvider);
    final announcements =
        ref.watch(announcementsProvider).valueOrNull ?? const [];
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;

    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 18, 16, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        // Cabecera de sección + filtro.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.communityOpenEvents,
                      style: AppTextStyles.headlineLarge),
                  Text(
                    l.communityOpenEventsSubtitle,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            _FilterButton(
              label: _filterLabel(l),
              onSelected: (f) => setState(() => _filter = f),
            ),
          ],
        ),
        const SizedBox(height: 14),

        eventsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 40),
            child: TrazoCargando(),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 30),
            child: EstadoVacio(titulo: l.communityEventsLoadError),
          ),
          data: (events) {
            final filtered = _apply(events, uid);
            if (filtered.isEmpty) {
              return const _EmptyEvents();
            }
            return Column(
              children: [
                for (var i = 0; i < filtered.length; i++)
                  EventCard(
                    event: filtered[i],
                    showClubName: true,
                    featured: _filter == _EventFilter.todos && i == 0,
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 4),
        ElevatedButton.icon(
          onPressed: conToque(_createEvent),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.communityCreateEvent),
        ),

        if (announcements.isNotEmpty) ...[
          const SizedBox(height: 26),
          TituloSeccion(l.communityAnnouncements),
          ...announcements.map((a) => _AnnouncementCard(item: a)),
        ],
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.label, required this.onSelected});

  final String label;
  final ValueChanged<_EventFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<_EventFilter>(
      onSelected: onSelected,
      color: AppColors.surfaceAlt,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _EventFilter.todos,
          child: Text(l.communityFilterAll),
        ),
        PopupMenuItem(
          value: _EventFilter.apuntado,
          child: Text(l.communityFilterAttending),
        ),
        PopupMenuItem(
          value: _EventFilter.mios,
          child: Text(l.communityFilterMine),
        ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppTextStyles.labelMedium),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacio(
      titulo: l.communityNoOpenEvents,
      detalle: l.communityNoOpenEventsSubtitle,
      render: 'salida',
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item});
  final AnnouncementModel item;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTextStyles.headlineMedium),
                if (item.body.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(item.body,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ),
      );
}
