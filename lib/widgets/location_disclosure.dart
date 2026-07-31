import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';

const _kDisclosureAcceptedKey = 'location_disclosure_accepted_v1';

/// Aviso destacado (Prominent Disclosure) exigido por Google Play antes de
/// pedir el permiso de ubicación en segundo plano. Explica qué datos se
/// recopilan, para qué, y que se usan aunque la app esté cerrada, con
/// consentimiento afirmativo. Se muestra una vez y se recuerda la aceptación.
///
/// Devuelve true si el usuario ya lo aceptó (antes o ahora); false si lo
/// rechaza. Solo debe pedirse el permiso de ubicación cuando devuelve true.
Future<bool> ensureLocationDisclosure(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_kDisclosureAcceptedKey) ?? false) return true;
  if (!context.mounted) return false;

  final l = AppLocalizations.of(context);
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Row(
        children: [
          const Icon(Icons.my_location_rounded, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(child: Text(l.locationDisclosureTitle)),
        ],
      ),
      content: Text(
        l.locationDisclosureBody,
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.locationDisclosureDeny),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.locationDisclosureAllow),
        ),
      ],
    ),
  );

  if (accepted == true) {
    await prefs.setBool(_kDisclosureAcceptedKey, true);
    return true;
  }
  return false;
}
