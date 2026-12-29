import 'package:flutter/services.dart';

/// Vibración corta según el peso de la acción.
abstract final class Haptica {
  static void seleccion() => HapticFeedback.selectionClick();
  static void toque() => HapticFeedback.lightImpact();
  static void accion() => HapticFeedback.mediumImpact();
  static void hito() => HapticFeedback.heavyImpact();
}

/// Envuelve un callback para que vibre al pulsarlo. Conserva el `null`, así el
/// botón sigue deshabilitado cuando no hay acción.
VoidCallback? conToque(VoidCallback? accion,
        [VoidCallback vibrar = Haptica.toque]) =>
    accion == null
        ? null
        : () {
            vibrar();
            accion();
          };
