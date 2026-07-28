import 'package:intl/intl.dart';

import 'app_localizations.dart';

String formatLocalizedNumber(
  AppLocalizations l,
  num value, {
  int decimalDigits = 0,
}) {
  return NumberFormat.decimalPatternDigits(
    locale: l.localeName,
    decimalDigits: decimalDigits,
  ).format(value);
}

String localizedRunnerName(AppLocalizations l, String? name) {
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? l.runnerFallbackName : trimmed;
}
