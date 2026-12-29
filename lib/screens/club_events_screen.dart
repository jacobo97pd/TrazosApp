import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/trazo.dart';

class ClubEventsScreen extends ConsumerWidget {
  const ClubEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final clubId = ref.watch(userProfileProvider).valueOrNull?.clubId;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.clubEventsTitle)),
      floatingActionButton: clubId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.createEvent),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.communityCreateEvent,
                  style: AppTextStyles.titleLarge
                      .copyWith(color: AppColors.onAccent)),
            ),
      body: clubId == null
          ? Center(child: Text(l.notInAClub))
          : ref.watch(clubEventsProvider(clubId)).when(
                loading: () => const TrazoCargando(),
                error: (e, _) => EstadoVacioCentrado(
                    child:
                        EstadoVacio(titulo: l.errorWithDetails(e.toString()))),
                data: (events) {
                  if (events.isEmpty) return const _EmptyEvents();
                  // Próximos primero (por fecha), pasados al final.
                  final sorted = [...events]..sort((a, b) {
                      if (a.isPast != b.isPast) return a.isPast ? 1 : -1;
                      return a.dateTime.compareTo(b.dateTime);
                    });
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                    itemCount: sorted.length,
                    itemBuilder: (_, i) => EventCard(event: sorted[i]),
                  );
                },
              ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacioCentrado(
      child: EstadoVacio(
        titulo: l.clubEventsEmptyTitle,
        detalle: l.clubEventsEmptyDescription,
        render: 'salida',
      ),
    );
  }
}
