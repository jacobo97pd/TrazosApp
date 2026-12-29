import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get welcomeTo;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @min2Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 2 characters'**
  String get min2Chars;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @min6Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get min6Chars;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @signInWithStrava.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Strava'**
  String get signInWithStrava;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @tabHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I have an account'**
  String get tabHaveAccount;

  /// No description provided for @tabNewAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get tabNewAccount;

  /// No description provided for @youAreIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re in'**
  String get youAreIn;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password doesn\'t match.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'There\'s already an account with that email. Use “I have an account”.'**
  String get authEmailInUse;

  /// No description provided for @authOtherMethod.
  ///
  /// In en, this message translates to:
  /// **'That account signs in another way. Try Google, Apple or Strava.'**
  String get authOtherMethod;

  /// No description provided for @authNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get authNoConnection;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment.'**
  String get authTooManyAttempts;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you in. Please try again.'**
  String get authFailed;

  /// No description provided for @legalPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you accept the '**
  String get legalPrefix;

  /// No description provided for @termsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsLink;

  /// No description provided for @legalAnd.
  ///
  /// In en, this message translates to:
  /// **' and the '**
  String get legalAnd;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLink;

  /// No description provided for @enterEmailToReset.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to reset your password.'**
  String get enterEmailToReset;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent you an email to reset your password.'**
  String get resetEmailSent;

  /// No description provided for @resetEmailError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the email: {error}'**
  String resetEmailError(String error);

  /// No description provided for @cantOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get cantOpenLink;

  /// No description provided for @stravaCancelled.
  ///
  /// In en, this message translates to:
  /// **'Strava sign-in cancelled.'**
  String get stravaCancelled;

  /// No description provided for @stravaError.
  ///
  /// In en, this message translates to:
  /// **'Strava error: {error}'**
  String stravaError(String error);

  /// No description provided for @stravaBrowserOpenFailure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser for Strava.'**
  String get stravaBrowserOpenFailure;

  /// No description provided for @stravaTimeoutFailure.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection.'**
  String get stravaTimeoutFailure;

  /// No description provided for @stravaSessionExpiredFailure.
  ///
  /// In en, this message translates to:
  /// **'Your Strava session has expired. Reconnect it from your profile.'**
  String get stravaSessionExpiredFailure;

  /// No description provided for @stravaRateLimitFailure.
  ///
  /// In en, this message translates to:
  /// **'Strava\'s request limit has been reached. Try again in a few minutes.'**
  String get stravaRateLimitFailure;

  /// No description provided for @stravaAuthenticationRequiredFailure.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in first.'**
  String get stravaAuthenticationRequiredFailure;

  /// No description provided for @stravaInvalidRequestFailure.
  ///
  /// In en, this message translates to:
  /// **'The Strava request is invalid or incomplete.'**
  String get stravaInvalidRequestFailure;

  /// No description provided for @stravaUnavailableFailure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t contact Strava. Try again.'**
  String get stravaUnavailableFailure;

  /// No description provided for @stravaAuthorizationRejectedFailure.
  ///
  /// In en, this message translates to:
  /// **'Strava rejected or expired the authorization.'**
  String get stravaAuthorizationRejectedFailure;

  /// No description provided for @stravaInvalidResponseFailure.
  ///
  /// In en, this message translates to:
  /// **'Strava returned an invalid response.'**
  String get stravaInvalidResponseFailure;

  /// No description provided for @googleError.
  ///
  /// In en, this message translates to:
  /// **'Google error: {error}'**
  String googleError(String error);

  /// No description provided for @appleError.
  ///
  /// In en, this message translates to:
  /// **'Apple error: {error}'**
  String appleError(String error);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @startRunning.
  ///
  /// In en, this message translates to:
  /// **'Start running'**
  String get startRunning;

  /// No description provided for @locationDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Location in the background'**
  String get locationDisclosureTitle;

  /// No description provided for @locationDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'Trazos collects location data to trace your route and capture zones while you run — even when the app is closed or not in use (with the screen locked). Location is only used during an active run and is never shared for advertising.'**
  String get locationDisclosureBody;

  /// No description provided for @locationDisclosureAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get locationDisclosureAllow;

  /// No description provided for @locationDisclosureDeny.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get locationDisclosureDeny;

  /// No description provided for @errorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {details}'**
  String errorWithDetails(String details);

  /// No description provided for @runnerFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Runner'**
  String get runnerFallbackName;

  /// No description provided for @publicVisibility.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get publicVisibility;

  /// No description provided for @newNotification.
  ///
  /// In en, this message translates to:
  /// **'New notification'**
  String get newNotification;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Route not found: {route}'**
  String routeNotFound(String route);

  /// No description provided for @onboardingConquerZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Conquer zones'**
  String get onboardingConquerZonesTitle;

  /// No description provided for @onboardingConquerZonesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Map out routes and capture entire neighborhoods.\nEvery zone you run is yours.'**
  String get onboardingConquerZonesSubtitle;

  /// No description provided for @onboardingCreateClubTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your RunClub'**
  String get onboardingCreateClubTitle;

  /// No description provided for @onboardingCreateClubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Team up, add zones, and dominate\nyour city\'s ranking.'**
  String get onboardingCreateClubSubtitle;

  /// No description provided for @onboardingDefendTerritoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Defend your territory'**
  String get onboardingDefendTerritoryTitle;

  /// No description provided for @onboardingDefendTerritorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t run for 30 days, anyone\ncan take the zone from you.'**
  String get onboardingDefendTerritorySubtitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Conquer the city by running'**
  String get splashTagline;

  /// No description provided for @connectingWithStrava.
  ///
  /// In en, this message translates to:
  /// **'Connecting with Strava…'**
  String get connectingWithStrava;

  /// No description provided for @eventDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get eventDeleteTitle;

  /// No description provided for @eventDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String eventDeleteConfirmation(String title);

  /// No description provided for @eventFeaturedBadge.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get eventFeaturedBadge;

  /// No description provided for @eventEnded.
  ///
  /// In en, this message translates to:
  /// **'Event ended'**
  String get eventEnded;

  /// No description provided for @eventAttendingLeave.
  ///
  /// In en, this message translates to:
  /// **'Attending · Leave'**
  String get eventAttendingLeave;

  /// No description provided for @eventJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get eventJoin;

  /// No description provided for @eventAttendeeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No attendees} =1{1 attendee} other{{count} attendees}}'**
  String eventAttendeeCount(int count);

  /// No description provided for @runnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Runners'**
  String get runnersTitle;

  /// No description provided for @runnersSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your people'**
  String get runnersSearchTitle;

  /// No description provided for @runnersSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow friends and share every conquest.'**
  String get runnersSearchSubtitle;

  /// No description provided for @runnersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get runnersSearchHint;

  /// No description provided for @runnersSearchClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get runnersSearchClearTooltip;

  /// No description provided for @runnersSearchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get runnersSearchMinChars;

  /// No description provided for @runnersSearchLoadError.
  ///
  /// In en, this message translates to:
  /// **'Profiles couldn\'t be loaded.'**
  String get runnersSearchLoadError;

  /// No description provided for @runnersSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No runners match that name.'**
  String get runnersSearchEmpty;

  /// No description provided for @runnersSearchPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'Only people who have chosen to appear in search are shown.'**
  String get runnersSearchPrivacyHint;

  /// No description provided for @runnersSearchResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 profile} other{{count} profiles}}'**
  String runnersSearchResults(int count);

  /// No description provided for @runnersFollowUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the follow.'**
  String get runnersFollowUpdateError;

  /// No description provided for @runnersDiscoverableTitle.
  ///
  /// In en, this message translates to:
  /// **'Let others find me'**
  String get runnersDiscoverableTitle;

  /// No description provided for @runnersDiscoverableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appear in profile searches and Strava suggestions.'**
  String get runnersDiscoverableSubtitle;

  /// No description provided for @runnersRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get runnersRequests;

  /// No description provided for @runnersAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get runnersAccept;

  /// No description provided for @runnersIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get runnersIgnore;

  /// No description provided for @runnersConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get runnersConnections;

  /// No description provided for @runnersNoConnections.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any connections yet.'**
  String get runnersNoConnections;

  /// No description provided for @runnersSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get runnersSuggestions;

  /// No description provided for @runnersSuggestionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Suggestions couldn\'t be loaded.'**
  String get runnersSuggestionsLoadError;

  /// No description provided for @runnersEnableDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Turn on discoverability to see suggestions.'**
  String get runnersEnableDiscovery;

  /// No description provided for @runnersNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No suggestions for now.'**
  String get runnersNoSuggestions;

  /// No description provided for @runnersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get runnersAdd;

  /// No description provided for @runnersRemoveConnection.
  ///
  /// In en, this message translates to:
  /// **'Remove connection'**
  String get runnersRemoveConnection;

  /// No description provided for @runnersBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get runnersBlock;

  /// No description provided for @rankingRunClubsTab.
  ///
  /// In en, this message translates to:
  /// **'RunClubs'**
  String get rankingRunClubsTab;

  /// No description provided for @rankingSoloTab.
  ///
  /// In en, this message translates to:
  /// **'Solo'**
  String get rankingSoloTab;

  /// No description provided for @rankingTerritoryArea.
  ///
  /// In en, this message translates to:
  /// **'{area} territory'**
  String rankingTerritoryArea(String area);

  /// No description provided for @rankingKilometersUnit.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get rankingKilometersUnit;

  /// No description provided for @rankingRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest of the ranking'**
  String get rankingRestTitle;

  /// No description provided for @rankingBattleTopTen.
  ///
  /// In en, this message translates to:
  /// **'The battle for the top 10 has just begun.'**
  String get rankingBattleTopTen;

  /// No description provided for @rankingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'There are no champions yet'**
  String get rankingEmptyTitle;

  /// No description provided for @rankingEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Go for a run and conquer your first zone.'**
  String get rankingEmptySubtitle;

  /// No description provided for @rankingLoadError.
  ///
  /// In en, this message translates to:
  /// **'The ranking couldn\'t be loaded'**
  String get rankingLoadError;

  /// No description provided for @rankingClubMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 runner} other{{count} runners}}'**
  String rankingClubMembers(int count);

  /// No description provided for @rankingClubCityMembers.
  ///
  /// In en, this message translates to:
  /// **'{city} · {members}'**
  String rankingClubCityMembers(String city, String members);

  /// No description provided for @rankingDefaultClubName.
  ///
  /// In en, this message translates to:
  /// **'RunClub'**
  String get rankingDefaultClubName;

  /// No description provided for @rankingLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String rankingLevel(int level);

  /// No description provided for @rankingSquareKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km²'**
  String rankingSquareKilometers(String value);

  /// No description provided for @rankingSquareMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m²'**
  String rankingSquareMeters(String value);

  /// No description provided for @communityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// No description provided for @communityTagline.
  ///
  /// In en, this message translates to:
  /// **'Run, conquer and share.'**
  String get communityTagline;

  /// No description provided for @communityConquestsTab.
  ///
  /// In en, this message translates to:
  /// **'Conquests'**
  String get communityConquestsTab;

  /// No description provided for @communityBoardTab.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get communityBoardTab;

  /// No description provided for @communityFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get communityFilterAll;

  /// No description provided for @communityFilterAttending.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get communityFilterAttending;

  /// No description provided for @communityFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get communityFilterMine;

  /// No description provided for @communityJoinClubToCreateEvents.
  ///
  /// In en, this message translates to:
  /// **'Join a club to create events.'**
  String get communityJoinClubToCreateEvents;

  /// No description provided for @communityOpenEvents.
  ///
  /// In en, this message translates to:
  /// **'Open events'**
  String get communityOpenEvents;

  /// No description provided for @communityOpenEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join in, whether you have a club or not'**
  String get communityOpenEventsSubtitle;

  /// No description provided for @communityEventsLoadError.
  ///
  /// In en, this message translates to:
  /// **'The events couldn\'t be loaded.'**
  String get communityEventsLoadError;

  /// No description provided for @communityCreateEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get communityCreateEvent;

  /// No description provided for @communityAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get communityAnnouncements;

  /// No description provided for @communityNoOpenEvents.
  ///
  /// In en, this message translates to:
  /// **'No open events'**
  String get communityNoOpenEvents;

  /// No description provided for @communityNoOpenEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create one and be the first to bring people together.'**
  String get communityNoOpenEventsSubtitle;

  /// No description provided for @loadingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'…'**
  String get loadingPlaceholder;

  /// No description provided for @countUnavailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get countUnavailable;

  /// No description provided for @followersLabel.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followersLabel;

  /// No description provided for @followingLabel.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingLabel;

  /// No description provided for @runnerLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String runnerLevel(int level);

  /// No description provided for @runnerTierBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get runnerTierBeginner;

  /// No description provided for @runnerTierConsistent.
  ///
  /// In en, this message translates to:
  /// **'Consistent'**
  String get runnerTierConsistent;

  /// No description provided for @runnerTierExperienced.
  ///
  /// In en, this message translates to:
  /// **'Experienced'**
  String get runnerTierExperienced;

  /// No description provided for @runnerTierAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get runnerTierAdvanced;

  /// No description provided for @runnerTierElite.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get runnerTierElite;

  /// No description provided for @runnerTierUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unranked'**
  String get runnerTierUnknown;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsClearCacheDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cache?'**
  String get settingsClearCacheDialogTitle;

  /// No description provided for @settingsClearCacheDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Temporarily saved images (profile photos, logos…) will be deleted. Your account and data will not be affected.'**
  String get settingsClearCacheDialogBody;

  /// No description provided for @settingsClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearAction;

  /// No description provided for @settingsCacheClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared.'**
  String get settingsCacheClearedMessage;

  /// No description provided for @settingsClearCacheError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear the cache: {error}'**
  String settingsClearCacheError(String error);

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacySection;

  /// No description provided for @settingsApplicationSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApplicationSection;

  /// No description provided for @settingsClearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCacheTitle;

  /// No description provided for @settingsClearCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Free up space by deleting temporary images'**
  String get settingsClearCacheSubtitle;

  /// No description provided for @settingsVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionTitle;

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegalSection;

  /// No description provided for @settingsTermsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsOfServiceTitle;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsPrivateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Private account'**
  String get settingsPrivateAccountTitle;

  /// No description provided for @settingsPrivateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only followers you approve will see your conquests and stories. Requests remain pending until you accept them.'**
  String get settingsPrivateAccountSubtitle;

  /// No description provided for @followCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get followCommunityTitle;

  /// No description provided for @followNoFollowersYet.
  ///
  /// In en, this message translates to:
  /// **'No followers yet.'**
  String get followNoFollowersYet;

  /// No description provided for @followNotFollowingAnyoneYet.
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet.'**
  String get followNotFollowingAnyoneYet;

  /// No description provided for @followListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list.'**
  String get followListLoadError;

  /// No description provided for @followRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow requests'**
  String get followRequestsTitle;

  /// No description provided for @followRequestsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load follow requests.'**
  String get followRequestsLoadError;

  /// No description provided for @followRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no pending follow requests.'**
  String get followRequestsEmpty;

  /// No description provided for @followRequestAcceptAction.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get followRequestAcceptAction;

  /// No description provided for @followRequestRejectTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get followRequestRejectTooltip;

  /// No description provided for @blockedRunnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked runners'**
  String get blockedRunnersTitle;

  /// No description provided for @blockedRunnersUnblockDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {displayName}?'**
  String blockedRunnersUnblockDialogTitle(String displayName);

  /// No description provided for @blockedRunnersUnblockDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be able to see each other\'s public content and interact again. Your previous connection won\'t be restored automatically.'**
  String get blockedRunnersUnblockDialogBody;

  /// No description provided for @blockedRunnersUnblockAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedRunnersUnblockAction;

  /// No description provided for @blockedRunnersUnblockedMessage.
  ///
  /// In en, this message translates to:
  /// **'{displayName} has been unblocked.'**
  String blockedRunnersUnblockedMessage(String displayName);

  /// No description provided for @blockedRunnersUnblockError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unblock the runner.'**
  String get blockedRunnersUnblockError;

  /// No description provided for @blockedRunnersAvatarSemantics.
  ///
  /// In en, this message translates to:
  /// **'{displayName}\'s avatar'**
  String blockedRunnersAvatarSemantics(String displayName);

  /// No description provided for @blockedRunnersRelationshipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can\'t see or interact with each other\'s content'**
  String get blockedRunnersRelationshipSubtitle;

  /// No description provided for @blockedRunnersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked any runners'**
  String get blockedRunnersEmptyTitle;

  /// No description provided for @blockedRunnersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You can review and remove your blocks here.'**
  String get blockedRunnersEmptyBody;

  /// No description provided for @blockedRunnersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load blocked runners.'**
  String get blockedRunnersLoadError;

  /// No description provided for @blockedRunnersRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get blockedRunnersRetryAction;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileRunnersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Runners'**
  String get profileRunnersTooltip;

  /// No description provided for @profileCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your running crew'**
  String get profileCommunityTitle;

  /// No description provided for @profileCommunitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find friends and follow their next conquest.'**
  String get profileCommunitySubtitle;

  /// No description provided for @profileFindPeopleAction.
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get profileFindPeopleAction;

  /// No description provided for @profileProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get profileProgressTitle;

  /// No description provided for @profileStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'This season'**
  String get profileStatsTitle;

  /// No description provided for @profileSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get profileSpaceTitle;

  /// No description provided for @profileServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected services'**
  String get profileServicesTitle;

  /// No description provided for @profileSignOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOutAction;

  /// No description provided for @profileNoUserData.
  ///
  /// In en, this message translates to:
  /// **'No user data'**
  String get profileNoUserData;

  /// No description provided for @profileSignOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutDialogTitle;

  /// No description provided for @profileSignOutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to continue.'**
  String get profileSignOutDialogBody;

  /// No description provided for @profileZonesStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get profileZonesStatLabel;

  /// No description provided for @profileTotalKilometersStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Total km'**
  String get profileTotalKilometersStatLabel;

  /// No description provided for @profileMyConquestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My conquests'**
  String get profileMyConquestsTitle;

  /// No description provided for @profileMyConquestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Posts, memories and stories'**
  String get profileMyConquestsSubtitle;

  /// No description provided for @profileBlockedRunnersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and manage your blocks'**
  String get profileBlockedRunnersSubtitle;

  /// No description provided for @profilePendingFollowRequests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pending requests} =1{1 pending request} other{{count} pending requests}}'**
  String profilePendingFollowRequests(int count);

  /// No description provided for @profilePhotoUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get profilePhotoUpdatedMessage;

  /// No description provided for @profileChangePhotoAction.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profileChangePhotoAction;

  /// No description provided for @profilePhotoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo: {error}'**
  String profilePhotoUploadError(String error);

  /// No description provided for @profileStravaTitle.
  ///
  /// In en, this message translates to:
  /// **'Strava'**
  String get profileStravaTitle;

  /// No description provided for @profileStravaConnectionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Strava connection cancelled.'**
  String get profileStravaConnectionCancelled;

  /// No description provided for @profileStravaConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Strava connected as {athleteName}.'**
  String profileStravaConnectedAs(String athleteName);

  /// No description provided for @profileStravaConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to Strava: {error}'**
  String profileStravaConnectionError(String error);

  /// No description provided for @profileStravaDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Strava disconnected.'**
  String get profileStravaDisconnected;

  /// No description provided for @profileStravaDisconnectionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t disconnect from Strava: {error}'**
  String profileStravaDisconnectionError(String error);

  /// No description provided for @profileStravaConnectedId.
  ///
  /// In en, this message translates to:
  /// **'Connected · ID {stravaId}'**
  String profileStravaConnectedId(String stravaId);

  /// No description provided for @profileStravaNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get profileStravaNotConnected;

  /// No description provided for @profileStravaDisconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get profileStravaDisconnectAction;

  /// No description provided for @profileStravaConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get profileStravaConnectAction;

  /// No description provided for @profileXpProgress.
  ///
  /// In en, this message translates to:
  /// **'{currentXp} / {requiredXp} XP'**
  String profileXpProgress(int currentXp, int requiredXp);

  /// No description provided for @profileAchievementsProgress.
  ///
  /// In en, this message translates to:
  /// **'Achievements · {unlocked}/{total}'**
  String profileAchievementsProgress(int unlocked, int total);

  /// No description provided for @profileChallengesAction.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get profileChallengesAction;

  /// No description provided for @profileShoesAction.
  ///
  /// In en, this message translates to:
  /// **'Running shoes'**
  String get profileShoesAction;

  /// No description provided for @runnerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Runner'**
  String get runnerProfileTitle;

  /// No description provided for @runnerProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Runner not found'**
  String get runnerProfileNotFound;

  /// No description provided for @runnerProfilePrivateLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · Private account'**
  String runnerProfilePrivateLevel(int level);

  /// No description provided for @runnerProfileTerritoryStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Territory'**
  String get runnerProfileTerritoryStatLabel;

  /// No description provided for @runnerProfilePrivateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'This account is private'**
  String get runnerProfilePrivateAccountTitle;

  /// No description provided for @runnerProfilePrivateAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Follow this runner to see their conquests and stories.'**
  String get runnerProfilePrivateAccountBody;

  /// No description provided for @runnerProfileFollowRequestedAction.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get runnerProfileFollowRequestedAction;

  /// No description provided for @runnerProfileFollowAction.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get runnerProfileFollowAction;

  /// No description provided for @runnerProfileStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get runnerProfileStoriesTitle;

  /// No description provided for @runnerProfileAreaSquareKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km²'**
  String runnerProfileAreaSquareKilometers(String value);

  /// No description provided for @runnerProfileAreaSquareMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m²'**
  String runnerProfileAreaSquareMeters(String value);

  /// No description provided for @achievementDistanceFirstKmName.
  ///
  /// In en, this message translates to:
  /// **'First kilometer'**
  String get achievementDistanceFirstKmName;

  /// No description provided for @achievementDistanceFirstKmDescription.
  ///
  /// In en, this message translates to:
  /// **'Run your first kilometer.'**
  String get achievementDistanceFirstKmDescription;

  /// No description provided for @achievementDistanceFirst5kName.
  ///
  /// In en, this message translates to:
  /// **'First 5K'**
  String get achievementDistanceFirst5kName;

  /// No description provided for @achievementDistanceFirst5kDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete a 5 km run.'**
  String get achievementDistanceFirst5kDescription;

  /// No description provided for @achievementDistanceFirst10kName.
  ///
  /// In en, this message translates to:
  /// **'First 10K'**
  String get achievementDistanceFirst10kName;

  /// No description provided for @achievementDistanceFirst10kDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete a 10 km run.'**
  String get achievementDistanceFirst10kDescription;

  /// No description provided for @achievementDistanceHalfMarathonName.
  ///
  /// In en, this message translates to:
  /// **'Half marathon'**
  String get achievementDistanceHalfMarathonName;

  /// No description provided for @achievementDistanceHalfMarathonDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete a 21.1 km run.'**
  String get achievementDistanceHalfMarathonDescription;

  /// No description provided for @achievementDistanceMarathonName.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get achievementDistanceMarathonName;

  /// No description provided for @achievementDistanceMarathonDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete a 42.2 km run.'**
  String get achievementDistanceMarathonDescription;

  /// No description provided for @achievementDistanceKm100Name.
  ///
  /// In en, this message translates to:
  /// **'100 km'**
  String get achievementDistanceKm100Name;

  /// No description provided for @achievementDistanceKm100Description.
  ///
  /// In en, this message translates to:
  /// **'Log 100 km in total.'**
  String get achievementDistanceKm100Description;

  /// No description provided for @achievementDistanceKm500Name.
  ///
  /// In en, this message translates to:
  /// **'500 km'**
  String get achievementDistanceKm500Name;

  /// No description provided for @achievementDistanceKm500Description.
  ///
  /// In en, this message translates to:
  /// **'Log 500 km in total.'**
  String get achievementDistanceKm500Description;

  /// No description provided for @achievementDistanceKm1000Name.
  ///
  /// In en, this message translates to:
  /// **'1,000 km'**
  String get achievementDistanceKm1000Name;

  /// No description provided for @achievementDistanceKm1000Description.
  ///
  /// In en, this message translates to:
  /// **'Log 1,000 km in total.'**
  String get achievementDistanceKm1000Description;

  /// No description provided for @achievementConsistencyFirstWeekName.
  ///
  /// In en, this message translates to:
  /// **'First active week'**
  String get achievementConsistencyFirstWeekName;

  /// No description provided for @achievementConsistencyFirstWeekDescription.
  ///
  /// In en, this message translates to:
  /// **'Record your first active week.'**
  String get achievementConsistencyFirstWeekDescription;

  /// No description provided for @achievementConsistencyStreak3Name.
  ///
  /// In en, this message translates to:
  /// **'3-day streak'**
  String get achievementConsistencyStreak3Name;

  /// No description provided for @achievementConsistencyStreak3Description.
  ///
  /// In en, this message translates to:
  /// **'Run 3 days in a row.'**
  String get achievementConsistencyStreak3Description;

  /// No description provided for @achievementConsistencyStreak7Name.
  ///
  /// In en, this message translates to:
  /// **'7-day streak'**
  String get achievementConsistencyStreak7Name;

  /// No description provided for @achievementConsistencyStreak7Description.
  ///
  /// In en, this message translates to:
  /// **'Run 7 days in a row.'**
  String get achievementConsistencyStreak7Description;

  /// No description provided for @achievementConsistencyWeeks4Name.
  ///
  /// In en, this message translates to:
  /// **'Four active weeks'**
  String get achievementConsistencyWeeks4Name;

  /// No description provided for @achievementConsistencyWeeks4Description.
  ///
  /// In en, this message translates to:
  /// **'Log 4 active weeks.'**
  String get achievementConsistencyWeeks4Description;

  /// No description provided for @achievementConsistencyYearName.
  ///
  /// In en, this message translates to:
  /// **'A year of running'**
  String get achievementConsistencyYearName;

  /// No description provided for @achievementConsistencyYearDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay active for 12 consecutive months.'**
  String get achievementConsistencyYearDescription;

  /// No description provided for @achievementExplorationFirstStreetName.
  ///
  /// In en, this message translates to:
  /// **'First street'**
  String get achievementExplorationFirstStreetName;

  /// No description provided for @achievementExplorationFirstStreetDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover your first street.'**
  String get achievementExplorationFirstStreetDescription;

  /// No description provided for @achievementExplorationStreets100Name.
  ///
  /// In en, this message translates to:
  /// **'100 streets'**
  String get achievementExplorationStreets100Name;

  /// No description provided for @achievementExplorationStreets100Description.
  ///
  /// In en, this message translates to:
  /// **'Discover 100 different streets.'**
  String get achievementExplorationStreets100Description;

  /// No description provided for @achievementExplorationFirstNeighborhoodName.
  ///
  /// In en, this message translates to:
  /// **'First neighborhood'**
  String get achievementExplorationFirstNeighborhoodName;

  /// No description provided for @achievementExplorationFirstNeighborhoodDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore your first neighborhood.'**
  String get achievementExplorationFirstNeighborhoodDescription;

  /// No description provided for @achievementExplorationFirstCityName.
  ///
  /// In en, this message translates to:
  /// **'First city'**
  String get achievementExplorationFirstCityName;

  /// No description provided for @achievementExplorationFirstCityDescription.
  ///
  /// In en, this message translates to:
  /// **'Run in your first city.'**
  String get achievementExplorationFirstCityDescription;

  /// No description provided for @achievementExplorationCities5Name.
  ///
  /// In en, this message translates to:
  /// **'Five cities'**
  String get achievementExplorationCities5Name;

  /// No description provided for @achievementExplorationCities5Description.
  ///
  /// In en, this message translates to:
  /// **'Run in 5 different cities.'**
  String get achievementExplorationCities5Description;

  /// No description provided for @achievementExplorationFirstCountryName.
  ///
  /// In en, this message translates to:
  /// **'Foreign country'**
  String get achievementExplorationFirstCountryName;

  /// No description provided for @achievementExplorationFirstCountryDescription.
  ///
  /// In en, this message translates to:
  /// **'Run in a second country.'**
  String get achievementExplorationFirstCountryDescription;

  /// No description provided for @achievementChallengesFirstName.
  ///
  /// In en, this message translates to:
  /// **'First challenge'**
  String get achievementChallengesFirstName;

  /// No description provided for @achievementChallengesFirstDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your first challenge.'**
  String get achievementChallengesFirstDescription;

  /// No description provided for @achievementChallengesTenName.
  ///
  /// In en, this message translates to:
  /// **'Ten challenges'**
  String get achievementChallengesTenName;

  /// No description provided for @achievementChallengesTenDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete 10 challenges.'**
  String get achievementChallengesTenDescription;

  /// No description provided for @achievementChallengesFiftyName.
  ///
  /// In en, this message translates to:
  /// **'Fifty challenges'**
  String get achievementChallengesFiftyName;

  /// No description provided for @achievementChallengesFiftyDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete 50 challenges.'**
  String get achievementChallengesFiftyDescription;

  /// No description provided for @achievementChallengesFirstLegendaryName.
  ///
  /// In en, this message translates to:
  /// **'Legendary challenge'**
  String get achievementChallengesFirstLegendaryName;

  /// No description provided for @achievementChallengesFirstLegendaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete a legendary challenge.'**
  String get achievementChallengesFirstLegendaryDescription;

  /// No description provided for @achievementChallengesMonthlySweepName.
  ///
  /// In en, this message translates to:
  /// **'Full month'**
  String get achievementChallengesMonthlySweepName;

  /// No description provided for @achievementChallengesMonthlySweepDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete every challenge in a month.'**
  String get achievementChallengesMonthlySweepDescription;

  /// No description provided for @achievementStravaFirstImportName.
  ///
  /// In en, this message translates to:
  /// **'First import'**
  String get achievementStravaFirstImportName;

  /// No description provided for @achievementStravaFirstImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Import your first Strava activity.'**
  String get achievementStravaFirstImportDescription;

  /// No description provided for @achievementStravaImports10Name.
  ///
  /// In en, this message translates to:
  /// **'Ten imports'**
  String get achievementStravaImports10Name;

  /// No description provided for @achievementStravaImports10Description.
  ///
  /// In en, this message translates to:
  /// **'Import 10 Strava activities.'**
  String get achievementStravaImports10Description;

  /// No description provided for @achievementStravaImports100Name.
  ///
  /// In en, this message translates to:
  /// **'One hundred imports'**
  String get achievementStravaImports100Name;

  /// No description provided for @achievementStravaImports100Description.
  ///
  /// In en, this message translates to:
  /// **'Import 100 Strava activities.'**
  String get achievementStravaImports100Description;

  /// No description provided for @achievementStravaYearName.
  ///
  /// In en, this message translates to:
  /// **'A year with Strava'**
  String get achievementStravaYearName;

  /// No description provided for @achievementStravaYearDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay connected to Strava for a year.'**
  String get achievementStravaYearDescription;

  /// No description provided for @achievementShoesFirstName.
  ///
  /// In en, this message translates to:
  /// **'First pair'**
  String get achievementShoesFirstName;

  /// No description provided for @achievementShoesFirstDescription.
  ///
  /// In en, this message translates to:
  /// **'Register your first pair of running shoes.'**
  String get achievementShoesFirstDescription;

  /// No description provided for @achievementShoesKm100Name.
  ///
  /// In en, this message translates to:
  /// **'100 km in one pair'**
  String get achievementShoesKm100Name;

  /// No description provided for @achievementShoesKm100Description.
  ///
  /// In en, this message translates to:
  /// **'Reach 100 km with one pair of running shoes.'**
  String get achievementShoesKm100Description;

  /// No description provided for @achievementShoesKm500Name.
  ///
  /// In en, this message translates to:
  /// **'500 km in one pair'**
  String get achievementShoesKm500Name;

  /// No description provided for @achievementShoesKm500Description.
  ///
  /// In en, this message translates to:
  /// **'Reach 500 km with one pair of running shoes.'**
  String get achievementShoesKm500Description;

  /// No description provided for @achievementShoesFirstRetiredName.
  ///
  /// In en, this message translates to:
  /// **'Well-earned rest'**
  String get achievementShoesFirstRetiredName;

  /// No description provided for @achievementShoesFirstRetiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Retire your first pair of running shoes.'**
  String get achievementShoesFirstRetiredDescription;

  /// No description provided for @achievementShoesRotation3Name.
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get achievementShoesRotation3Name;

  /// No description provided for @achievementShoesRotation3Description.
  ///
  /// In en, this message translates to:
  /// **'Keep 3 pairs in rotation.'**
  String get achievementShoesRotation3Description;

  /// No description provided for @achievementShoesTotal1000Name.
  ///
  /// In en, this message translates to:
  /// **'1,000 km in running shoes'**
  String get achievementShoesTotal1000Name;

  /// No description provided for @achievementShoesTotal1000Description.
  ///
  /// In en, this message translates to:
  /// **'Log 1,000 km across all your running shoes.'**
  String get achievementShoesTotal1000Description;

  /// No description provided for @achievementConquestFirstName.
  ///
  /// In en, this message translates to:
  /// **'First conquest'**
  String get achievementConquestFirstName;

  /// No description provided for @achievementConquestFirstDescription.
  ///
  /// In en, this message translates to:
  /// **'Conquer your first zone.'**
  String get achievementConquestFirstDescription;

  /// No description provided for @achievementConquestTenName.
  ///
  /// In en, this message translates to:
  /// **'Conqueror'**
  String get achievementConquestTenName;

  /// No description provided for @achievementConquestTenDescription.
  ///
  /// In en, this message translates to:
  /// **'Conquer 10 zones.'**
  String get achievementConquestTenDescription;

  /// No description provided for @achievementConquestFirstShareName.
  ///
  /// In en, this message translates to:
  /// **'Leave your mark'**
  String get achievementConquestFirstShareName;

  /// No description provided for @achievementConquestFirstShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Share your first conquest.'**
  String get achievementConquestFirstShareDescription;

  /// No description provided for @achievementConquestCities5Name.
  ///
  /// In en, this message translates to:
  /// **'Urban chronicler'**
  String get achievementConquestCities5Name;

  /// No description provided for @achievementConquestCities5Description.
  ///
  /// In en, this message translates to:
  /// **'Document conquests in 5 cities.'**
  String get achievementConquestCities5Description;

  /// No description provided for @achievementUnknownName.
  ///
  /// In en, this message translates to:
  /// **'Unknown achievement'**
  String get achievementUnknownName;

  /// No description provided for @achievementUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'Details unavailable.'**
  String get achievementUnknownDescription;

  /// No description provided for @runAction.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get runAction;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get navRanking;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get navClub;

  /// No description provided for @runTimeStat.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get runTimeStat;

  /// No description provided for @runDistanceStat.
  ///
  /// In en, this message translates to:
  /// **'KM'**
  String get runDistanceStat;

  /// No description provided for @runPaceStat.
  ///
  /// In en, this message translates to:
  /// **'Pace per km'**
  String get runPaceStat;

  /// No description provided for @finishRun.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishRun;

  /// No description provided for @runForegroundNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'TRAZOS · run in progress'**
  String get runForegroundNotificationTitle;

  /// No description provided for @runForegroundNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Recording your route even when your phone is locked.'**
  String get runForegroundNotificationText;

  /// No description provided for @areaSquareKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km²'**
  String areaSquareKilometers(String value);

  /// No description provided for @areaSquareMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m²'**
  String areaSquareMeters(String value);

  /// No description provided for @territoryConqueredTitle.
  ///
  /// In en, this message translates to:
  /// **'Territory conquered!'**
  String get territoryConqueredTitle;

  /// No description provided for @enclosureClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Loop closed'**
  String get enclosureClosedTitle;

  /// No description provided for @territoryConqueredMessage.
  ///
  /// In en, this message translates to:
  /// **'You conquered {area}. Defend it!'**
  String territoryConqueredMessage(String area);

  /// No description provided for @captureInsufficientDistance.
  ///
  /// In en, this message translates to:
  /// **'You must run at least 500 m.'**
  String get captureInsufficientDistance;

  /// No description provided for @captureInvalidSpeed.
  ///
  /// In en, this message translates to:
  /// **'Invalid speed. The route must be completed running (no bike/car).'**
  String get captureInvalidSpeed;

  /// No description provided for @captureAreaTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The area is too small. Make a larger loop.'**
  String get captureAreaTooSmall;

  /// No description provided for @captureInvalidPolygon.
  ///
  /// In en, this message translates to:
  /// **'Invalid loop. Trace the route again.'**
  String get captureInvalidPolygon;

  /// No description provided for @captureServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Try again.'**
  String get captureServerError;

  /// No description provided for @leaveMyMark.
  ///
  /// In en, this message translates to:
  /// **'Leave my mark'**
  String get leaveMyMark;

  /// No description provided for @backToMap.
  ///
  /// In en, this message translates to:
  /// **'Back to map'**
  String get backToMap;

  /// No description provided for @challengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challengesTitle;

  /// No description provided for @challengeFirst5KmTitle.
  ///
  /// In en, this message translates to:
  /// **'First 5 km'**
  String get challengeFirst5KmTitle;

  /// No description provided for @challengeFirst5KmDescription.
  ///
  /// In en, this message translates to:
  /// **'Run a total of 5 km.'**
  String get challengeFirst5KmDescription;

  /// No description provided for @challengeLongDistanceRunnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Distance runner'**
  String get challengeLongDistanceRunnerTitle;

  /// No description provided for @challengeLongDistanceRunnerDescription.
  ///
  /// In en, this message translates to:
  /// **'Run a total of 20 km.'**
  String get challengeLongDistanceRunnerDescription;

  /// No description provided for @challengeHalfCenturyTitle.
  ///
  /// In en, this message translates to:
  /// **'Half century'**
  String get challengeHalfCenturyTitle;

  /// No description provided for @challengeHalfCenturyDescription.
  ///
  /// In en, this message translates to:
  /// **'Run a total of 50 km.'**
  String get challengeHalfCenturyDescription;

  /// No description provided for @challengeCenturionTitle.
  ///
  /// In en, this message translates to:
  /// **'Centurion'**
  String get challengeCenturionTitle;

  /// No description provided for @challengeCenturionDescription.
  ///
  /// In en, this message translates to:
  /// **'Run a total of 100 km.'**
  String get challengeCenturionDescription;

  /// No description provided for @challengeFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challengeFallbackTitle;

  /// No description provided for @challengeFallbackDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete the target to earn the reward.'**
  String get challengeFallbackDescription;

  /// No description provided for @challengeCompletedStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get challengeCompletedStatus;

  /// No description provided for @challengeInProgressStatus.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get challengeInProgressStatus;

  /// No description provided for @claimChallenge.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claimChallenge;

  /// No description provided for @shoesTitle.
  ///
  /// In en, this message translates to:
  /// **'My shoes'**
  String get shoesTitle;

  /// No description provided for @syncWithStrava.
  ///
  /// In en, this message translates to:
  /// **'Sync with Strava'**
  String get syncWithStrava;

  /// No description provided for @shoesSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing with Strava…'**
  String get shoesSyncing;

  /// No description provided for @shoesConnectStravaToImport.
  ///
  /// In en, this message translates to:
  /// **'Connect Strava and authorize access to import your shoes.'**
  String get shoesConnectStravaToImport;

  /// No description provided for @shoesSynced.
  ///
  /// In en, this message translates to:
  /// **'Shoes synced.'**
  String get shoesSynced;

  /// No description provided for @shoesActivePairs.
  ///
  /// In en, this message translates to:
  /// **'Active pairs'**
  String get shoesActivePairs;

  /// No description provided for @shoesTotalKm.
  ///
  /// In en, this message translates to:
  /// **'Total km'**
  String get shoesTotalKm;

  /// No description provided for @shoesPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get shoesPrimary;

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String distanceKilometers(String value);

  /// No description provided for @shoeWearConfigureLimit.
  ///
  /// In en, this message translates to:
  /// **'Set a limit to estimate wear.'**
  String get shoeWearConfigureLimit;

  /// No description provided for @shoeWearLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Like new.'**
  String get shoeWearLikeNew;

  /// No description provided for @shoeWearGoodCondition.
  ///
  /// In en, this message translates to:
  /// **'In good condition.'**
  String get shoeWearGoodCondition;

  /// No description provided for @shoeWearAdvancedUse.
  ///
  /// In en, this message translates to:
  /// **'Advanced wear.'**
  String get shoeWearAdvancedUse;

  /// No description provided for @shoeWearCheckSole.
  ///
  /// In en, this message translates to:
  /// **'Check the sole and cushioning.'**
  String get shoeWearCheckSole;

  /// No description provided for @shoeWearReplacementRecommended.
  ///
  /// In en, this message translates to:
  /// **'You have exceeded the limit: replacement recommended.'**
  String get shoeWearReplacementRecommended;

  /// No description provided for @shoesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any shoes yet'**
  String get shoesEmptyTitle;

  /// No description provided for @shoesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Import your shoes and mileage from Strava.'**
  String get shoesEmptyDescription;

  /// No description provided for @shoeWearDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate based on mileage and use. Check your shoes physically.'**
  String get shoeWearDisclaimer;

  /// No description provided for @clubNotFound.
  ///
  /// In en, this message translates to:
  /// **'Club not found'**
  String get clubNotFound;

  /// No description provided for @clubCityMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{city} · {count, plural, =1{1 member} other{{count} members}}'**
  String clubCityMemberCount(String city, int count);

  /// No description provided for @clubAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get clubAdminBadge;

  /// No description provided for @clubZonesStat.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get clubZonesStat;

  /// No description provided for @clubTotalKmStat.
  ///
  /// In en, this message translates to:
  /// **'Total km'**
  String get clubTotalKmStat;

  /// No description provided for @clubChatAction.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get clubChatAction;

  /// No description provided for @clubEventsAction.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get clubEventsAction;

  /// No description provided for @leaveClubAction.
  ///
  /// In en, this message translates to:
  /// **'Leave club'**
  String get leaveClubAction;

  /// No description provided for @clubAdminLeaveNotice.
  ///
  /// In en, this message translates to:
  /// **'You are the admin. If you leave, the club will be transferred to the longest-standing member (or deleted if you are the only one).'**
  String get clubAdminLeaveNotice;

  /// No description provided for @clubLogoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Club logo updated.'**
  String get clubLogoUpdated;

  /// No description provided for @clubLogoUploadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the logo: {error}'**
  String clubLogoUploadError(String error);

  /// No description provided for @clubAdminLeaveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'You are the admin of {name}. If you leave, the club will be transferred to the longest-standing member (or deleted if you are the only one). Continue?'**
  String clubAdminLeaveConfirmation(String name);

  /// No description provided for @clubLeaveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave {name}?'**
  String clubLeaveConfirmation(String name);

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmTitle;

  /// No description provided for @clubLeaveIrreversibleConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This action can\'t be undone. Are you sure you want to leave the club?'**
  String get clubLeaveIrreversibleConfirmation;

  /// No description provided for @noAction.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noAction;

  /// No description provided for @yesLeaveClub.
  ///
  /// In en, this message translates to:
  /// **'Yes, leave'**
  String get yesLeaveClub;

  /// No description provided for @clubLeftSuccess.
  ///
  /// In en, this message translates to:
  /// **'You have left the club.'**
  String get clubLeftSuccess;

  /// No description provided for @clubLeaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t leave the club: {error}'**
  String clubLeaveError(String error);

  /// No description provided for @clubInviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get clubInviteCodeLabel;

  /// No description provided for @clubCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get clubCodeCopied;

  /// No description provided for @minCharacters.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String minCharacters(int count);

  /// No description provided for @clubCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Club code not found'**
  String get clubCodeNotFound;

  /// No description provided for @joinOrCreateClubTitle.
  ///
  /// In en, this message translates to:
  /// **'Join or create a club'**
  String get joinOrCreateClubTitle;

  /// No description provided for @clubTeamRankingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Run as a team and dominate the ranking'**
  String get clubTeamRankingSubtitle;

  /// No description provided for @createRunClubTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new RunClub'**
  String get createRunClubTitle;

  /// No description provided for @clubNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Club name'**
  String get clubNameLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @createClubAction.
  ///
  /// In en, this message translates to:
  /// **'Create club'**
  String get createClubAction;

  /// No description provided for @orJoinWithCode.
  ///
  /// In en, this message translates to:
  /// **'or join with a code'**
  String get orJoinWithCode;

  /// No description provided for @clubEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Club events'**
  String get clubEventsTitle;

  /// No description provided for @notInAClub.
  ///
  /// In en, this message translates to:
  /// **'You aren\'t in a club'**
  String get notInAClub;

  /// No description provided for @clubEventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get clubEventsEmptyTitle;

  /// No description provided for @clubEventsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create one with the button below and make plans with your club.'**
  String get clubEventsEmptyDescription;

  /// No description provided for @clubChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Club chat'**
  String get clubChatTitle;

  /// No description provided for @clubChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Be the first to write'**
  String get clubChatEmpty;

  /// No description provided for @clubChatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get clubChatMessageHint;

  /// No description provided for @eventTitleLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least a title and location.'**
  String get eventTitleLocationRequired;

  /// No description provided for @eventCreateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the event: {error}'**
  String eventCreateError(String error);

  /// No description provided for @newEventTitle.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEventTitle;

  /// No description provided for @eventTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get eventTitleLabel;

  /// No description provided for @eventLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventLocationLabel;

  /// No description provided for @eventLocationHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Retiro Park, Puerta de Alcalá'**
  String get eventLocationHint;

  /// No description provided for @changeAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeAction;

  /// No description provided for @eventNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get eventNotesLabel;

  /// No description provided for @eventNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Pace, distance, what to bring…'**
  String get eventNotesHint;

  /// No description provided for @eventPublishGeneralBoard.
  ///
  /// In en, this message translates to:
  /// **'Post to the general board'**
  String get eventPublishGeneralBoard;

  /// No description provided for @eventPublicDescription.
  ///
  /// In en, this message translates to:
  /// **'Anyone can see it and join, whether they have a club or not.'**
  String get eventPublicDescription;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @addOptionalCover.
  ///
  /// In en, this message translates to:
  /// **'Add cover (optional)'**
  String get addOptionalCover;

  /// No description provided for @settingsEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmailTitle;

  /// No description provided for @myConquestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My conquests'**
  String get myConquestsTitle;

  /// No description provided for @myConquestsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your conquests couldn\'t be loaded.'**
  String get myConquestsLoadError;

  /// No description provided for @youFallbackName.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youFallbackName;

  /// No description provided for @onlyMeVisibility.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get onlyMeVisibility;

  /// No description provided for @groupVisibility.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupVisibility;

  /// No description provided for @archivedVisibility.
  ///
  /// In en, this message translates to:
  /// **'{visibility} · Archived'**
  String archivedVisibility(String visibility);

  /// No description provided for @conquestViews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No views} =1{1 view} other{{count} views}}'**
  String conquestViews(int count);

  /// No description provided for @conquestUnderReview.
  ///
  /// In en, this message translates to:
  /// **'This post is under review'**
  String get conquestUnderReview;

  /// No description provided for @conquestHidden.
  ///
  /// In en, this message translates to:
  /// **'This post is hidden'**
  String get conquestHidden;

  /// No description provided for @conquestRemoved.
  ///
  /// In en, this message translates to:
  /// **'This post was removed'**
  String get conquestRemoved;

  /// No description provided for @conquestModerationStatus.
  ///
  /// In en, this message translates to:
  /// **'Moderation status: {status}'**
  String conquestModerationStatus(String status);

  /// No description provided for @myConquestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t shared any conquests yet'**
  String get myConquestsEmptyTitle;

  /// No description provided for @myConquestsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'After conquering a zone, you can save a photo, a story or a memory.'**
  String get myConquestsEmptyDescription;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @reactionUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the reaction.'**
  String get reactionUpdateError;

  /// No description provided for @reportPostAction.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get reportPostAction;

  /// No description provided for @blockRunnerAction.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String blockRunnerAction(String name);

  /// No description provided for @reportSubmittedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We\'ll review this post.'**
  String get reportSubmittedThanks;

  /// No description provided for @reportAlreadySubmitted.
  ///
  /// In en, this message translates to:
  /// **'You already reported this post.'**
  String get reportAlreadySubmitted;

  /// No description provided for @blockRunnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockRunnerTitle(String name);

  /// No description provided for @blockRunnerDescription.
  ///
  /// In en, this message translates to:
  /// **'You will stop seeing their conquests and won\'t be able to interact with each other.'**
  String get blockRunnerDescription;

  /// No description provided for @runnerBlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} has been blocked.'**
  String runnerBlocked(String name);

  /// No description provided for @blockRunnerError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t block the runner.'**
  String get blockRunnerError;

  /// No description provided for @conquestTitle.
  ///
  /// In en, this message translates to:
  /// **'Conquest'**
  String get conquestTitle;

  /// No description provided for @conquestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conquest is no longer available.'**
  String get conquestUnavailable;

  /// No description provided for @feedNextPageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the next page.'**
  String get feedNextPageError;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTitle;

  /// No description provided for @storiesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Stories couldn\'t be loaded.'**
  String get storiesLoadError;

  /// No description provided for @openRunnerStory.
  ///
  /// In en, this message translates to:
  /// **'Open {name}\'s story'**
  String openRunnerStory(String name);

  /// No description provided for @feedUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get feedUpToDate;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get viewMore;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'There are no conquests yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Public posts and posts from your connections will appear here.'**
  String get feedEmptyDescription;

  /// No description provided for @feedLoadError.
  ///
  /// In en, this message translates to:
  /// **'The feed couldn\'t be loaded.'**
  String get feedLoadError;

  /// No description provided for @conquestSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get conquestSaved;

  /// No description provided for @conquestSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the conquest.'**
  String get conquestSaveError;

  /// No description provided for @territoryFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Territory'**
  String get territoryFallbackName;

  /// No description provided for @conqueredZone.
  ///
  /// In en, this message translates to:
  /// **'You conquered {zone}.'**
  String conqueredZone(String zone);

  /// No description provided for @selfieAction.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get selfieAction;

  /// No description provided for @photoAction.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoAction;

  /// No description provided for @optionalCaptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Write something (optional)'**
  String get optionalCaptionLabel;

  /// No description provided for @visibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibilityLabel;

  /// No description provided for @publicOnTrazosVisibility.
  ///
  /// In en, this message translates to:
  /// **'Public on Trazos'**
  String get publicOnTrazosVisibility;

  /// No description provided for @shareAsStory.
  ///
  /// In en, this message translates to:
  /// **'Share as a story'**
  String get shareAsStory;

  /// No description provided for @storyExpiresIn24Hours.
  ///
  /// In en, this message translates to:
  /// **'Automatically disappears after 24 hours'**
  String get storyExpiresIn24Hours;

  /// No description provided for @savePrivately.
  ///
  /// In en, this message translates to:
  /// **'Save privately'**
  String get savePrivately;

  /// No description provided for @publishAction.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishAction;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @conquestImageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Image of {name}\'s conquest'**
  String conquestImageSemantics(String name);

  /// No description provided for @likeAction.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get likeAction;

  /// No description provided for @applauseAction.
  ///
  /// In en, this message translates to:
  /// **'Applause'**
  String get applauseAction;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @likeCountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No likes} =1{1 like} other{{count} likes}}'**
  String likeCountSemantics(int count);

  /// No description provided for @applauseCountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No applause} =1{1 applause} other{{count} applause}}'**
  String applauseCountSemantics(int count);

  /// No description provided for @commentsCountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}'**
  String commentsCountSemantics(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min} other{{count} min}}'**
  String durationMinutes(int count);

  /// No description provided for @avatarSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s avatar'**
  String avatarSemantics(String name);

  /// No description provided for @storyBadge.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get storyBadge;

  /// No description provided for @invalidComment.
  ///
  /// In en, this message translates to:
  /// **'Invalid comment.'**
  String get invalidComment;

  /// No description provided for @commentPublishError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post the comment.'**
  String get commentPublishError;

  /// No description provided for @commentDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the comment.'**
  String get commentDeleteError;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @commentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Comments couldn\'t be loaded.'**
  String get commentsLoadError;

  /// No description provided for @commentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment.'**
  String get commentsEmpty;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get commentHint;

  /// No description provided for @publishComment.
  ///
  /// In en, this message translates to:
  /// **'Post comment'**
  String get publishComment;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @invalidReportDetails.
  ///
  /// In en, this message translates to:
  /// **'The details aren\'t valid.'**
  String get invalidReportDetails;

  /// No description provided for @reportSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t submit the report.'**
  String get reportSubmitError;

  /// No description provided for @reportPrivacyDescription.
  ///
  /// In en, this message translates to:
  /// **'We\'ll review the content without sharing your identity with the author.'**
  String get reportPrivacyDescription;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReasonLabel;

  /// No description provided for @optionalReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get optionalReportDetails;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonHateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reportReasonHateSpeech;

  /// No description provided for @reportReasonViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence'**
  String get reportReasonViolence;

  /// No description provided for @reportReasonSexualContent.
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get reportReasonSexualContent;

  /// No description provided for @reportReasonDangerousActivity.
  ///
  /// In en, this message translates to:
  /// **'Dangerous activity'**
  String get reportReasonDangerousActivity;

  /// No description provided for @reportReasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get reportReasonPrivacy;

  /// No description provided for @reportReasonMisinformation.
  ///
  /// In en, this message translates to:
  /// **'Misinformation'**
  String get reportReasonMisinformation;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get reportReasonOther;

  /// No description provided for @challengeCompletedCelebration.
  ///
  /// In en, this message translates to:
  /// **'Challenge completed!'**
  String get challengeCompletedCelebration;

  /// No description provided for @levelReached.
  ///
  /// In en, this message translates to:
  /// **'Level {level} reached!'**
  String levelReached(int level);

  /// No description provided for @newAchievement.
  ///
  /// In en, this message translates to:
  /// **'New achievement: {name}'**
  String newAchievement(String name);

  /// No description provided for @greatAction.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get greatAction;

  /// No description provided for @mapYourTerritory.
  ///
  /// In en, this message translates to:
  /// **'Your territory'**
  String get mapYourTerritory;

  /// No description provided for @mapNoTerritoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No territory yet'**
  String get mapNoTerritoryTitle;

  /// No description provided for @mapNoTerritoryHint.
  ///
  /// In en, this message translates to:
  /// **'Head out, return to your starting point and the area you circle is yours.'**
  String get mapNoTerritoryHint;

  /// No description provided for @zonesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 zone} other{{count} zones}}'**
  String zonesCount(int count);

  /// No description provided for @runCloseLoop.
  ///
  /// In en, this message translates to:
  /// **'Close the loop'**
  String get runCloseLoop;

  /// No description provided for @runDistanceToStart.
  ///
  /// In en, this message translates to:
  /// **'{distance} m to the start'**
  String runDistanceToStart(String distance);

  /// No description provided for @runMinimumLeft.
  ///
  /// In en, this message translates to:
  /// **'{distance} m to go before you can close it'**
  String runMinimumLeft(String distance);

  /// No description provided for @runPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get runPaused;

  /// No description provided for @runPauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause run'**
  String get runPauseAction;

  /// No description provided for @runResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume run'**
  String get runResumeAction;

  /// No description provided for @runCapturing.
  ///
  /// In en, this message translates to:
  /// **'Claiming your territory…'**
  String get runCapturing;

  /// No description provided for @runWaitingGps.
  ///
  /// In en, this message translates to:
  /// **'Looking for a GPS signal…'**
  String get runWaitingGps;

  /// No description provided for @runFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the run?'**
  String get runFinishTitle;

  /// No description provided for @runFinishBody.
  ///
  /// In en, this message translates to:
  /// **'The loop isn\'t closed. Your run will be saved, but you won\'t conquer the area.'**
  String get runFinishBody;

  /// No description provided for @runKeepRunning.
  ///
  /// In en, this message translates to:
  /// **'Keep running'**
  String get runKeepRunning;

  /// No description provided for @rankingYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get rankingYou;

  /// No description provided for @medalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medals'**
  String get medalsTitle;

  /// No description provided for @medalLocked.
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get medalLocked;

  /// No description provided for @medalUnlockedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String medalUnlockedOn(String date);

  /// No description provided for @rarityCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get rarityCommon;

  /// No description provided for @rarityUncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get rarityUncommon;

  /// No description provided for @rarityRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get rarityRare;

  /// No description provided for @rarityEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get rarityEpic;

  /// No description provided for @rarityLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get rarityLegendary;

  /// No description provided for @starsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{stars} out of 5 stars'**
  String starsSemantics(int stars);

  /// No description provided for @seeAllAction.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
