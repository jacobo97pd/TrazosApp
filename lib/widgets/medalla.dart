import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../l10n/progression_localizations.dart';
import '../progression/achievement.dart';
import 'trazo.dart';
import 'trazo_vivo.dart';

/// Render de una medalla según categoría (forma) y rareza (material).
class MedallaImagen extends StatelessWidget {
  const MedallaImagen(this.logro,
      {super.key, this.size = 64, this.conseguida = true});
  final Achievement logro;
  final double size;
  final bool conseguida;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      'assets/renders/medalla_${logro.category.name}_${logro.rarity.name}.webp',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (conseguida) return img;
    return Opacity(
      opacity: 0.38,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.21, 0.72, 0.07, 0, 0, //
          0.21, 0.72, 0.07, 0, 0, //
          0.21, 0.72, 0.07, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: img,
      ),
    );
  }
}

String nombreRareza(AppLocalizations l, AchievementRarity r) => switch (r) {
      AchievementRarity.common => l.rarityCommon,
      AchievementRarity.uncommon => l.rarityUncommon,
      AchievementRarity.rare => l.rarityRare,
      AchievementRarity.epic => l.rarityEpic,
      AchievementRarity.legendary => l.rarityLegendary,
    };

/// Rejilla de medallas: primero las conseguidas y las más cercanas a caer.
class RejillaMedallas extends StatelessWidget {
  const RejillaMedallas({super.key, required this.estados, this.maximo});
  final List<AchievementStatus> estados;
  final int? maximo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orden = [...estados]..sort((a, b) {
        if (a.unlocked != b.unlocked) return a.unlocked ? -1 : 1;
        if (a.unlocked) return b.unlockedAt!.compareTo(a.unlockedAt!);
        return b.progress.compareTo(a.progress);
      });
    final vistos = maximo == null ? orden : orden.take(maximo!).toList();
    return LayoutBuilder(
      builder: (context, c) {
        final grande = MediaQuery.textScalerOf(context).scale(10) > 11.5;
        final cols = c.maxWidth < 300 || grande ? 3 : 4;
        final ancho = (c.maxWidth - 8 * (cols - 1)) / cols;
        return Wrap(
          spacing: 8,
          runSpacing: 14,
          children: [
            for (final s in vistos)
              SizedBox(
                width: ancho,
                child: Semantics(
                  button: true,
                  label: '${localizedAchievementName(l, s.achievement.id)}, '
                      '${s.unlocked ? nombreRareza(l, s.achievement.rarity) : l.medalLocked}',
                  excludeSemantics: true,
                  onTap: () => mostrarMedalla(context, s),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Haptica.seleccion();
                      mostrarMedalla(context, s);
                    },
                    child: Column(
                      children: [
                        MedallaImagen(s.achievement,
                            size: (ancho * 0.92).clamp(48, 92),
                            conseguida: s.unlocked),
                        const SizedBox(height: 4),
                        Text(
                          localizedAchievementName(l, s.achievement.id),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 12,
                            height: 1.2,
                            color: s.unlocked
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Todas las medallas, en una hoja desplazable.
Future<void> mostrarMedallas(
    BuildContext context, List<AchievementStatus> estados) {
  final l = AppLocalizations.of(context);
  final n = estados.where((s) => s.unlocked).length;
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.96,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          Text(l.medalsTitle, style: AppTextStyles.displayMedium),
          const SizedBox(height: 4),
          Text(l.profileAchievementsProgress(n, estados.length),
              style: AppTextStyles.caption),
          const SizedBox(height: 18),
          RejillaMedallas(estados: estados),
        ],
      ),
    ),
  );
}

/// Ficha de una medalla: material, criterio y progreso o fecha.
Future<void> mostrarMedalla(BuildContext context, AchievementStatus s) {
  final l = AppLocalizations.of(context);
  final a = s.achievement;
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Aterriza(
                    child: MedallaImagen(a, size: 168, conseguida: s.unlocked)),
                const SizedBox(height: 8),
                Text(localizedAchievementName(l, a.id),
                    style: AppTextStyles.displayMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(localizedAchievementDescription(l, a.id),
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
                const SizedBox(height: 18),
                if (s.unlocked)
                  Text(
                    l.medalUnlockedOn(
                        DateFormat.yMMMMd(l.localeName).format(s.unlockedAt!)),
                    style: AppTextStyles.titleMedium,
                    textAlign: TextAlign.center,
                  )
                else ...[
                  TrazoBarra(valor: s.progress, etiqueta: l.medalLocked),
                  const SizedBox(height: 6),
                  Text(
                    '${formatLocalizedNumber(l, s.current)} / '
                    '${formatLocalizedNumber(l, a.target)}',
                    style: AppTextStyles.titleMedium,
                  ),
                ],
                const SizedBox(height: 6),
                Text(nombreRareza(l, a.rarity), style: AppTextStyles.caption),
              ],
            )),
      ),
    ),
  );
}
