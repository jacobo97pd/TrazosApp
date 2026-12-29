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

/// Área legible: m² hasta una hectárea, km² a partir de ahí.
String localizedArea(AppLocalizations l, num squareMeters) =>
    squareMeters >= 10000
        ? l.areaSquareKilometers(
            formatLocalizedNumber(l, squareMeters / 1000000, decimalDigits: 2))
        : l.areaSquareMeters(formatLocalizedNumber(l, squareMeters));

/// Duración de carrera; con horas en cuanto pasa de los 60 minutos.
String formatRunDuration(int seconds) {
  String dos(int n) => n.toString().padLeft(2, '0');
  final h = seconds ~/ 3600, m = seconds ~/ 60 % 60, s = seconds % 60;
  return h > 0 ? '$h:${dos(m)}:${dos(s)}' : '${dos(m)}:${dos(s)}';
}

/// Ritmo min/km. Redondea sobre el total de segundos para no dar «5:60».
String formatPace(double minPerKm) {
  if (minPerKm <= 0 || !minPerKm.isFinite) return '--:--';
  final total = (minPerKm * 60).round();
  return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
}
