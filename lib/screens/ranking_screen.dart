import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/club_model.dart';
import '../models/user_model.dart';

// ── Acento LOCAL de la pantalla de Ranking (verde lima). El resto de la app
// sigue usando el rosa de AppColors.accent. ─────────────────────────────────
const _lime = Color(0xFFC6F135);
const _rankOrange = Color(0xFFFF7A2F);
const _rankSilver = Color(0xFF8A8AA0);

// Score combinado: todas las zonas valen igual; suma zonas y km recorridos.
int _scoreFor(int zones, double km) =>
    zones * AppConstants.scorePerZone + (km * AppConstants.scorePerKm).round();

final _soloRankingProvider = StreamProvider.autoDispose<List<UserModel>>((ref) {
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

final _clubRankingProvider = StreamProvider.autoDispose<List<ClubModel>>((ref) {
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        children: [
          const _RankingHeader(),
          const SizedBox(height: 18),
          _SegmentedToggle(
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 18),
          _tab == 0 ? const _ClubRankingTab() : const _SoloRankingTab(),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

// ── Cabecera con foto a sangre ───────────────────────────────────────────────
class _RankingHeader extends StatelessWidget {
  const _RankingHeader();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mediaQuery = MediaQuery.of(context);
    final topPad = mediaQuery.padding.top;
    final compactPortrait = mediaQuery.size.width < 600;
    final height = 288.0 + topPad;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.background),
          // Foto (si aún no está el asset, degrada a un degradado oscuro).
          Image.asset(
            'assets/images/ranking-fondo-localized.png',
            fit: compactPortrait ? BoxFit.fitWidth : BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A1D14), Color(0xFF0A0A0F)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: topPad + 20,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                l.rankingHeroTagline,
                maxLines: 1,
                style: const TextStyle(
                  color: _lime,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          // Solo un fundido inferior con el fondo; el rótulo "RANKING" viene
          // incrustado en la propia imagen.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x00000000), AppColors.background],
                stops: [0.6, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Toggle RUNCLUBS / SOLOS ──────────────────────────────────────────────────
class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _segment(0, l.rankingRunClubsTab, Icons.groups_rounded),
          Container(width: 1, height: 26, color: AppColors.border),
          _segment(1, l.rankingSoloTab, Icons.directions_run_rounded),
        ],
      ),
    );
  }

  Widget _segment(int i, String label, IconData icon) {
    final selected = index == i;
    final color = selected ? _lime : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => onChanged(i),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClubRankingTab extends ConsumerWidget {
  const _ClubRankingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(_clubRankingProvider).when(
          loading: () => const _RankingLoading(),
          error: (e, _) => _RankingErrorState(message: e.toString()),
          data: (clubs) => _RankingContent(
            entries: _sortEntries(
              clubs.map((club) => _entryFromClub(club, l)),
            ),
          ),
        );
  }
}

class _SoloRankingTab extends ConsumerWidget {
  const _SoloRankingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(_soloRankingProvider).when(
          loading: () => const _RankingLoading(),
          error: (e, _) => _RankingErrorState(message: e.toString()),
          data: (users) => _RankingContent(
            entries: _sortEntries(
              users.map((user) => _entryFromUser(user, l)),
            ),
          ),
        );
  }
}

class _RankingContent extends StatelessWidget {
  const _RankingContent({required this.entries});

  final List<RankingEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const RankingEmptyState();

    final top = entries.take(3).toList();
    final rest = entries.skip(3).toList();

    return Column(
      children: [
        for (var i = 0; i < top.length; i++)
          _RankCard(rank: i + 1, entry: top[i]),
        const SizedBox(height: 12),
        const _SectionHeader(),
        const SizedBox(height: 12),
        if (rest.isEmpty)
          const _BattleBanner()
        else
          for (var i = 0; i < rest.length; i++)
            _RankRow(rank: 4 + i, entry: rest[i]),
      ],
    );
  }
}

// ── Tarjeta de podio (top 3), lista vertical como el mockup ─────────────────
class _RankCard extends StatelessWidget {
  const _RankCard({required this.rank, required this.entry});

  final int rank;
  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final champion = rank == 1;
    final rankColor = switch (rank) {
      1 => _lime,
      2 => AppColors.textPrimary,
      _ => _rankOrange,
    };
    final avatarColor = switch (rank) {
      1 => _lime,
      2 => _rankSilver,
      _ => _rankOrange,
    };
    final kmColor = champion ? _lime : AppColors.textPrimary;

    final card = Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: champion ? const Color(0xFF14170D) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: champion ? _lime.withValues(alpha: 0.85) : AppColors.border,
          width: champion ? 1.5 : 1,
        ),
        boxShadow: champion
            ? [
                BoxShadow(
                  color: _lime.withValues(alpha: 0.22),
                  blurRadius: 26,
                  spreadRadius: -6,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: rankColor,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 8),
          champion
              ? _ChampionAvatar(entry: entry)
              : _CircleAvatar(entry: entry, color: avatarColor, size: 54),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: champion ? 20 : 17,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                _TerritoryLine(entry: entry),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _DistanceStat(km: entry.km, color: kmColor, big: champion),
          if (!champion) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, champion ? 14 : 10),
      child: champion
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                card,
                Positioned(
                  right: -1,
                  top: 18,
                  bottom: 18,
                  child: Container(
                    width: 6,
                    decoration: BoxDecoration(
                      color: _lime,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            )
          : card,
    );
  }
}

