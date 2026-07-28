import 'package:cloud_functions/cloud_functions.dart';

import '../services/strava_service.dart';
import 'app_localizations.dart';

String localizedStravaErrorDetails(
  AppLocalizations l,
  Object error,
) {
  if (error is StravaServiceException) {
    return switch (error.failure) {
      StravaFailure.browserOpen => l.stravaBrowserOpenFailure,
      StravaFailure.timeout => l.stravaTimeoutFailure,
      StravaFailure.sessionExpired => l.stravaSessionExpiredFailure,
      StravaFailure.rateLimited => l.stravaRateLimitFailure,
    };
  }
  if (error is FirebaseFunctionsException) {
    return switch (error.code) {
      'unauthenticated' => l.stravaAuthenticationRequiredFailure,
      'invalid-argument' => l.stravaInvalidRequestFailure,
      'unavailable' => l.stravaUnavailableFailure,
      'permission-denied' => l.stravaAuthorizationRejectedFailure,
      'internal' => l.stravaInvalidResponseFailure,
      _ => l.stravaInvalidResponseFailure,
    };
  }

  return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
}
