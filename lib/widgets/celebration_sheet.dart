import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../l10n/progression_localizations.dart';
import '../progression/runner_progress.dart';
import 'medalla.dart';
import 'star_rating.dart';
import 'trazo.dart';

/// Muestra UNA sola celebración agrupada (XP + subida de nivel + logros).
Future<void> showCelebration(BuildContext context, CelebrationSummary c) {
  if (!c.hasSomething) return Future.value();
  final l = AppLocalizations.of(context);
  Haptica.hito();
  final alto = MediaQuery.sizeOf(context).height;
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.paddingOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TrazoQueSeCierra(size: alto < 700 ? 96 : 132),
          const SizedBox(height: 12),
          Text(l.challengeCompletedCelebration,
              style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
          if (c.xpGained > 0) ...[
            const SizedBox(height: 6),
            Text('+${formatLocalizedNumber(l, c.xpGained)} XP',
                style: AppTextStyles.cifra(64, color: AppColors.accent)),
          ],
          if (c.leveledUp) ...[
            const SizedBox(height: 12),
            Text(l.levelReached(c.toLevel),
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineMedium),
            if (c.starChanged) ...[
              const SizedBox(height: 8),
              StarRating(stars: c.toStar.stars, size: 40),
              Text(_starLabel(l, c.toStar.stars), style: AppTextStyles.caption),
            ],
          ],
          if (c.newAchievements.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            for (final a in c.newAchievements)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: MedallaImagen(a, size: 60),
                title:
                    Text(l.newAchievement(localizedAchievementName(l, a.id))),
                subtitle: Text(
                  localizedAchievementDescription(l, a.id),
                  style: AppTextStyles.caption,
                ),
              ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.greatAction),
            ),
          ),
        ],
      ),
    ),
  );
}

String _starLabel(AppLocalizations l, int stars) => switch (stars) {
      1 => l.runnerTierBeginner,
      2 => l.runnerTierConsistent,
      3 => l.runnerTierExperienced,
      4 => l.runnerTierAdvanced,
      5 => l.runnerTierElite,
      _ => '',
    };
