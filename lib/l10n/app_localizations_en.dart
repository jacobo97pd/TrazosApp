// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeTo => 'Welcome to';

  @override
  String get signInSubtitle => 'Sign in to keep running';

  @override
  String get signUpSubtitle => 'Create your account and start conquering';

  @override
  String get yourName => 'Your name';

  @override
  String get min2Chars => 'At least 2 characters';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get password => 'Password';

  @override
  String get min6Chars => 'At least 6 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get signInWithStrava => 'Sign in with Strava';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get noAccountRegister => 'No account? Sign up';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get legalPrefix => 'By continuing you accept the ';

  @override
  String get termsLink => 'Terms';

  @override
  String get legalAnd => ' and the ';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get enterEmailToReset => 'Enter your email to reset your password.';

  @override
  String get resetEmailSent =>
      'We\'ve sent you an email to reset your password.';

  @override
  String resetEmailError(String error) {
    return 'Couldn\'t send the email: $error';
  }

  @override
  String get cantOpenLink => 'Couldn\'t open the link.';

  @override
  String get stravaCancelled => 'Strava sign-in cancelled.';

  @override
  String stravaError(String error) {
    return 'Strava error: $error';
  }

  @override
  String googleError(String error) {
    return 'Google error: $error';
  }

  @override
  String appleError(String error) {
    return 'Apple error: $error';
  }
}
