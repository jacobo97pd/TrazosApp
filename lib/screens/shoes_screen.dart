import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../shoes/running_shoe.dart';
import '../shoes/shoe_providers.dart';
import '../shoes/shoe_wear_estimator.dart';
import '../widgets/trazo.dart';

class ShoesScreen extends ConsumerWidget {
  const ShoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shoesAsync = ref.watch(shoesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l.shoesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: l.syncWithStrava,
            onPressed: conToque(() => _sync(context, ref)),
          ),
        ],
      ),
      body: shoesAsync.when(
        loading: () => const TrazoCargando(),
        error: (e, _) => EstadoVacioCentrado(
            child: EstadoVacio(titulo: l.errorWithDetails(e.toString()))),
        data: (shoes) => shoes.isEmpty
            ? _Empty(onSync: conToque(() => _sync(context, ref))!)
            : _ShoeList(shoes: shoes),
      ),
    );
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(l.shoesSyncing)));
    final n = await ref.read(shoeSyncControllerProvider).sync();
    messenger.showSnackBar(SnackBar(
      content: Text(n < 0 ? l.shoesConnectStravaToImport : l.shoesSynced),
    ));
  }
}

class _ShoeList extends StatelessWidget {
  const _ShoeList({required this.shoes});
  final List<RunningShoe> shoes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final active = shoes.where((s) => s.status != ShoeStatus.retired).toList();
    final totalKm =
        shoes.fold<double>(0, (s, e) => s + e.totalDistanceMeters) / 1000;
    RunningShoe? main;
    for (final s in active) {
      if (s.isPrimary) main = s;
    }
    main ??= active.isNotEmpty ? active.first : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Dato(
                valor: formatLocalizedNumber(l, totalKm),
                etiqueta: l.shoesTotalKm,
                tamano: 52,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Dato(
                valor: formatLocalizedNumber(l, active.length),
                etiqueta: l.shoesActivePairs,
                tamano: 52,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        for (final s in shoes) _ShoeCard(shoe: s, principal: s == main),
      ],
    );
  }
}

class _ShoeCard extends StatelessWidget {
  const _ShoeCard({required this.shoe, required this.principal});
  final RunningShoe shoe;
  final bool principal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final wear = const ShoeWearEstimator().estimate(ShoeWearInput(
      distanceMeters: shoe.totalDistanceMeters,
      limitMeters: shoe.recommendedMaxDistanceMeters,
    ));
    final km = formatLocalizedNumber(l, shoe.totalDistanceMeters / 1000);
    final pct = (wear.percent / 100).clamp(0.0, 1.0);
    final color = wear.percent >= 100
        ? AppColors.accent
        : wear.percent >= 85
            ? AppColors.gold
            : AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const RenderTrazos('zapatilla', ancho: 76),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shoe.displayName,
                          style: AppTextStyles.headlineMedium),
                      Text(
                        [
                          if (principal) l.shoesPrimary,
                          shoe.source == ShoeSource.strava
                              ? 'Strava'
                              : 'Trazos',
                        ].join(' · '),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(l.distanceKilometers(km),
                    style: AppTextStyles.headlineMedium),
              ],
            ),
            const SizedBox(height: 12),
            TrazoBarra(valor: pct, color: color),
            const SizedBox(height: 6),
            Text(_wearMessage(l, shoe, wear),
                style: AppTextStyles.caption
                    .copyWith(color: wear.percent >= 85 ? color : null)),
          ],
        ),
      ),
    );
  }
}

String _wearMessage(
  AppLocalizations l,
  RunningShoe shoe,
  ShoeWearEstimate wear,
) {
  if (shoe.recommendedMaxDistanceMeters <= 0) {
    return l.shoeWearConfigureLimit;
  }
  return switch (wear.status) {
    WearStatus.nueva => l.shoeWearLikeNew,
    WearStatus.buenEstado => l.shoeWearGoodCondition,
    WearStatus.usoAvanzado => l.shoeWearAdvancedUse,
    WearStatus.revisar => l.shoeWearCheckSole,
    WearStatus.sustitucion => l.shoeWearReplacementRecommended,
  };
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onSync});
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacioCentrado(
      child: Column(
        children: [
          EstadoVacio(
            titulo: l.shoesEmptyTitle,
            detalle: l.shoesEmptyDescription,
            render: 'zapatilla',
            accion: ElevatedButton.icon(
              onPressed: onSync,
              icon: const Icon(Icons.sync_rounded, size: 20),
              label: Text(l.syncWithStrava),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(l.shoeWearDisclaimer,
                style: AppTextStyles.caption, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