// Filas del "resto del ranking" (rank >= 4).
class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.entry});

  final int rank;
  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _CircleAvatar(entry: entry, color: AppColors.border, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.name,
                    style: AppTextStyles.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  _TerritoryLine(entry: entry),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _DistanceStat(
                km: entry.km, color: AppColors.textPrimary, big: false),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _TerritoryLine extends StatelessWidget {
  const _TerritoryLine({required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.landscape_outlined,
            size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l.rankingTerritoryArea(_formatArea(entry.areaM2, l)),
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _DistanceStat extends StatelessWidget {
  const _DistanceStat({
    required this.km,
    required this.color,
    required this.big,
  });

  final double km;
  final Color color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.rankingTotalDistance,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 2),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: _formatKm(km, l.localeName),
                style: TextStyle(
                  color: color,
                  fontSize: big ? 30 : 22,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              TextSpan(
                text: ' ${l.rankingKilometersUnit}',
                style: TextStyle(
                  color: color.withValues(alpha: 0.9),
                  fontSize: big ? 13 : 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l.rankingRestTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.rankingViewAll,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded,
                    size: 18, color: AppColors.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BattleBanner extends StatelessWidget {
  const _BattleBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _lime.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_fire_department_rounded,
                  color: _lime, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.rankingBattleTopTen,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

// ── Avatares ─────────────────────────────────────────────────────────────────
class _ChampionAvatar extends StatelessWidget {
  const _ChampionAvatar({required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context) {
    const size = 62.0;
    final url = entry.imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;
    Widget fallback() => const Center(
          child:
              Icon(Icons.directions_run_rounded, color: Colors.white, size: 28),
        );
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _HexBorderPainter(color: _lime, strokeWidth: 2.4),
        child: ClipPath(
          clipper: _HexClipper(),
          child: Container(
            color: AppColors.surfaceAlt,
            alignment: Alignment.center,
            child: hasUrl
                ? CachedNetworkImage(
                    imageUrl: url,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => fallback(),
                    errorWidget: (_, __, ___) => fallback(),
                  )
                : fallback(),
          ),
        ),
      ),
    );
  }
}

class _CircleAvatar extends StatelessWidget {
  const _CircleAvatar({
    required this.entry,
    required this.color,
    required this.size,
  });

  final RankingEntry entry;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = entry.imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: CircleAvatar(
        backgroundColor: AppColors.surfaceAlt,
        // foregroundImage con onError: si falla la carga, muestra el child.
        foregroundImage: hasUrl ? CachedNetworkImageProvider(url) : null,
        onForegroundImageError: hasUrl ? (_, __) {} : null,
        child: Text(
          entry.initials,
          style: TextStyle(
            color: color == AppColors.border ? AppColors.textSecondary : color,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.3,
          ),
        ),
      ),
    );
  }
}

// Hexágono de lados planos arriba/abajo (puntas a izquierda y derecha).
class _HexClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    return Path()
      ..moveTo(w * 0.25, 0)
      ..lineTo(w * 0.75, 0)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * 0.75, h)
      ..lineTo(w * 0.25, h)
      ..lineTo(0, h * 0.5)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _HexBorderPainter extends CustomPainter {
  const _HexBorderPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(w * 0.25, 0)
      ..lineTo(w * 0.75, 0)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * 0.75, h)
      ..lineTo(w * 0.25, h)
      ..lineTo(0, h * 0.5)
      ..close();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HexBorderPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

// ── Estados ──────────────────────────────────────────────────────────────────
class RankingEmptyState extends StatelessWidget {
  const RankingEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _lime.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: _lime.withValues(alpha: 0.34)),
            ),
            child:
                const Icon(Icons.emoji_events_rounded, color: _lime, size: 38),
          ),
          const SizedBox(height: 18),
          Text(l.rankingEmptyTitle,
              style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l.rankingEmptySubtitle,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _RankingErrorState extends StatelessWidget {
  const _RankingErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.gold, size: 36),
          const SizedBox(height: 12),
          Text(l.rankingLoadError,
              style: AppTextStyles.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l.errorWithDetails(message),
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RankingLoading extends StatelessWidget {
  const _RankingLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, i == 0 ? 14 : 8),
            child: _RowSkeleton(champion: i == 0),
          ),
      ],
    );
  }
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton({required this.champion});

  final bool champion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      height: champion ? 94 : 70,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(champion ? 18 : 14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const _SkeletonBox(width: 24, height: 30),
          const SizedBox(width: 12),
          _SkeletonCircle(size: champion ? 58 : 42),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBox(width: 140, height: 14),
                SizedBox(height: 8),
                _SkeletonBox(width: 90, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const _SkeletonBox(width: 56, height: 26),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _SkeletonCircle extends StatelessWidget {
  const _SkeletonCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ── Modelo y helpers de datos (sin cambios de lógica) ───────────────────────
class RankingEntry {
  const RankingEntry({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.zones,
    required this.km,
    required this.score,
    required this.initials,
    required this.accentColor,
    this.areaM2 = 0,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String subtitle;
  final int zones;
  final double km;
  final int score;
  final double areaM2;
  final String initials;
  final Color accentColor;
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
    km: club.totalKm,
    score: _scoreFor(club.totalZones, club.totalKm),
    initials: _initials(club.name),
    accentColor: AppColors.cyan,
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
    subtitle: l.rankingLevel(user.level),
    zones: user.capturedZones.length,
    km: user.totalKm,
    areaM2: user.totalAreaM2,
    score: user.totalAreaM2.round(),
    initials: _initials(name),
    accentColor: AppColors.accent,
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

String _initials(String value) {
  final words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  if (words.isEmpty) return '??';
  if (words.length == 1) {
    final word = words.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${words.first.substring(0, 1)}${words.last.substring(0, 1)}'
      .toUpperCase();
}

String _formatKm(double km, String localeName) {
  final decimalDigits = km >= 100 || km == km.roundToDouble() ? 0 : 1;
  return NumberFormat.decimalPatternDigits(
    locale: localeName,
    decimalDigits: decimalDigits,
  ).format(km);
}

String _formatArea(double m2, AppLocalizations l) {
  if (m2 >= 100000) {
    final value = NumberFormat.decimalPatternDigits(
      locale: l.localeName,
      decimalDigits: 1,
    ).format(m2 / 1000000);
    return l.rankingSquareKilometers(value);
  }
  if (m2 >= 10000) {
    final value = NumberFormat.decimalPatternDigits(
      locale: l.localeName,
      decimalDigits: 2,
    ).format(m2 / 1000000);
    return l.rankingSquareKilometers(value);
  }
  final value = NumberFormat.decimalPatternDigits(
    locale: l.localeName,
    decimalDigits: 0,
  ).format(m2);
  return l.rankingSquareMeters(value);
}
