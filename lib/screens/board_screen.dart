import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router.dart';
import '../core/theme.dart';
import '../models/announcement_model.dart';
import '../models/event_model.dart';
import '../providers/announcements_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _CommunityHeader(),
          const SizedBox(height: 14),
          _SegmentedToggle(
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _tab == 0 ? const ConquestFeedView() : const _TablonBoard(),
          ),
        ],
      ),
    );
  }
}

// ── Cabecera con foto ────────────────────────────────────────────────────────
class _CommunityHeader extends StatelessWidget {
  const _CommunityHeader();

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final height = 150.0 + topPad;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/comunidad-fondo.jpeg',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: AppColors.surface,
            ),
          ),
          // Oscurecido a la izquierda (texto) y fundido inferior con el fondo.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.background, Color(0x66000000), Color(0x00000000)],
                stops: [0.0, 0.55, 1.0],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x00000000), AppColors.background],
                stops: [0.55, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Comunidad',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Corre, conquista y comparte.',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Toggle Conquistas / Tablón (activo en rosa) ──────────────────────────────
class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(5),
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _segment(0, 'Conquistas', Icons.flag_outlined),
          _segment(1, 'Tablón', Icons.chat_bubble_outline_rounded),
        ],
      ),
    );
  }

  Widget _segment(int i, String label, IconData icon) {
    final selected = index == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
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

  String get _filterLabel => switch (_filter) {
        _EventFilter.todos => 'Todos',
        _EventFilter.apuntado => 'Apuntado',
        _EventFilter.mios => 'Míos',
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
    final user = ref.read(userProfileProvider).valueOrNull;
    final clubId = user?.clubId;
    if (clubId == null || clubId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Únete a un club para poder crear eventos.'),
        ),
      );
      return;
    }
    context.push(AppRoutes.createEvent);
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(publicEventsProvider);
    final announcements = ref.watch(announcementsProvider).valueOrNull ?? const [];
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // Cabecera de sección + filtro.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Eventos abiertos', style: AppTextStyles.headlineMedium),
                      const SizedBox(width: 6),
                      const Text('🔥', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  Text('Apúntate, tengas club o no',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            _FilterButton(
              label: _filterLabel,
              onSelected: (f) => setState(() => _filter = f),
            ),
          ],
        ),
        const SizedBox(height: 14),

        eventsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
                child: CircularProgressIndicator(color: AppColors.accent)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Center(
              child: Text('No se pudieron cargar los eventos.',
                  style: AppTextStyles.caption),
            ),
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
        Center(
          child: ElevatedButton.icon(
            onPressed: _createEvent,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Crear evento'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
          ),
        ),

        if (announcements.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text('Anuncios', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 12),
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
    return PopupMenuButton<_EventFilter>(
      onSelected: onSelected,
      color: AppColors.surface,
      itemBuilder: (_) => const [
        PopupMenuItem(value: _EventFilter.todos, child: Text('Todos')),
        PopupMenuItem(value: _EventFilter.apuntado, child: Text('Apuntado')),
        PopupMenuItem(value: _EventFilter.mios, child: Text('Míos')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.event_busy_rounded,
              size: 48, color: AppColors.textDisabled),
          const SizedBox(height: 12),
          Text('No hay eventos abiertos',
              style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('Crea uno y sé el primero en convocar.',
              style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item});
  final AnnouncementModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, style: AppTextStyles.titleLarge),
            if (item.body.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(item.body,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}
