import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../core/haptics.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../models/club_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/trazo.dart';

// Score combinado: todas las zonas valen igual; suma zonas y km recorridos.
int _scoreFor(int zones, double km) =>
    zones * AppConstants.scorePerZone + (km * AppConstants.scorePerKm).round();

final soloRankingProvider = StreamProvider.autoDispose<List<UserModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('totalKm', descending: true)
      .limit(100)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => UserModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
          .toList());
});

final clubRankingProvider = StreamProvider.autoDispose<List<ClubModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('clubs')
      .orderBy('totalZones', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => ClubModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>))
          .toList());
});

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  int _tab = 0; // 0 = RunClubs, 1 = Solos

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navRanking)),
      body: ListView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PestanasTrazo(
              textos: [l.rankingRunClubsTab, l.rankingSoloTab],
              activa: _tab,
              onCambio: (i) => setState(() => _tab = i),
            ),
          ),
          const SizedBox(height: 20),
          _tab == 0 ? const _ClubRankingTab() : const _SoloRankingTab(),
        ],
      ),
    );
  }
}

class _ClubRankingTab extends ConsumerWidget {
  const _ClubRankingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(clubRankingProvider).when(
          loading: () => const _Cargando(),
          error: (e, _) => _RankingErrorState(message: e.toString()),
          data: (clubs) => _RankingContent(
            mio: ref.watch(userProfileProvider).valueOrNull?.clubId,
            entries: _sortEntries(clubs.map((c) => _entryFromClub(c, l))),
          ),
        );
  }
}

class _SoloRankingTab extends ConsumerWidget {
  const _SoloRankingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(soloRankingProvider).when(
          loading: () => const _Cargando(),
          error: (e, _) => _RankingErrorState(message: e.toString()),
          data: (users) => _RankingContent(
            mio: ref.watch(authStateProvider).valueOrNull?.uid,
            entries: _sortEntries(users.map((u) => _entryFromUser(u, l))),
          ),
        );
  }
}

class _RankingContent extends StatelessWidget {
  const _RankingContent({required this.entries, required this.mio});

  final List<RankingEntry> entries;

  /// Id del corredor o club del usuario, para resaltar su puesto.
  final String? mio;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const RankingEmptyState();
    final l = AppLocalizations.of(context);
    final rest = entries.skip(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Podio(top: entries.take(3).toList(), mio: mio),
          const SizedBox(height: 28),
          if (rest.isEmpty)
            Text(l.rankingBattleTopTen,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary))
          else ...[
            TituloSeccion(l.rankingRestTitle),
            for (final (i, e) in rest.indexed)
              _Fila(puesto: i + 4, entry: e, mio: e.id == mio),
          ],
        ],
      ),
    );
  }
}

/// Lo que ordena cada ranking: zonas en clubes, territorio en corredores.
String _valor(AppLocalizations l, RankingEntry e) =>
    e.isClub ? l.zonesCount(e.zones) : localizedArea(l, e.areaM2);

String _km(AppLocalizations l, RankingEntry e) =>
    '${formatLocalizedNumber(l, e.km, decimalDigits: e.km >= 100 || e.km == e.km.roundToDouble() ? 0 : 1)}'
    ' ${l.rankingKilometersUnit}';

VoidCallback? _abrir(BuildContext context, RankingEntry e) => e.isClub
    ? null
    : conToque(() => context.push('${AppRoutes.runner}/${e.id}'));

// ── Podio: tres azoteas, el cerco rojo rodea la más alta ─────────────────────
class _Podio extends StatelessWidget {
  const _Podio({required this.top, required this.mio});
  final List<RankingEntry> top;
  final String? mio;

