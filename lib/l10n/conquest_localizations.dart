import 'app_localizations.dart';

String localizedConquestModerationStatus(
  AppLocalizations l,
  String status,
) =>
    switch (status) {
      'under_review' => l.conquestUnderReview,
      'hidden' => l.conquestHidden,
      'removed' => l.conquestRemoved,
      _ => l.conquestModerationStatus(status),
    };
