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
  String get tabHaveAccount => 'I have an account';

  @override
  String get tabNewAccount => 'New account';

  @override
  String get youAreIn => 'You\'re in';

  @override
  String get authWrongCredentials => 'The email or password doesn\'t match.';

  @override
  String get authEmailInUse =>
      'There\'s already an account with that email. Use “I have an account”.';

  @override
  String get authOtherMethod =>
      'That account signs in another way. Try Google, Apple or Strava.';

  @override
  String get authNoConnection =>
      'No connection. Check your internet and try again.';

  @override
  String get authTooManyAttempts => 'Too many attempts. Wait a moment.';

  @override
  String get authFailed => 'Couldn\'t sign you in. Please try again.';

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
  String get stravaBrowserOpenFailure =>
      'Couldn\'t open the browser for Strava.';

  @override
  String get stravaTimeoutFailure =>
      'The request timed out. Check your connection.';

  @override
  String get stravaSessionExpiredFailure =>
      'Your Strava session has expired. Reconnect it from your profile.';

  @override
  String get stravaRateLimitFailure =>
      'Strava\'s request limit has been reached. Try again in a few minutes.';

  @override
  String get stravaAuthenticationRequiredFailure =>
      'You need to sign in first.';

  @override
  String get stravaInvalidRequestFailure =>
      'The Strava request is invalid or incomplete.';

  @override
  String get stravaUnavailableFailure => 'Couldn\'t contact Strava. Try again.';

  @override
  String get stravaAuthorizationRejectedFailure =>
      'Strava rejected or expired the authorization.';

  @override
  String get stravaInvalidResponseFailure =>
      'Strava returned an invalid response.';

  @override
  String googleError(String error) {
    return 'Google error: $error';
  }

  @override
  String appleError(String error) {
    return 'Apple error: $error';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get view => 'View';

  @override
  String get startRunning => 'Start running';

  @override
  String get locationDisclosureTitle => 'Location in the background';

  @override
  String get locationDisclosureBody =>
      'Trazos collects location data to trace your route and capture zones while you run — even when the app is closed or not in use (with the screen locked). Location is only used during an active run and is never shared for advertising.';

  @override
  String get locationDisclosureAllow => 'Allow';

  @override
  String get locationDisclosureDeny => 'Not now';

  @override
  String errorWithDetails(String details) {
    return 'Error: $details';
  }

  @override
  String get runnerFallbackName => 'Runner';

  @override
  String get publicVisibility => 'Public';

  @override
  String get newNotification => 'New notification';

  @override
  String routeNotFound(String route) {
    return 'Route not found: $route';
  }

  @override
  String get onboardingConquerZonesTitle => 'Conquer zones';

  @override
  String get onboardingConquerZonesSubtitle =>
      'Map out routes and capture entire neighborhoods.\nEvery zone you run is yours.';

  @override
  String get onboardingCreateClubTitle => 'Create your RunClub';

  @override
  String get onboardingCreateClubSubtitle =>
      'Team up, add zones, and dominate\nyour city\'s ranking.';

  @override
  String get onboardingDefendTerritoryTitle => 'Defend your territory';

  @override
  String get onboardingDefendTerritorySubtitle =>
      'If you don\'t run for 30 days, anyone\ncan take the zone from you.';

  @override
  String get splashTagline => 'Conquer the city by running';

  @override
  String get connectingWithStrava => 'Connecting with Strava…';

  @override
  String get eventDeleteTitle => 'Delete event';

  @override
  String eventDeleteConfirmation(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get eventFeaturedBadge => 'Featured';

  @override
  String get eventEnded => 'Event ended';

  @override
  String get eventAttendingLeave => 'Attending · Leave';

  @override
  String get eventJoin => 'Join';

  @override
  String eventAttendeeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attendees',
      one: '1 attendee',
      zero: 'No attendees',
    );
    return '$_temp0';
  }

  @override
  String get runnersTitle => 'Runners';

  @override
  String get runnersSearchTitle => 'Find your people';

  @override
  String get runnersSearchSubtitle =>
      'Follow friends and share every conquest.';

  @override
  String get runnersSearchHint => 'Search by name';

  @override
  String get runnersSearchClearTooltip => 'Clear search';

  @override
  String get runnersSearchMinChars => 'Type at least 2 characters to search.';

  @override
  String get runnersSearchLoadError => 'Profiles couldn\'t be loaded.';

  @override
  String get runnersSearchEmpty => 'No runners match that name.';

  @override
  String get runnersSearchPrivacyHint =>
      'Only people who have chosen to appear in search are shown.';

  @override
  String runnersSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profiles',
      one: '1 profile',
    );
    return '$_temp0';
  }

  @override
  String get runnersFollowUpdateError => 'Couldn\'t update the follow.';

  @override
  String get runnersDiscoverableTitle => 'Let others find me';

  @override
  String get runnersDiscoverableSubtitle =>
      'Appear in profile searches and Strava suggestions.';

  @override
  String get runnersRequests => 'Requests';

  @override
  String get runnersAccept => 'Accept';

  @override
  String get runnersIgnore => 'Ignore';

  @override
  String get runnersConnections => 'Connections';

  @override
  String get runnersNoConnections => 'You don\'t have any connections yet.';

  @override
  String get runnersSuggestions => 'Suggestions';

  @override
  String get runnersSuggestionsLoadError => 'Suggestions couldn\'t be loaded.';

  @override
  String get runnersEnableDiscovery =>
      'Turn on discoverability to see suggestions.';

  @override
  String get runnersNoSuggestions => 'No suggestions for now.';

  @override
  String get runnersAdd => 'Add';

  @override
  String get runnersRemoveConnection => 'Remove connection';

  @override
  String get runnersBlock => 'Block';

  @override
  String get rankingRunClubsTab => 'RunClubs';

  @override
  String get rankingSoloTab => 'Solo';

  @override
  String rankingTerritoryArea(String area) {
    return '$area territory';
  }

  @override
  String get rankingKilometersUnit => 'km';

  @override
  String get rankingRestTitle => 'Rest of the ranking';

  @override
  String get rankingBattleTopTen => 'The battle for the top 10 has just begun.';

  @override
  String get rankingEmptyTitle => 'There are no champions yet';

  @override
  String get rankingEmptySubtitle =>
      'Go for a run and conquer your first zone.';

  @override
  String get rankingLoadError => 'The ranking couldn\'t be loaded';

  @override
  String rankingClubMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count runners',
      one: '1 runner',
    );
    return '$_temp0';
  }

  @override
  String rankingClubCityMembers(String city, String members) {
    return '$city · $members';
  }

  @override
  String get rankingDefaultClubName => 'RunClub';

  @override
  String rankingLevel(int level) {
    return 'Level $level';
  }

  @override
  String rankingSquareKilometers(String value) {
    return '$value km²';
  }

  @override
  String rankingSquareMeters(String value) {
    return '$value m²';
  }

  @override
  String get communityTitle => 'Community';

  @override
  String get communityTagline => 'Run, conquer and share.';

  @override
  String get communityConquestsTab => 'Conquests';

  @override
  String get communityBoardTab => 'Board';

  @override
  String get communityFilterAll => 'All';

  @override
  String get communityFilterAttending => 'Going';

  @override
  String get communityFilterMine => 'Mine';

  @override
  String get communityJoinClubToCreateEvents => 'Join a club to create events.';

  @override
  String get communityOpenEvents => 'Open events';

  @override
  String get communityOpenEventsSubtitle =>
      'Join in, whether you have a club or not';

  @override
  String get communityEventsLoadError => 'The events couldn\'t be loaded.';

  @override
  String get communityCreateEvent => 'Create event';

  @override
  String get communityAnnouncements => 'Announcements';

  @override
  String get communityNoOpenEvents => 'No open events';

  @override
  String get communityNoOpenEventsSubtitle =>
      'Create one and be the first to bring people together.';

  @override
  String get loadingPlaceholder => '…';

  @override
  String get countUnavailable => '—';

  @override
  String get followersLabel => 'Followers';

  @override
  String get followingLabel => 'Following';

  @override
  String runnerLevel(int level) {
    return 'Level $level';
  }

  @override
  String get runnerTierBeginner => 'Beginner';

  @override
  String get runnerTierConsistent => 'Consistent';

  @override
  String get runnerTierExperienced => 'Experienced';

  @override
  String get runnerTierAdvanced => 'Advanced';

  @override
  String get runnerTierElite => 'Elite';

  @override
  String get runnerTierUnknown => 'Unranked';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsClearCacheDialogTitle => 'Clear cache?';

  @override
  String get settingsClearCacheDialogBody =>
      'Temporarily saved images (profile photos, logos…) will be deleted. Your account and data will not be affected.';

  @override
  String get settingsClearAction => 'Clear';

  @override
  String get settingsCacheClearedMessage => 'Cache cleared.';

  @override
  String settingsClearCacheError(String error) {
    return 'Couldn\'t clear the cache: $error';
  }

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsApplicationSection => 'App';

  @override
  String get settingsClearCacheTitle => 'Clear cache';

  @override
  String get settingsClearCacheSubtitle =>
      'Free up space by deleting temporary images';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get settingsTermsOfServiceTitle => 'Terms of Service';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsPrivateAccountTitle => 'Private account';

  @override
  String get settingsPrivateAccountSubtitle =>
      'Only followers you approve will see your conquests and stories. Requests remain pending until you accept them.';

  @override
  String get followCommunityTitle => 'Community';

  @override
  String get followNoFollowersYet => 'No followers yet.';

  @override
  String get followNotFollowingAnyoneYet => 'Not following anyone yet.';

  @override
  String get followListLoadError => 'Couldn\'t load the list.';

  @override
  String get followRequestsTitle => 'Follow requests';

  @override
  String get followRequestsLoadError => 'Couldn\'t load follow requests.';

  @override
  String get followRequestsEmpty => 'You have no pending follow requests.';

  @override
  String get followRequestAcceptAction => 'Accept';

  @override
  String get followRequestRejectTooltip => 'Reject';

  @override
  String get blockedRunnersTitle => 'Blocked runners';

  @override
  String blockedRunnersUnblockDialogTitle(String displayName) {
    return 'Unblock $displayName?';
  }

  @override
  String get blockedRunnersUnblockDialogBody =>
      'You\'ll be able to see each other\'s public content and interact again. Your previous connection won\'t be restored automatically.';

  @override
  String get blockedRunnersUnblockAction => 'Unblock';

  @override
  String blockedRunnersUnblockedMessage(String displayName) {
    return '$displayName has been unblocked.';
  }

  @override
  String get blockedRunnersUnblockError => 'Couldn\'t unblock the runner.';

  @override
  String blockedRunnersAvatarSemantics(String displayName) {
    return '$displayName\'s avatar';
  }

  @override
  String get blockedRunnersRelationshipSubtitle =>
      'You can\'t see or interact with each other\'s content';

  @override
  String get blockedRunnersEmptyTitle => 'You haven\'t blocked any runners';

  @override
  String get blockedRunnersEmptyBody =>
      'You can review and remove your blocks here.';

  @override
  String get blockedRunnersLoadError => 'Couldn\'t load blocked runners.';

  @override
  String get blockedRunnersRetryAction => 'Retry';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileRunnersTooltip => 'Runners';

  @override
  String get profileCommunityTitle => 'Your running crew';

  @override
  String get profileCommunitySubtitle =>
      'Find friends and follow their next conquest.';

  @override
  String get profileFindPeopleAction => 'Find people';

  @override
  String get profileProgressTitle => 'Your progress';

  @override
  String get profileStatsTitle => 'This season';

  @override
  String get profileSpaceTitle => 'Your space';

  @override
  String get profileServicesTitle => 'Connected services';

  @override
  String get profileSignOutAction => 'Sign out';

  @override
  String get profileNoUserData => 'No user data';

  @override
  String get profileSignOutDialogTitle => 'Sign out?';

  @override
  String get profileSignOutDialogBody =>
      'You\'ll need to sign in again to continue.';

  @override
  String get profileZonesStatLabel => 'Zones';

  @override
  String get profileTotalKilometersStatLabel => 'Total km';

  @override
  String get profileMyConquestsTitle => 'My conquests';

  @override
  String get profileMyConquestsSubtitle => 'Posts, memories and stories';

  @override
  String get profileBlockedRunnersSubtitle => 'Review and manage your blocks';

  @override
  String profilePendingFollowRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests',
      one: '1 pending request',
      zero: 'No pending requests',
    );
    return '$_temp0';
  }

  @override
  String get profilePhotoUpdatedMessage => 'Profile photo updated.';

  @override
  String get profileChangePhotoAction => 'Change profile photo';

  @override
  String profilePhotoUploadError(String error) {
    return 'Couldn\'t upload the photo: $error';
  }

  @override
  String get profileStravaTitle => 'Strava';

  @override
  String get profileStravaConnectionCancelled => 'Strava connection cancelled.';

  @override
  String profileStravaConnectedAs(String athleteName) {
    return 'Strava connected as $athleteName.';
  }

  @override
  String profileStravaConnectionError(String error) {
    return 'Couldn\'t connect to Strava: $error';
  }

  @override
  String get profileStravaDisconnected => 'Strava disconnected.';

  @override
  String profileStravaDisconnectionError(String error) {
    return 'Couldn\'t disconnect from Strava: $error';
  }

  @override
  String profileStravaConnectedId(String stravaId) {
    return 'Connected · ID $stravaId';
  }

  @override
  String get profileStravaNotConnected => 'Not connected';

  @override
  String get profileStravaDisconnectAction => 'Disconnect';

  @override
  String get profileStravaConnectAction => 'Connect';

  @override
  String profileXpProgress(int currentXp, int requiredXp) {
    final intl.NumberFormat currentXpNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentXpString = currentXpNumberFormat.format(currentXp);
    final intl.NumberFormat requiredXpNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String requiredXpString = requiredXpNumberFormat.format(requiredXp);

    return '$currentXpString / $requiredXpString XP';
  }

  @override
  String profileAchievementsProgress(int unlocked, int total) {
    final intl.NumberFormat unlockedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String unlockedString = unlockedNumberFormat.format(unlocked);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Achievements · $unlockedString/$totalString';
  }

  @override
  String get profileChallengesAction => 'Challenges';

  @override
  String get profileShoesAction => 'Running shoes';

  @override
  String get runnerProfileTitle => 'Runner';

  @override
  String get runnerProfileNotFound => 'Runner not found';

  @override
  String runnerProfilePrivateLevel(int level) {
    return 'Level $level · Private account';
  }

  @override
  String get runnerProfileTerritoryStatLabel => 'Territory';

  @override
  String get runnerProfilePrivateAccountTitle => 'This account is private';

  @override
  String get runnerProfilePrivateAccountBody =>
      'Follow this runner to see their conquests and stories.';

  @override
  String get runnerProfileFollowRequestedAction => 'Requested';

  @override
  String get runnerProfileFollowAction => 'Follow';

  @override
  String get runnerProfileStoriesTitle => 'Stories';

  @override
  String runnerProfileAreaSquareKilometers(String value) {
    return '$value km²';
  }

  @override
  String runnerProfileAreaSquareMeters(String value) {
    return '$value m²';
  }

  @override
  String get achievementDistanceFirstKmName => 'First kilometer';

  @override
  String get achievementDistanceFirstKmDescription =>
      'Run your first kilometer.';

  @override
  String get achievementDistanceFirst5kName => 'First 5K';

  @override
  String get achievementDistanceFirst5kDescription => 'Complete a 5 km run.';

  @override
  String get achievementDistanceFirst10kName => 'First 10K';

  @override
  String get achievementDistanceFirst10kDescription => 'Complete a 10 km run.';

  @override
  String get achievementDistanceHalfMarathonName => 'Half marathon';

  @override
  String get achievementDistanceHalfMarathonDescription =>
      'Complete a 21.1 km run.';

  @override
  String get achievementDistanceMarathonName => 'Marathon';

  @override
  String get achievementDistanceMarathonDescription =>
      'Complete a 42.2 km run.';

  @override
  String get achievementDistanceKm100Name => '100 km';

  @override
  String get achievementDistanceKm100Description => 'Log 100 km in total.';

  @override
  String get achievementDistanceKm500Name => '500 km';

  @override
  String get achievementDistanceKm500Description => 'Log 500 km in total.';

  @override
  String get achievementDistanceKm1000Name => '1,000 km';

  @override
  String get achievementDistanceKm1000Description => 'Log 1,000 km in total.';

  @override
  String get achievementConsistencyFirstWeekName => 'First active week';

  @override
  String get achievementConsistencyFirstWeekDescription =>
      'Record your first active week.';

  @override
  String get achievementConsistencyStreak3Name => '3-day streak';

  @override
  String get achievementConsistencyStreak3Description => 'Run 3 days in a row.';

  @override
  String get achievementConsistencyStreak7Name => '7-day streak';

  @override
  String get achievementConsistencyStreak7Description => 'Run 7 days in a row.';

  @override
  String get achievementConsistencyWeeks4Name => 'Four active weeks';

  @override
  String get achievementConsistencyWeeks4Description => 'Log 4 active weeks.';

  @override
  String get achievementConsistencyYearName => 'A year of running';

  @override
  String get achievementConsistencyYearDescription =>
      'Stay active for 12 consecutive months.';

  @override
  String get achievementExplorationFirstStreetName => 'First street';

  @override
  String get achievementExplorationFirstStreetDescription =>
      'Discover your first street.';

  @override
  String get achievementExplorationStreets100Name => '100 streets';

  @override
  String get achievementExplorationStreets100Description =>
      'Discover 100 different streets.';

  @override
  String get achievementExplorationFirstNeighborhoodName =>
      'First neighborhood';

  @override
  String get achievementExplorationFirstNeighborhoodDescription =>
      'Explore your first neighborhood.';

  @override
  String get achievementExplorationFirstCityName => 'First city';

  @override
  String get achievementExplorationFirstCityDescription =>
      'Run in your first city.';

  @override
  String get achievementExplorationCities5Name => 'Five cities';

  @override
  String get achievementExplorationCities5Description =>
      'Run in 5 different cities.';

  @override
  String get achievementExplorationFirstCountryName => 'Foreign country';

  @override
  String get achievementExplorationFirstCountryDescription =>
      'Run in a second country.';

  @override
  String get achievementChallengesFirstName => 'First challenge';

  @override
  String get achievementChallengesFirstDescription =>
      'Complete your first challenge.';

  @override
  String get achievementChallengesTenName => 'Ten challenges';

  @override
  String get achievementChallengesTenDescription => 'Complete 10 challenges.';

  @override
  String get achievementChallengesFiftyName => 'Fifty challenges';

  @override
  String get achievementChallengesFiftyDescription => 'Complete 50 challenges.';

  @override
  String get achievementChallengesFirstLegendaryName => 'Legendary challenge';

  @override
  String get achievementChallengesFirstLegendaryDescription =>
      'Complete a legendary challenge.';

  @override
  String get achievementChallengesMonthlySweepName => 'Full month';

  @override
  String get achievementChallengesMonthlySweepDescription =>
      'Complete every challenge in a month.';

  @override
  String get achievementStravaFirstImportName => 'First import';

  @override
  String get achievementStravaFirstImportDescription =>
      'Import your first Strava activity.';

  @override
  String get achievementStravaImports10Name => 'Ten imports';

  @override
  String get achievementStravaImports10Description =>
      'Import 10 Strava activities.';

  @override
  String get achievementStravaImports100Name => 'One hundred imports';

  @override
  String get achievementStravaImports100Description =>
      'Import 100 Strava activities.';

  @override
  String get achievementStravaYearName => 'A year with Strava';

  @override
  String get achievementStravaYearDescription =>
      'Stay connected to Strava for a year.';

  @override
  String get achievementShoesFirstName => 'First pair';

  @override
  String get achievementShoesFirstDescription =>
      'Register your first pair of running shoes.';

  @override
  String get achievementShoesKm100Name => '100 km in one pair';

  @override
  String get achievementShoesKm100Description =>
      'Reach 100 km with one pair of running shoes.';

  @override
  String get achievementShoesKm500Name => '500 km in one pair';

  @override
  String get achievementShoesKm500Description =>
      'Reach 500 km with one pair of running shoes.';

  @override
  String get achievementShoesFirstRetiredName => 'Well-earned rest';

  @override
  String get achievementShoesFirstRetiredDescription =>
      'Retire your first pair of running shoes.';

  @override
  String get achievementShoesRotation3Name => 'Rotation';

  @override
  String get achievementShoesRotation3Description =>
      'Keep 3 pairs in rotation.';

  @override
  String get achievementShoesTotal1000Name => '1,000 km in running shoes';

  @override
  String get achievementShoesTotal1000Description =>
      'Log 1,000 km across all your running shoes.';

  @override
  String get achievementConquestFirstName => 'First conquest';

  @override
  String get achievementConquestFirstDescription => 'Conquer your first zone.';

  @override
  String get achievementConquestTenName => 'Conqueror';

  @override
  String get achievementConquestTenDescription => 'Conquer 10 zones.';

  @override
  String get achievementConquestFirstShareName => 'Leave your mark';

  @override
  String get achievementConquestFirstShareDescription =>
      'Share your first conquest.';

  @override
  String get achievementConquestCities5Name => 'Urban chronicler';

  @override
  String get achievementConquestCities5Description =>
      'Document conquests in 5 cities.';

  @override
  String get achievementUnknownName => 'Unknown achievement';

  @override
  String get achievementUnknownDescription => 'Details unavailable.';

  @override
  String get runAction => 'Run';

  @override
  String get navMap => 'Map';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Profile';

  @override
  String get navClub => 'Club';

  @override
  String get runTimeStat => 'Time';

  @override
  String get runDistanceStat => 'KM';

  @override
  String get runPaceStat => 'Pace per km';

  @override
  String get finishRun => 'Finish';

  @override
  String get runForegroundNotificationTitle => 'TRAZOS · run in progress';

  @override
  String get runForegroundNotificationText =>
      'Recording your route even when your phone is locked.';

  @override
  String areaSquareKilometers(String value) {
    return '$value km²';
  }

  @override
  String areaSquareMeters(String value) {
    return '$value m²';
  }

  @override
  String get territoryConqueredTitle => 'Territory conquered!';

  @override
  String get enclosureClosedTitle => 'Loop closed';

  @override
  String territoryConqueredMessage(String area) {
    return 'You conquered $area. Defend it!';
  }

  @override
  String get captureInsufficientDistance => 'You must run at least 500 m.';

  @override
  String get captureInvalidSpeed =>
      'Invalid speed. The route must be completed running (no bike/car).';

  @override
  String get captureAreaTooSmall =>
      'The area is too small. Make a larger loop.';

  @override
  String get captureInvalidPolygon => 'Invalid loop. Trace the route again.';

  @override
  String get captureServerError => 'Server error. Try again.';

  @override
  String get leaveMyMark => 'Leave my mark';

  @override
  String get backToMap => 'Back to map';

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get challengeFirst5KmTitle => 'First 5 km';

  @override
  String get challengeFirst5KmDescription => 'Run a total of 5 km.';

  @override
  String get challengeLongDistanceRunnerTitle => 'Distance runner';

  @override
  String get challengeLongDistanceRunnerDescription => 'Run a total of 20 km.';

  @override
  String get challengeHalfCenturyTitle => 'Half century';

  @override
  String get challengeHalfCenturyDescription => 'Run a total of 50 km.';

  @override
  String get challengeCenturionTitle => 'Centurion';

  @override
  String get challengeCenturionDescription => 'Run a total of 100 km.';

  @override
  String get challengeFallbackTitle => 'Challenge';

  @override
  String get challengeFallbackDescription =>
      'Complete the target to earn the reward.';

  @override
  String get challengeCompletedStatus => 'Completed';

  @override
  String get challengeInProgressStatus => 'In progress';

  @override
  String get claimChallenge => 'Claim';

  @override
  String get shoesTitle => 'My shoes';

  @override
  String get syncWithStrava => 'Sync with Strava';

  @override
  String get shoesSyncing => 'Syncing with Strava…';

  @override
  String get shoesConnectStravaToImport =>
      'Connect Strava and authorize access to import your shoes.';

  @override
  String get shoesSynced => 'Shoes synced.';

  @override
  String get shoesActivePairs => 'Active pairs';

  @override
  String get shoesTotalKm => 'Total km';

  @override
  String get shoesPrimary => 'Primary';

  @override
  String distanceKilometers(String value) {
    return '$value km';
  }

  @override
  String get shoeWearConfigureLimit => 'Set a limit to estimate wear.';

  @override
  String get shoeWearLikeNew => 'Like new.';

  @override
  String get shoeWearGoodCondition => 'In good condition.';

  @override
  String get shoeWearAdvancedUse => 'Advanced wear.';

  @override
  String get shoeWearCheckSole => 'Check the sole and cushioning.';

  @override
  String get shoeWearReplacementRecommended =>
      'You have exceeded the limit: replacement recommended.';

  @override
  String get shoesEmptyTitle => 'You don\'t have any shoes yet';

  @override
  String get shoesEmptyDescription =>
      'Import your shoes and mileage from Strava.';

  @override
  String get shoeWearDisclaimer =>
      'This is an estimate based on mileage and use. Check your shoes physically.';

  @override
  String get clubNotFound => 'Club not found';

  @override
  String clubCityMemberCount(String city, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$city · $_temp0';
  }

  @override
  String get clubAdminBadge => 'Admin';

  @override
  String get clubZonesStat => 'Zones';

  @override
  String get clubTotalKmStat => 'Total km';

  @override
  String get clubChatAction => 'Chat';

  @override
  String get clubEventsAction => 'Events';

  @override
  String get leaveClubAction => 'Leave club';

  @override
  String get clubAdminLeaveNotice =>
      'You are the admin. If you leave, the club will be transferred to the longest-standing member (or deleted if you are the only one).';

  @override
  String get clubLogoUpdated => 'Club logo updated.';

  @override
  String clubLogoUploadError(String error) {
    return 'Couldn\'t upload the logo: $error';
  }

  @override
  String clubAdminLeaveConfirmation(String name) {
    return 'You are the admin of $name. If you leave, the club will be transferred to the longest-standing member (or deleted if you are the only one). Continue?';
  }

  @override
  String clubLeaveConfirmation(String name) {
    return 'Are you sure you want to leave $name?';
  }

  @override
  String get continueAction => 'Continue';

  @override
  String get confirmTitle => 'Confirm';

  @override
  String get clubLeaveIrreversibleConfirmation =>
      'This action can\'t be undone. Are you sure you want to leave the club?';

  @override
  String get noAction => 'No';

  @override
  String get yesLeaveClub => 'Yes, leave';

  @override
  String get clubLeftSuccess => 'You have left the club.';

  @override
  String clubLeaveError(String error) {
    return 'Couldn\'t leave the club: $error';
  }

  @override
  String get clubInviteCodeLabel => 'Invite code';

  @override
  String get clubCodeCopied => 'Code copied';

  @override
  String minCharacters(int count) {
    return 'At least $count characters';
  }

  @override
  String get clubCodeNotFound => 'Club code not found';

  @override
  String get joinOrCreateClubTitle => 'Join or create a club';

  @override
  String get clubTeamRankingSubtitle =>
      'Run as a team and dominate the ranking';

  @override
  String get createRunClubTitle => 'Create a new RunClub';

  @override
  String get clubNameLabel => 'Club name';

  @override
  String get cityLabel => 'City';

  @override
  String get createClubAction => 'Create club';

  @override
  String get orJoinWithCode => 'or join with a code';

  @override
  String get clubEventsTitle => 'Club events';

  @override
  String get notInAClub => 'You aren\'t in a club';

  @override
  String get clubEventsEmptyTitle => 'No events yet';

  @override
  String get clubEventsEmptyDescription =>
      'Create one with the button below and make plans with your club.';

  @override
  String get clubChatTitle => 'Club chat';

  @override
  String get clubChatEmpty => 'Be the first to write';

  @override
  String get clubChatMessageHint => 'Write a message…';

  @override
  String get eventTitleLocationRequired => 'Add at least a title and location.';

  @override
  String eventCreateError(String error) {
    return 'Couldn\'t create the event: $error';
  }

  @override
  String get newEventTitle => 'New event';

  @override
  String get eventTitleLabel => 'Event title';

  @override
  String get eventLocationLabel => 'Location';

  @override
  String get eventLocationHint => 'E.g. Retiro Park, Puerta de Alcalá';

  @override
  String get changeAction => 'Change';

  @override
  String get eventNotesLabel => 'Notes';

  @override
  String get eventNotesHint => 'Pace, distance, what to bring…';

  @override
  String get eventPublishGeneralBoard => 'Post to the general board';

  @override
  String get eventPublicDescription =>
      'Anyone can see it and join, whether they have a club or not.';

  @override
  String get removeImage => 'Remove image';

  @override
  String get addOptionalCover => 'Add cover (optional)';

  @override
  String get settingsEmailTitle => 'Email';

  @override
  String get myConquestsTitle => 'My conquests';

  @override
  String get myConquestsLoadError => 'Your conquests couldn\'t be loaded.';

  @override
  String get youFallbackName => 'You';

  @override
  String get onlyMeVisibility => 'Only me';

  @override
  String get groupVisibility => 'Group';

  @override
  String archivedVisibility(String visibility) {
    return '$visibility · Archived';
  }

  @override
  String conquestViews(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString views',
      one: '1 view',
      zero: 'No views',
    );
    return '$_temp0';
  }

  @override
  String get conquestUnderReview => 'This post is under review';

  @override
  String get conquestHidden => 'This post is hidden';

  @override
  String get conquestRemoved => 'This post was removed';

  @override
  String conquestModerationStatus(String status) {
    return 'Moderation status: $status';
  }

  @override
  String get myConquestsEmptyTitle => 'You haven\'t shared any conquests yet';

  @override
  String get myConquestsEmptyDescription =>
      'After conquering a zone, you can save a photo, a story or a memory.';

  @override
  String get retryAction => 'Retry';

  @override
  String get reactionUpdateError => 'Couldn\'t update the reaction.';

  @override
  String get reportPostAction => 'Report post';

  @override
  String blockRunnerAction(String name) {
    return 'Block $name';
  }

  @override
  String get reportSubmittedThanks => 'Thank you. We\'ll review this post.';

  @override
  String get reportAlreadySubmitted => 'You already reported this post.';

  @override
  String blockRunnerTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockRunnerDescription =>
      'You will stop seeing their conquests and won\'t be able to interact with each other.';

  @override
  String runnerBlocked(String name) {
    return '$name has been blocked.';
  }

  @override
  String get blockRunnerError => 'Couldn\'t block the runner.';

  @override
  String get conquestTitle => 'Conquest';

  @override
  String get conquestUnavailable => 'This conquest is no longer available.';

  @override
  String get feedNextPageError => 'Couldn\'t load the next page.';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get storiesLoadError => 'Stories couldn\'t be loaded.';

  @override
  String openRunnerStory(String name) {
    return 'Open $name\'s story';
  }

  @override
  String get feedUpToDate => 'You\'re all caught up.';

  @override
  String get viewMore => 'View more';

  @override
  String get feedEmptyTitle => 'There are no conquests yet';

  @override
  String get feedEmptyDescription =>
      'Public posts and posts from your connections will appear here.';

  @override
  String get feedLoadError => 'The feed couldn\'t be loaded.';

  @override
  String get conquestSaved => 'Saved.';

  @override
  String get conquestSaveError => 'Couldn\'t save the conquest.';

  @override
  String get territoryFallbackName => 'Territory';

  @override
  String conqueredZone(String zone) {
    return 'You conquered $zone.';
  }

  @override
  String get selfieAction => 'Selfie';

  @override
  String get photoAction => 'Photo';

  @override
  String get optionalCaptionLabel => 'Write something (optional)';

  @override
  String get visibilityLabel => 'Visibility';

  @override
  String get publicOnTrazosVisibility => 'Public on Trazos';

  @override
  String get shareAsStory => 'Share as a story';

  @override
  String get storyExpiresIn24Hours => 'Automatically disappears after 24 hours';

  @override
  String get savePrivately => 'Save privately';

  @override
  String get publishAction => 'Publish';

  @override
  String get moreOptions => 'More options';

  @override
  String conquestImageSemantics(String name) {
    return 'Image of $name\'s conquest';
  }

  @override
  String get likeAction => 'Like';

  @override
  String get applauseAction => 'Applause';

  @override
  String get commentsTitle => 'Comments';

  @override
  String likeCountSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString likes',
      one: '1 like',
      zero: 'No likes',
    );
    return '$_temp0';
  }

  @override
  String applauseCountSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString applause',
      one: '1 applause',
      zero: 'No applause',
    );
    return '$_temp0';
  }

  @override
  String commentsCountSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String avatarSemantics(String name) {
    return '$name\'s avatar';
  }

  @override
  String get storyBadge => 'Story';

  @override
  String get invalidComment => 'Invalid comment.';

  @override
  String get commentPublishError => 'Couldn\'t post the comment.';

  @override
  String get commentDeleteError => 'Couldn\'t delete the comment.';

  @override
  String get closeAction => 'Close';

  @override
  String get commentsLoadError => 'Comments couldn\'t be loaded.';

  @override
  String get commentsEmpty => 'Be the first to comment.';

  @override
  String get commentHint => 'Write a comment';

  @override
  String get publishComment => 'Post comment';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get invalidReportDetails => 'The details aren\'t valid.';

  @override
  String get reportSubmitError => 'Couldn\'t submit the report.';

  @override
  String get reportPrivacyDescription =>
      'We\'ll review the content without sharing your identity with the author.';

  @override
  String get reportReasonLabel => 'Reason';

  @override
  String get optionalReportDetails => 'Details (optional)';

  @override
  String get submitReport => 'Submit report';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonHateSpeech => 'Hate speech';

  @override
  String get reportReasonViolence => 'Violence';

  @override
  String get reportReasonSexualContent => 'Sexual content';

  @override
  String get reportReasonDangerousActivity => 'Dangerous activity';

  @override
  String get reportReasonPrivacy => 'Privacy';

  @override
  String get reportReasonMisinformation => 'Misinformation';

  @override
  String get reportReasonOther => 'Other reason';

  @override
  String get challengeCompletedCelebration => 'Challenge completed!';

  @override
  String levelReached(int level) {
    return 'Level $level reached!';
  }

  @override
  String newAchievement(String name) {
    return 'New achievement: $name';
  }

  @override
  String get greatAction => 'Great';

  @override
  String get mapYourTerritory => 'Your territory';

  @override
  String get mapNoTerritoryTitle => 'No territory yet';

  @override
  String get mapNoTerritoryHint =>
      'Head out, return to your starting point and the area you circle is yours.';

  @override
  String zonesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones',
      one: '1 zone',
    );
    return '$_temp0';
  }

  @override
  String get runCloseLoop => 'Close the loop';

  @override
  String runDistanceToStart(String distance) {
    return '$distance m to the start';
  }

  @override
  String runMinimumLeft(String distance) {
    return '$distance m to go before you can close it';
  }

  @override
  String get runPaused => 'Paused';

  @override
  String get runPauseAction => 'Pause run';

  @override
  String get runResumeAction => 'Resume run';

  @override
  String get runCapturing => 'Claiming your territory…';

  @override
  String get runWaitingGps => 'Looking for a GPS signal…';

  @override
  String get runFinishTitle => 'Finish the run?';

  @override
  String get runFinishBody =>
      'The loop isn\'t closed. Your run will be saved, but you won\'t conquer the area.';

  @override
  String get runKeepRunning => 'Keep running';

  @override
  String get rankingYou => 'You';

  @override
  String get medalsTitle => 'Medals';

  @override
  String get medalLocked => 'Not earned yet';

  @override
  String medalUnlockedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String get rarityCommon => 'Common';

  @override
  String get rarityUncommon => 'Uncommon';

  @override
  String get rarityRare => 'Rare';

  @override
  String get rarityEpic => 'Epic';

  @override
  String get rarityLegendary => 'Legendary';

  @override
  String starsSemantics(int stars) {
    return '$stars out of 5 stars';
  }

  @override
  String get seeAllAction => 'See all';
}
