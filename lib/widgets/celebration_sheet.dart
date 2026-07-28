import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../l10n/progression_localizations.dart';
import '../progression/runner_progress.dart';
import 'star_rating.dart';

/// Muestra UNA sola celebración agrupada (XP + subida de nivel + logros).
Future<void> showCelebration(BuildContext context, CelebrationSummary c) {
  if (!c.hasSomething) return Future.value();
  final l = AppLocalizations.of(context);
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.celebration_rounded,
              color: AppColors.gold, size: 44),
          const SizedBox(height: 12),
          Text(l.challengeCompletedCelebration,
              style: AppTextStyles.headlineMedium, textAlign: TextAlign.center),
          if (c.xpGained > 0) ...[
            const SizedBox(height: 6),
            Text('+${formatLocalizedNumber(l, c.xpGained)} XP',
                style: AppTextStyles.headlineLarge
                    .copyWith(color: AppColors.accent)),
          ],
          if (c.leveledUp) ...[
            const SizedBox(height: 12),
            Text(l.levelReached(c.toLevel), style: AppTextStyles.titleLarge),
            if (c.starChanged) ...[
              const SizedBox(height: 8),
              StarRating(stars: c.toStar.stars, size: 26),
              Text(_starLabel(l, c.toStar.stars), style: AppTextStyles.caption),
            ],
          ],
          if (c.newAchievements.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            for (final a in c.newAchievements)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(a.icon, color: AppColors.gold),
                title: Text(l.newAchievement(localizedAchievementName(l, a.id)),
                    style: AppTextStyles.bodyMedium),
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
