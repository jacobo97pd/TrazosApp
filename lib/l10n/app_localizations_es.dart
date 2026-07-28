// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get welcomeTo => 'Bienvenido a';

  @override
  String get signInSubtitle => 'Inicia sesión para seguir corriendo';

  @override
  String get signUpSubtitle => 'Crea tu cuenta y empieza a conquistar';

  @override
  String get yourName => 'Tu nombre';

  @override
  String get min2Chars => 'Mínimo 2 caracteres';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Email no válido';

  @override
  String get password => 'Contraseña';

  @override
  String get min6Chars => 'Mínimo 6 caracteres';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get passwordsDontMatch => 'Las contraseñas no coinciden';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get orDivider => 'o';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get signInWithStrava => 'Iniciar sesión con Strava';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get noAccountRegister => '¿Sin cuenta? Regístrate';

  @override
  String get haveAccountSignIn => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get legalPrefix => 'Al continuar aceptas los ';

  @override
  String get termsLink => 'Términos';

  @override
  String get legalAnd => ' y la ';

  @override
  String get privacyLink => 'Política de privacidad';

  @override
  String get enterEmailToReset =>
      'Introduce tu email para restablecer la contraseña.';

  @override
  String get resetEmailSent =>
      'Te hemos enviado un correo para restablecer la contraseña.';

  @override
  String resetEmailError(String error) {
    return 'No se pudo enviar el correo: $error';
  }

  @override
  String get cantOpenLink => 'No se pudo abrir el enlace.';

  @override
  String get stravaCancelled => 'Inicio de sesión con Strava cancelado.';

  @override
  String stravaError(String error) {
    return 'Error con Strava: $error';
  }

  @override
  String googleError(String error) {
    return 'Error con Google: $error';
  }

  @override
  String appleError(String error) {
    return 'Error con Apple: $error';
  }
}
