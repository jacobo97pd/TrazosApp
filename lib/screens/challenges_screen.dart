import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../progression/achievement.dart';
import '../progression/challenge.dart';
import '../progression/progression_config.dart';
import '../progression/progression_providers.dart';
import '../widgets/celebration_sheet.dart';
import '../widgets/trazo.dart';

class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final challenges = ref.watch(challengeStatusesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.challengesTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: challenges.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _ChallengeCard(status: challenges[i]),
      ),
    );
  }
}

class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.status});
  final ChallengeStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = status.challenge;
    return Panel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrazoLoop(
            progreso: status.progress,
            size: 68,
            child: status.claimed
                ? const Icon(Icons.check_rounded,
                    color: AppColors.textPrimary, size: 26)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_challengeTitle(l, c),
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: 2),
                Text(_challengeDescription(l, c), style: AppTextStyles.caption),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      '${formatLocalizedNumber(l, status.current)} / '
                      '${formatLocalizedNumber(l, c.target)}'
                      '${c.metric == AchievementMetric.totalKm ? ' km' : ''}',
                      style: AppTextStyles.titleLarge,
                    ),
                    Text('+${formatLocalizedNumber(l, _xp(c))} XP',
                        style: AppTextStyles.titleLarge
                            .copyWith(color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                if (status.claimable && !status.claimed)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _ClaimButton(challengeId: c.id),
                  )
                else
                  Text(
                    status.claimed
                        ? l.challengeCompletedStatus
                        : l.challengeInProgressStatus,
                    style: AppTextStyles.caption.copyWith(
                        color: status.claimed ? AppColors.accent : null),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _xp(Challenge c) =>
      ((ProgressionConfig.xpByDifficulty[c.difficulty] ?? 0) *
              (ProgressionConfig.periodMultiplier[c.period] ?? 1.0))
          .round();
}

String _challengeTitle(AppLocalizations l, Challenge challenge) =>
    switch (challenge.id) {
      'ch.km_5' => l.challengeFirst5KmTitle,
      'ch.km_20' => l.challengeLongDistanceRunnerTitle,
      'ch.km_50' => l.challengeHalfCenturyTitle,
      'ch.km_100' => l.challengeCenturionTitle,
      _ => l.challengeFallbackTitle,
    };

String _challengeDescription(AppLocalizations l, Challenge challenge) =>
    switch (challenge.id) {
      'ch.km_5' => l.challengeFirst5KmDescription,
      'ch.km_20' => l.challengeLongDistanceRunnerDescription,
      'ch.km_50' => l.challengeHalfCenturyDescription,
      'ch.km_100' => l.challengeCenturionDescription,
      _ => l.challengeFallbackDescription,
    };

class _ClaimButton extends ConsumerStatefulWidget {
  const _ClaimButton({required this.challengeId});
  final String challengeId;

  @override
  ConsumerState<_ClaimButton> createState() => _ClaimButtonState();
}

class _ClaimButtonState extends ConsumerState<_ClaimButton> {
  bool _busy = false;

  Future<void> _claim() async {
    setState(() => _busy = true);
    try {
      final out = await ref
          .read(progressionControllerProvider)
          .claim(widget.challengeId);
      if (mounted && out != null && out.applied) {
        // La hoja se queda abierta: el botón no debe esperar a que se cierre.
        unawaited(showCelebration(context, out.celebration));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                AppLocalizations.of(context).errorWithDetails(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ElevatedButton(
      onPressed: conToque(_busy ? null : _claim, Haptica.hito),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
      child: _busy
          ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2))
          : Text(l.claimChallenge),
    );
  }
}