  // Centro horizontal y altura de cada azotea dentro del render.
  static const _sitios = [(0.5, 0.0), (0.188, 0.277), (0.812, 0.465)];
  static const _proporcion = 1054 / 516;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, h = w / _proporcion;
        final base = (w * 0.2).clamp(54.0, 84.0);
        double lado(int i) => i == 0 ? base * 1.2 : base;
        final aire = lado(0) - 4;
        return Column(
          children: [
            SizedBox(
              height: h + aire,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: RenderTrazos('podio', ancho: w)),
                  for (final (i, e) in top.indexed)
                    Positioned(
                      left: w * _sitios[i].$1 - lado(i) / 2,
                      top: aire + h * _sitios[i].$2 - lado(i) + 4,
                      child: GestureDetector(
                        excludeFromSemantics: true,
                        onTap: _abrir(context, e),
                        child: AvatarTrazos(
                          nombre: e.name,
                          foto: e.imageUrl,
                          size: lado(i),
                          anillo:
                              i == 0 ? AppColors.trazo : AppColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final i in const [1, 0, 2])
                  Expanded(
                    child: i < top.length
                        ? _Pedestal(
                            puesto: i + 1, entry: top[i], mio: top[i].id == mio)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Pedestal extends StatelessWidget {
  const _Pedestal(
      {required this.puesto, required this.entry, required this.mio});
  final int puesto;
  final RankingEntry entry;
  final bool mio;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: _abrir(context, entry),
      borderRadius: BorderRadius.circular(10),
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            children: [
              Text('$puesto',
                  style: AppTextStyles.cifra(34,
                      color: puesto == 1
                          ? AppColors.accent
                          : AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(mio && !entry.isClub ? l.rankingYou : entry.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge.copyWith(
                      height: 1.15, color: mio ? AppColors.accent : null)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(_valor(l, entry), style: AppTextStyles.titleMedium),
              ),
              Text(_km(l, entry), style: AppTextStyles.caption),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.puesto, required this.entry, required this.mio});

  final int puesto;
  final RankingEntry entry;
  final bool mio;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MergeSemantics(
        child: Panel(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          color: mio ? AppColors.surfaceAlt : AppColors.surface,
          borde: mio ? AppColors.accent : null,
          onTap: _abrir(context, entry),
          child: Row(
            children: [
              SizedBox(
                width: 38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$puesto', style: AppTextStyles.cifra(26)),
                ),
              ),
              const SizedBox(width: 6),
              AvatarTrazos(nombre: entry.name, foto: entry.imageUrl, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mio && !entry.isClub ? l.rankingYou : entry.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium),
                    Text(entry.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_valor(l, entry), style: AppTextStyles.titleLarge),
                  Text(_km(l, entry), style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Estados ──────────────────────────────────────────────────────────────────
class RankingEmptyState extends StatelessWidget {
  const RankingEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacio(
      render: 'podio',
      titulo: l.rankingEmptyTitle,
      detalle: l.rankingEmptySubtitle,
    );
  }
}

class _RankingErrorState extends StatelessWidget {
  const _RankingErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EstadoVacio(
      titulo: l.rankingLoadError,
      detalle: l.errorWithDetails(message),
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 100),
        child: TrazoCargando(size: 72),
      );
}

// ── Modelo y helpers de datos (sin cambios de lógica) ───────────────────────
class RankingEntry {
  const RankingEntry({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.zones,
    this.isClub = false,
    required this.km,
    required this.score,
    this.areaM2 = 0,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String subtitle;
  final int zones;
  final bool isClub;
  final double km;
  final int score;
  final double areaM2;
  final String? imageUrl;
}

RankingEntry _entryFromClub(ClubModel club, AppLocalizations l) {
  final city = club.city.trim();
  final members = l.rankingClubMembers(club.memberCount);
  final subtitle =
      city.isEmpty ? members : l.rankingClubCityMembers(city, members);

  return RankingEntry(
    id: club.id,
    name:
        club.name.trim().isEmpty ? l.rankingDefaultClubName : club.name.trim(),
    subtitle: subtitle,
    zones: club.totalZones,
    isClub: true,
    km: club.totalKm,
    score: _scoreFor(club.totalZones, club.totalKm),
    imageUrl: club.logoUrl,
  );
}

RankingEntry _entryFromUser(UserModel user, AppLocalizations l) {
  final name = user.displayName.trim().isEmpty
      ? l.runnerFallbackName
      : user.displayName.trim();

  return RankingEntry(
    id: user.uid,
    name: name,
    subtitle: l.zonesCount(user.capturedZones.length),
    zones: user.capturedZones.length,
    km: user.totalKm,
    areaM2: user.totalAreaM2,
    score: user.totalAreaM2.round(),
    imageUrl: user.photoUrl,
  );
}

List<RankingEntry> _sortEntries(Iterable<RankingEntry> entries) {
  final sorted = entries.toList();
  sorted.sort((a, b) {
    final score = b.score.compareTo(a.score);
    if (score != 0) return score;
    final zones = b.zones.compareTo(a.zones);
    if (zones != 0) return zones;
    return b.km.compareTo(a.km);
  });
  return sorted;
}
