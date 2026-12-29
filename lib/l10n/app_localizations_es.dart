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
  String get tabHaveAccount => 'Tengo cuenta';

  @override
  String get tabNewAccount => 'Cuenta nueva';

  @override
  String get youAreIn => 'Estás dentro';

  @override
  String get authWrongCredentials => 'El email o la contraseña no coinciden.';

  @override
  String get authEmailInUse =>
      'Ya hay una cuenta con ese email. Entra en «Tengo cuenta».';

  @override
  String get authOtherMethod =>
      'Esa cuenta entra con otro método. Prueba con Google, Apple o Strava.';

  @override
  String get authNoConnection =>
      'No hay conexión. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get authTooManyAttempts => 'Demasiados intentos. Espera un momento.';

  @override
  String get authFailed => 'No se ha podido entrar. Vuelve a intentarlo.';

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
  String get stravaBrowserOpenFailure =>
      'No se pudo abrir el navegador para Strava.';

  @override
  String get stravaTimeoutFailure =>
      'Tiempo de espera agotado. Comprueba tu conexión.';

  @override
  String get stravaSessionExpiredFailure =>
      'La sesión de Strava ha caducado. Vuelve a conectarla desde tu perfil.';

  @override
  String get stravaRateLimitFailure =>
      'Se ha alcanzado el límite de peticiones de Strava. Inténtalo en unos minutos.';

  @override
  String get stravaAuthenticationRequiredFailure =>
      'Primero debes iniciar sesión.';

  @override
  String get stravaInvalidRequestFailure =>
      'La solicitud a Strava no es válida o está incompleta.';

  @override
  String get stravaUnavailableFailure =>
      'No se pudo contactar con Strava. Inténtalo de nuevo.';

  @override
  String get stravaAuthorizationRejectedFailure =>
      'Strava ha rechazado la autorización o esta ha caducado.';

  @override
  String get stravaInvalidResponseFailure =>
      'Strava devolvió una respuesta no válida.';

  @override
  String googleError(String error) {
    return 'Error con Google: $error';
  }

  @override
  String appleError(String error) {
    return 'Error con Apple: $error';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Saltar';

  @override
  String get view => 'Ver';

  @override
  String get startRunning => 'Empezar a correr';

  @override
  String get locationDisclosureTitle => 'Ubicación en segundo plano';

  @override
  String get locationDisclosureBody =>
      'Trazos recopila datos de ubicación para trazar tu ruta y capturar zonas mientras corres, incluso con la app cerrada o sin usarla (con la pantalla bloqueada). La ubicación solo se usa durante una carrera activa y nunca se comparte con fines publicitarios.';

  @override
  String get locationDisclosureAllow => 'Permitir';

  @override
  String get locationDisclosureDeny => 'Ahora no';

  @override
  String errorWithDetails(String details) {
    return 'Error: $details';
  }

  @override
  String get runnerFallbackName => 'Corredor';

  @override
  String get publicVisibility => 'Público';

  @override
  String get newNotification => 'Nueva notificación';

  @override
  String routeNotFound(String route) {
    return 'Ruta no encontrada: $route';
  }

  @override
  String get onboardingConquerZonesTitle => 'Conquista zonas';

  @override
  String get onboardingConquerZonesSubtitle =>
      'Traza rutas y captura barrios enteros.\nCada zona que corres es tuya.';

  @override
  String get onboardingCreateClubTitle => 'Crea tu RunClub';

  @override
  String get onboardingCreateClubSubtitle =>
      'Forma equipo, suma zonas y domina\nel ranking de tu ciudad.';

  @override
  String get onboardingDefendTerritoryTitle => 'Defiende tu territorio';

  @override
  String get onboardingDefendTerritorySubtitle =>
      'Si no corres en 30 días, cualquiera\npuede robarte la zona.';

  @override
  String get splashTagline => 'Conquista la ciudad corriendo';

  @override
  String get connectingWithStrava => 'Conectando con Strava…';

  @override
  String get eventDeleteTitle => 'Eliminar evento';

  @override
  String eventDeleteConfirmation(String title) {
    return '¿Eliminar \"$title\"?';
  }

  @override
  String get eventFeaturedBadge => 'Destacado';

  @override
  String get eventEnded => 'Evento finalizado';

  @override
  String get eventAttendingLeave => 'Apuntado · Salir';

  @override
  String get eventJoin => 'Apuntarme';

  @override
  String eventAttendeeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apuntados',
      one: '1 apuntado',
      zero: 'Ningún apuntado',
    );
    return '$_temp0';
  }

  @override
  String get runnersTitle => 'Corredores';

  @override
  String get runnersSearchTitle => 'Encuentra a tu gente';

  @override
  String get runnersSearchSubtitle =>
      'Sigue a tus amigos y comparte cada conquista.';

  @override
  String get runnersSearchHint => 'Buscar por nombre';

  @override
  String get runnersSearchClearTooltip => 'Borrar búsqueda';

  @override
  String get runnersSearchMinChars =>
      'Escribe al menos 2 caracteres para buscar.';

  @override
  String get runnersSearchLoadError => 'No se pudieron cargar los perfiles.';

  @override
  String get runnersSearchEmpty => 'No hay corredores con ese nombre.';

  @override
  String get runnersSearchPrivacyHint =>
      'Solo aparecen quienes han elegido mostrarse en las búsquedas.';

  @override
  String runnersSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfiles',
      one: '1 perfil',
    );
    return '$_temp0';
  }

  @override
  String get runnersFollowUpdateError =>
      'No se pudo actualizar el seguimiento.';

  @override
  String get runnersDiscoverableTitle => 'Que otros me encuentren';

  @override
  String get runnersDiscoverableSubtitle =>
      'Aparece en búsquedas de perfiles y sugerencias de Strava.';

  @override
  String get runnersRequests => 'Solicitudes';

  @override
  String get runnersAccept => 'Aceptar';

  @override
  String get runnersIgnore => 'Ignorar';

  @override
  String get runnersConnections => 'Conexiones';

  @override
  String get runnersNoConnections => 'Aún no tienes conexiones.';

  @override
  String get runnersSuggestions => 'Sugerencias';

  @override
  String get runnersSuggestionsLoadError =>
      'No se pudieron cargar las sugerencias.';

  @override
  String get runnersEnableDiscovery =>
      'Activa el descubrimiento para ver sugerencias.';

  @override
  String get runnersNoSuggestions => 'Sin sugerencias por ahora.';

  @override
  String get runnersAdd => 'Añadir';

  @override
  String get runnersRemoveConnection => 'Eliminar conexión';

  @override
  String get runnersBlock => 'Bloquear';

  @override
  String get rankingRunClubsTab => 'RunClubs';

  @override
  String get rankingSoloTab => 'Solos';

  @override
  String rankingTerritoryArea(String area) {
    return '$area de territorio';
  }

  @override
  String get rankingKilometersUnit => 'km';

  @override
  String get rankingRestTitle => 'Resto del ranking';

  @override
  String get rankingBattleTopTen =>
      'La batalla por el top 10 acaba de empezar.';

  @override
  String get rankingEmptyTitle => 'Todavía no hay campeones';

  @override
  String get rankingEmptySubtitle =>
      'Sal a correr y conquista tu primera zona.';

  @override
  String get rankingLoadError => 'No se pudo cargar el ranking';

  @override
  String rankingClubMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corredores',
      one: '1 corredor',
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
    return 'Nivel $level';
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
  String get communityTitle => 'Comunidad';

  @override
  String get communityTagline => 'Corre, conquista y comparte.';

  @override
  String get communityConquestsTab => 'Conquistas';

  @override
  String get communityBoardTab => 'Tablón';

  @override
  String get communityFilterAll => 'Todos';

  @override
  String get communityFilterAttending => 'Apuntado';

  @override
  String get communityFilterMine => 'Míos';

  @override
  String get communityJoinClubToCreateEvents =>
      'Únete a un club para poder crear eventos.';

  @override
  String get communityOpenEvents => 'Eventos abiertos';

  @override
  String get communityOpenEventsSubtitle => 'Apúntate, tengas club o no';

  @override
  String get communityEventsLoadError => 'No se pudieron cargar los eventos.';

  @override
  String get communityCreateEvent => 'Crear evento';

  @override
  String get communityAnnouncements => 'Anuncios';

  @override
  String get communityNoOpenEvents => 'No hay eventos abiertos';

  @override
  String get communityNoOpenEventsSubtitle =>
      'Crea uno y sé el primero en convocar.';

  @override
  String get loadingPlaceholder => '…';

  @override
  String get countUnavailable => '—';

  @override
  String get followersLabel => 'Seguidores';

  @override
  String get followingLabel => 'Siguiendo';

  @override
  String runnerLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get runnerTierBeginner => 'Principiante';

  @override
  String get runnerTierConsistent => 'Constante';

  @override
  String get runnerTierExperienced => 'Experimentado';

  @override
  String get runnerTierAdvanced => 'Avanzado';

  @override
  String get runnerTierElite => 'Élite';

  @override
  String get runnerTierUnknown => 'Sin categoría';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsClearCacheDialogTitle => '¿Limpiar caché?';

  @override
  String get settingsClearCacheDialogBody =>
      'Se borran las imágenes guardadas temporalmente (fotos de perfil, logos…). Tu cuenta y tus datos no se tocan.';

  @override
  String get settingsClearAction => 'Limpiar';

  @override
  String get settingsCacheClearedMessage => 'Caché limpiada.';

  @override
  String settingsClearCacheError(String error) {
    return 'No se pudo limpiar la caché: $error';
  }

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String get settingsPrivacySection => 'Privacidad';

  @override
  String get settingsApplicationSection => 'Aplicación';

  @override
  String get settingsClearCacheTitle => 'Limpiar caché';

  @override
  String get settingsClearCacheSubtitle =>
      'Libera espacio borrando imágenes temporales';

  @override
  String get settingsVersionTitle => 'Versión';

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get settingsTermsOfServiceTitle => 'Términos de servicio';

  @override
  String get settingsPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get settingsPrivateAccountTitle => 'Cuenta privada';

  @override
  String get settingsPrivateAccountSubtitle =>
      'Solo los seguidores que apruebes verán tus conquistas e historias. Las solicitudes quedan pendientes hasta que las aceptes.';

  @override
  String get followCommunityTitle => 'Comunidad';

  @override
  String get followNoFollowersYet => 'Todavía no tiene seguidores.';

  @override
  String get followNotFollowingAnyoneYet => 'Todavía no sigue a nadie.';

  @override
  String get followListLoadError => 'No se pudo cargar la lista.';

  @override
  String get followRequestsTitle => 'Solicitudes de seguimiento';

  @override
  String get followRequestsLoadError =>
      'No se pudieron cargar las solicitudes.';

  @override
  String get followRequestsEmpty => 'No tienes solicitudes pendientes.';

  @override
  String get followRequestAcceptAction => 'Aceptar';

  @override
  String get followRequestRejectTooltip => 'Rechazar';

  @override
  String get blockedRunnersTitle => 'Corredores bloqueados';

  @override
  String blockedRunnersUnblockDialogTitle(String displayName) {
    return '¿Desbloquear a $displayName?';
  }

  @override
  String get blockedRunnersUnblockDialogBody =>
      'Podréis volver a ver contenido público e interactuar. La conexión anterior no se restaurará automáticamente.';

  @override
  String get blockedRunnersUnblockAction => 'Desbloquear';

  @override
  String blockedRunnersUnblockedMessage(String displayName) {
    return '$displayName ha sido desbloqueado.';
  }

  @override
  String get blockedRunnersUnblockError =>
      'No se pudo desbloquear al corredor.';

  @override
  String blockedRunnersAvatarSemantics(String displayName) {
    return 'Avatar de $displayName';
  }

  @override
  String get blockedRunnersRelationshipSubtitle =>
      'No podéis ver ni interactuar con el contenido';

  @override
  String get blockedRunnersEmptyTitle => 'No has bloqueado a ningún corredor';

  @override
  String get blockedRunnersEmptyBody =>
      'Aquí podrás revisar y retirar tus bloqueos.';

  @override
  String get blockedRunnersLoadError =>
      'No se pudieron cargar los corredores bloqueados.';

  @override
  String get blockedRunnersRetryAction => 'Reintentar';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileRunnersTooltip => 'Corredores';

  @override
  String get profileCommunityTitle => 'Tu gente runner';

  @override
  String get profileCommunitySubtitle =>
      'Encuentra amigos y sigue su próxima conquista.';

  @override
  String get profileFindPeopleAction => 'Buscar personas';

  @override
  String get profileProgressTitle => 'Tu progreso';

  @override
  String get profileStatsTitle => 'Esta temporada';

  @override
  String get profileSpaceTitle => 'Tu espacio';

  @override
  String get profileServicesTitle => 'Servicios conectados';

  @override
  String get profileSignOutAction => 'Cerrar sesión';

  @override
  String get profileNoUserData => 'Sin datos de usuario';

  @override
  String get profileSignOutDialogTitle => '¿Cerrar sesión?';

  @override
  String get profileSignOutDialogBody =>
      'Tendrás que volver a iniciar sesión para entrar.';

  @override
  String get profileZonesStatLabel => 'Zonas';

  @override
  String get profileTotalKilometersStatLabel => 'Km totales';

  @override
  String get profileMyConquestsTitle => 'Mis conquistas';

  @override
  String get profileMyConquestsSubtitle =>
      'Publicaciones, recuerdos e historias';

  @override
  String get profileBlockedRunnersSubtitle => 'Revisa y gestiona tus bloqueos';

  @override
  String profilePendingFollowRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes pendientes',
      one: '1 solicitud pendiente',
      zero: 'Ninguna solicitud pendiente',
    );
    return '$_temp0';
  }

  @override
  String get profilePhotoUpdatedMessage => 'Foto de perfil actualizada.';

  @override
  String get profileChangePhotoAction => 'Cambiar foto de perfil';

  @override
  String profilePhotoUploadError(String error) {
    return 'No se pudo subir la foto: $error';
  }

  @override
  String get profileStravaTitle => 'Strava';

  @override
  String get profileStravaConnectionCancelled =>
      'Conexión con Strava cancelada.';

  @override
  String profileStravaConnectedAs(String athleteName) {
    return 'Strava conectado como $athleteName.';
  }

  @override
  String profileStravaConnectionError(String error) {
    return 'No se pudo conectar con Strava: $error';
  }

  @override
  String get profileStravaDisconnected => 'Strava desconectado.';

  @override
  String profileStravaDisconnectionError(String error) {
    return 'No se pudo desconectar de Strava: $error';
  }

  @override
  String profileStravaConnectedId(String stravaId) {
    return 'Conectado · ID $stravaId';
  }

  @override
  String get profileStravaNotConnected => 'Sin conectar';

  @override
  String get profileStravaDisconnectAction => 'Desconectar';

  @override
  String get profileStravaConnectAction => 'Conectar';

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

    return 'Logros · $unlockedString/$totalString';
  }

  @override
  String get profileChallengesAction => 'Retos';

  @override
  String get profileShoesAction => 'Zapatillas';

  @override
  String get runnerProfileTitle => 'Corredor';

  @override
  String get runnerProfileNotFound => 'Corredor no encontrado';

  @override
  String runnerProfilePrivateLevel(int level) {
    return 'Nivel $level · Cuenta privada';
  }

  @override
  String get runnerProfileTerritoryStatLabel => 'Territorio';

  @override
  String get runnerProfilePrivateAccountTitle => 'Esta cuenta es privada';

  @override
  String get runnerProfilePrivateAccountBody =>
      'Sigue a este corredor para ver sus conquistas e historias.';

  @override
  String get runnerProfileFollowRequestedAction => 'Solicitado';

  @override
  String get runnerProfileFollowAction => 'Seguir';

  @override
  String get runnerProfileStoriesTitle => 'Historias';

  @override
  String runnerProfileAreaSquareKilometers(String value) {
    return '$value km²';
  }

  @override
  String runnerProfileAreaSquareMeters(String value) {
    return '$value m²';
  }

  @override
  String get achievementDistanceFirstKmName => 'Primer kilómetro';

  @override
  String get achievementDistanceFirstKmDescription =>
      'Corre tu primer kilómetro.';

  @override
  String get achievementDistanceFirst5kName => 'Primeros 5K';

  @override
  String get achievementDistanceFirst5kDescription =>
      'Completa una carrera de 5 km.';

  @override
  String get achievementDistanceFirst10kName => 'Primeros 10K';

  @override
  String get achievementDistanceFirst10kDescription =>
      'Completa una carrera de 10 km.';

  @override
  String get achievementDistanceHalfMarathonName => 'Media maratón';

  @override
  String get achievementDistanceHalfMarathonDescription =>
      'Completa una carrera de 21,1 km.';

  @override
  String get achievementDistanceMarathonName => 'Maratón';

  @override
  String get achievementDistanceMarathonDescription =>
      'Completa una carrera de 42,2 km.';

  @override
  String get achievementDistanceKm100Name => '100 km';

  @override
  String get achievementDistanceKm100Description => 'Acumula 100 km en total.';

  @override
  String get achievementDistanceKm500Name => '500 km';

  @override
  String get achievementDistanceKm500Description => 'Acumula 500 km en total.';

  @override
  String get achievementDistanceKm1000Name => '1.000 km';

  @override
  String get achievementDistanceKm1000Description =>
      'Acumula 1.000 km en total.';

  @override
  String get achievementConsistencyFirstWeekName => 'Primera semana activa';

  @override
  String get achievementConsistencyFirstWeekDescription =>
      'Ten tu primera semana con actividad.';

  @override
  String get achievementConsistencyStreak3Name => 'Racha de 3 días';

  @override
  String get achievementConsistencyStreak3Description =>
      'Corre 3 días seguidos.';

  @override
  String get achievementConsistencyStreak7Name => 'Racha de 7 días';

  @override
  String get achievementConsistencyStreak7Description =>
      'Corre 7 días seguidos.';

  @override
  String get achievementConsistencyWeeks4Name => 'Cuatro semanas activas';

  @override
  String get achievementConsistencyWeeks4Description =>
      'Acumula 4 semanas con actividad.';

  @override
  String get achievementConsistencyYearName => 'Un año corriendo';

  @override
  String get achievementConsistencyYearDescription =>
      'Mantente activo 12 meses seguidos.';

  @override
  String get achievementExplorationFirstStreetName => 'Primera calle';

  @override
  String get achievementExplorationFirstStreetDescription =>
      'Descubre tu primera calle.';

  @override
  String get achievementExplorationStreets100Name => '100 calles';

  @override
  String get achievementExplorationStreets100Description =>
      'Descubre 100 calles distintas.';

  @override
  String get achievementExplorationFirstNeighborhoodName => 'Primer barrio';

  @override
  String get achievementExplorationFirstNeighborhoodDescription =>
      'Explora tu primer barrio.';

  @override
  String get achievementExplorationFirstCityName => 'Primera ciudad';

  @override
  String get achievementExplorationFirstCityDescription =>
      'Corre por tu primera ciudad.';

  @override
  String get achievementExplorationCities5Name => 'Cinco ciudades';

  @override
  String get achievementExplorationCities5Description =>
      'Corre por 5 ciudades diferentes.';

  @override
  String get achievementExplorationFirstCountryName => 'País extranjero';

  @override
  String get achievementExplorationFirstCountryDescription =>
      'Corre en un segundo país.';

  @override
  String get achievementChallengesFirstName => 'Primer reto';

  @override
  String get achievementChallengesFirstDescription =>
      'Completa tu primer reto.';

  @override
  String get achievementChallengesTenName => 'Diez retos';

  @override
  String get achievementChallengesTenDescription => 'Completa 10 retos.';

  @override
  String get achievementChallengesFiftyName => 'Cincuenta retos';

  @override
  String get achievementChallengesFiftyDescription => 'Completa 50 retos.';

  @override
  String get achievementChallengesFirstLegendaryName => 'Reto legendario';

  @override
  String get achievementChallengesFirstLegendaryDescription =>
      'Completa un reto legendario.';

  @override
  String get achievementChallengesMonthlySweepName => 'Mes completo';

  @override
  String get achievementChallengesMonthlySweepDescription =>
      'Completa todos los retos de un mes.';

  @override
  String get achievementStravaFirstImportName => 'Primera importación';

  @override
  String get achievementStravaFirstImportDescription =>
      'Importa tu primera actividad de Strava.';

  @override
  String get achievementStravaImports10Name => 'Diez importaciones';

  @override
  String get achievementStravaImports10Description =>
      'Importa 10 actividades de Strava.';

  @override
  String get achievementStravaImports100Name => 'Cien importaciones';

  @override
  String get achievementStravaImports100Description =>
      'Importa 100 actividades de Strava.';

  @override
  String get achievementStravaYearName => 'Un año con Strava';

  @override
  String get achievementStravaYearDescription =>
      'Lleva un año conectado con Strava.';

  @override
  String get achievementShoesFirstName => 'Primer par';

  @override
  String get achievementShoesFirstDescription =>
      'Registra tus primeras zapatillas.';

  @override
  String get achievementShoesKm100Name => '100 km con un par';

  @override
  String get achievementShoesKm100Description =>
      'Alcanza 100 km con unas zapatillas.';

  @override
  String get achievementShoesKm500Name => '500 km con un par';

  @override
  String get achievementShoesKm500Description =>
      'Alcanza 500 km con unas zapatillas.';

  @override
  String get achievementShoesFirstRetiredName => 'Merecido descanso';

  @override
  String get achievementShoesFirstRetiredDescription =>
      'Retira tu primer par de zapatillas.';

  @override
  String get achievementShoesRotation3Name => 'Rotación';

  @override
  String get achievementShoesRotation3Description => 'Ten 3 pares en rotación.';

  @override
  String get achievementShoesTotal1000Name => '1.000 km en zapatillas';

  @override
  String get achievementShoesTotal1000Description =>
      'Acumula 1.000 km entre todas tus zapatillas.';

  @override
  String get achievementConquestFirstName => 'Primera conquista';

  @override
  String get achievementConquestFirstDescription =>
      'Conquista tu primera zona.';

  @override
  String get achievementConquestTenName => 'Conquistador';

  @override
  String get achievementConquestTenDescription => 'Conquista 10 zonas.';

  @override
  String get achievementConquestFirstShareName => 'Deja tu huella';

  @override
  String get achievementConquestFirstShareDescription =>
      'Comparte tu primera conquista.';

  @override
  String get achievementConquestCities5Name => 'Cronista urbano';

  @override
  String get achievementConquestCities5Description =>
      'Documenta conquistas en 5 ciudades.';

  @override
  String get achievementUnknownName => 'Logro desconocido';

  @override
  String get achievementUnknownDescription => 'Detalles no disponibles.';

  @override
  String get runAction => 'Correr';

  @override
  String get navMap => 'Mapa';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navClub => 'Club';

  @override
  String get runTimeStat => 'Tiempo';

  @override
  String get runDistanceStat => 'KM';

  @override
  String get runPaceStat => 'Ritmo por km';

  @override
  String get finishRun => 'Finalizar';

  @override
  String get runForegroundNotificationTitle => 'TRAZOS · carrera en curso';

  @override
  String get runForegroundNotificationText =>
      'Registrando tu ruta aunque bloquees el móvil.';

  @override
  String areaSquareKilometers(String value) {
    return '$value km²';
  }

  @override
  String areaSquareMeters(String value) {
    return '$value m²';
  }

  @override
  String get territoryConqueredTitle => '¡Territorio conquistado!';

  @override
  String get enclosureClosedTitle => 'Cerco cerrado';

  @override
  String territoryConqueredMessage(String area) {
    return 'Has conquistado $area. ¡Defiéndelo!';
  }

  @override
  String get captureInsufficientDistance => 'Debes correr al menos 500 m.';

  @override
  String get captureInvalidSpeed =>
      'Velocidad no válida. El recorrido debe hacerse corriendo (sin bici/coche).';

  @override
  String get captureAreaTooSmall =>
      'El área es muy pequeña. Haz un cerco más grande.';

  @override
  String get captureInvalidPolygon =>
      'Cerco inválido. Vuelve a trazar la ruta.';

  @override
  String get captureServerError => 'Error del servidor. Inténtalo de nuevo.';

  @override
  String get leaveMyMark => 'Dejar mi huella';

  @override
  String get backToMap => 'Volver al mapa';

  @override
  String get challengesTitle => 'Retos';

  @override
  String get challengeFirst5KmTitle => 'Primeros 5 km';

  @override
  String get challengeFirst5KmDescription => 'Acumula 5 km corriendo.';

  @override
  String get challengeLongDistanceRunnerTitle => 'Fondista';

  @override
  String get challengeLongDistanceRunnerDescription => 'Acumula 20 km.';

  @override
  String get challengeHalfCenturyTitle => 'Medio centenar';

  @override
  String get challengeHalfCenturyDescription => 'Acumula 50 km.';

  @override
  String get challengeCenturionTitle => 'Centurión';

  @override
  String get challengeCenturionDescription => 'Acumula 100 km.';

  @override
  String get challengeFallbackTitle => 'Reto';

  @override
  String get challengeFallbackDescription =>
      'Completa el objetivo para conseguir la recompensa.';

  @override
  String get challengeCompletedStatus => 'Completado';

  @override
  String get challengeInProgressStatus => 'En progreso';

  @override
  String get claimChallenge => 'Reclamar';

  @override
  String get shoesTitle => 'Mis zapatillas';

  @override
  String get syncWithStrava => 'Sincronizar con Strava';

  @override
  String get shoesSyncing => 'Sincronizando con Strava…';

  @override
  String get shoesConnectStravaToImport =>
      'Conecta Strava y autoriza el acceso para importar zapatillas.';

  @override
  String get shoesSynced => 'Zapatillas sincronizadas.';

  @override
  String get shoesActivePairs => 'Pares activos';

  @override
  String get shoesTotalKm => 'Km totales';

  @override
  String get shoesPrimary => 'Principal';

  @override
  String distanceKilometers(String value) {
    return '$value km';
  }

  @override
  String get shoeWearConfigureLimit =>
      'Configura un límite para estimar el desgaste.';

  @override
  String get shoeWearLikeNew => 'Como nuevas.';

  @override
  String get shoeWearGoodCondition => 'En buen estado.';

  @override
  String get shoeWearAdvancedUse => 'Uso avanzado.';

  @override
  String get shoeWearCheckSole => 'Conviene revisar suela y amortiguación.';

  @override
  String get shoeWearReplacementRecommended =>
      'Has superado el límite: sustitución recomendada.';

  @override
  String get shoesEmptyTitle => 'Aún no tienes zapatillas';

  @override
  String get shoesEmptyDescription =>
      'Importa tus zapatillas y su kilometraje desde Strava.';

  @override
  String get shoeWearDisclaimer =>
      'Estimación orientativa basada en kilometraje y uso. Revisa físicamente tus zapatillas.';

  @override
  String get clubNotFound => 'Club no encontrado';

  @override
  String clubCityMemberCount(String city, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
    );
    return '$city · $_temp0';
  }

  @override
  String get clubAdminBadge => 'Admin';

  @override
  String get clubZonesStat => 'Zonas';

  @override
  String get clubTotalKmStat => 'Km totales';

  @override
  String get clubChatAction => 'Chat';

  @override
  String get clubEventsAction => 'Eventos';

  @override
  String get leaveClubAction => 'Abandonar club';

  @override
  String get clubAdminLeaveNotice =>
      'Eres el administrador. Si te vas, el club pasa al miembro más antiguo (o se elimina si eres el único).';

  @override
  String get clubLogoUpdated => 'Logo del club actualizado.';

  @override
  String clubLogoUploadError(String error) {
    return 'No se pudo subir el logo: $error';
  }

  @override
  String clubAdminLeaveConfirmation(String name) {
    return 'Eres el administrador de $name. Si lo abandonas, el club pasará al miembro más antiguo (o se eliminará si eres el único). ¿Continuar?';
  }

  @override
  String clubLeaveConfirmation(String name) {
    return '¿Seguro que quieres abandonar $name?';
  }

  @override
  String get continueAction => 'Continuar';

  @override
  String get confirmTitle => 'Confirmar';

  @override
  String get clubLeaveIrreversibleConfirmation =>
      'Esta acción no se puede deshacer. ¿Confirmas que quieres salir del club?';

  @override
  String get noAction => 'No';

  @override
  String get yesLeaveClub => 'Sí, abandonar';

  @override
  String get clubLeftSuccess => 'Has abandonado el club.';

  @override
  String clubLeaveError(String error) {
    return 'Error al salir: $error';
  }

  @override
  String get clubInviteCodeLabel => 'Código de invitación';

  @override
  String get clubCodeCopied => 'Código copiado';

  @override
  String minCharacters(int count) {
    return 'Mínimo $count caracteres';
  }

  @override
  String get clubCodeNotFound => 'Código de club no encontrado';

  @override
  String get joinOrCreateClubTitle => 'Únete o crea un club';

  @override
  String get clubTeamRankingSubtitle => 'Corre en equipo y domina el ranking';

  @override
  String get createRunClubTitle => 'Crear nuevo RunClub';

  @override
  String get clubNameLabel => 'Nombre del club';

  @override
  String get cityLabel => 'Ciudad';

  @override
  String get createClubAction => 'Crear club';

  @override
  String get orJoinWithCode => 'o únete con código';

  @override
  String get clubEventsTitle => 'Eventos del club';

  @override
  String get notInAClub => 'No estás en ningún club';

  @override
  String get clubEventsEmptyTitle => 'Aún no hay eventos';

  @override
  String get clubEventsEmptyDescription =>
      'Crea uno con el botón de abajo y planifica con tu club.';

  @override
  String get clubChatTitle => 'Chat del club';

  @override
  String get clubChatEmpty => 'Sé el primero en escribir';

  @override
  String get clubChatMessageHint => 'Escribe un mensaje…';

  @override
  String get eventTitleLocationRequired => 'Pon al menos título y lugar.';

  @override
  String eventCreateError(String error) {
    return 'Error al crear: $error';
  }

  @override
  String get newEventTitle => 'Nuevo evento';

  @override
  String get eventTitleLabel => 'Título del evento';

  @override
  String get eventLocationLabel => 'Lugar';

  @override
  String get eventLocationHint => 'Ej: Parque del Retiro, Puerta de Alcalá';

  @override
  String get changeAction => 'Cambiar';

  @override
  String get eventNotesLabel => 'Notas';

  @override
  String get eventNotesHint => 'Ritmo, distancia, qué llevar…';

  @override
  String get eventPublishGeneralBoard => 'Publicar en el tablón general';

  @override
  String get eventPublicDescription =>
      'Cualquiera podrá verlo y apuntarse, tenga club o no.';

  @override
  String get removeImage => 'Quitar imagen';

  @override
  String get addOptionalCover => 'Añadir portada (opcional)';

  @override
  String get settingsEmailTitle => 'Correo';

  @override
  String get myConquestsTitle => 'Mis conquistas';

  @override
  String get myConquestsLoadError => 'No se pudieron cargar tus conquistas.';

  @override
  String get youFallbackName => 'Tú';

  @override
  String get onlyMeVisibility => 'Solo yo';

  @override
  String get groupVisibility => 'Grupo';

  @override
  String archivedVisibility(String visibility) {
    return '$visibility · Archivada';
  }

  @override
  String conquestViews(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString visualizaciones',
      one: '1 visualización',
      zero: 'Ninguna visualización',
    );
    return '$_temp0';
  }

  @override
  String get conquestUnderReview => 'Esta publicación está en revisión';

  @override
  String get conquestHidden => 'Esta publicación está oculta';

  @override
  String get conquestRemoved => 'Esta publicación fue retirada';

  @override
  String conquestModerationStatus(String status) {
    return 'Estado de moderación: $status';
  }

  @override
  String get myConquestsEmptyTitle => 'Aún no has compartido conquistas';

  @override
  String get myConquestsEmptyDescription =>
      'Después de conquistar una zona podrás guardar una foto, una historia o un recuerdo.';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get reactionUpdateError => 'No se pudo actualizar la reacción.';

  @override
  String get reportPostAction => 'Reportar publicación';

  @override
  String blockRunnerAction(String name) {
    return 'Bloquear a $name';
  }

  @override
  String get reportSubmittedThanks => 'Gracias. Revisaremos esta publicación.';

  @override
  String get reportAlreadySubmitted => 'Ya habías reportado esta publicación.';

  @override
  String blockRunnerTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get blockRunnerDescription =>
      'Dejarás de ver sus conquistas y no podréis interactuar.';

  @override
  String runnerBlocked(String name) {
    return '$name ha sido bloqueado.';
  }

  @override
  String get blockRunnerError => 'No se pudo bloquear al corredor.';

  @override
  String get conquestTitle => 'Conquista';

  @override
  String get conquestUnavailable => 'Esta conquista ya no está disponible.';

  @override
  String get feedNextPageError => 'No se pudo cargar la siguiente página.';

  @override
  String get storiesTitle => 'Historias';

  @override
  String get storiesLoadError => 'No se pudieron cargar las historias.';

  @override
  String openRunnerStory(String name) {
    return 'Abrir historia de $name';
  }

  @override
  String get feedUpToDate => 'Estás al día.';

  @override
  String get viewMore => 'Ver más';

  @override
  String get feedEmptyTitle => 'Todavía no hay conquistas';

  @override
  String get feedEmptyDescription =>
      'Las publicaciones públicas y las de tus conexiones aparecerán aquí.';

  @override
  String get feedLoadError => 'No se pudo cargar el feed.';

  @override
  String get conquestSaved => 'Guardado.';

  @override
  String get conquestSaveError => 'No se pudo guardar la conquista.';

  @override
  String get territoryFallbackName => 'Territorio';

  @override
  String conqueredZone(String zone) {
    return 'Conquistaste $zone.';
  }

  @override
  String get selfieAction => 'Selfie';

  @override
  String get photoAction => 'Foto';

  @override
  String get optionalCaptionLabel => 'Escribe algo (opcional)';

  @override
  String get visibilityLabel => 'Visibilidad';

  @override
  String get publicOnTrazosVisibility => 'Público en Trazos';

  @override
  String get shareAsStory => 'Compartir como historia';

  @override
  String get storyExpiresIn24Hours => 'Desaparece automáticamente en 24 horas';

  @override
  String get savePrivately => 'Guardar en privado';

  @override
  String get publishAction => 'Publicar';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String conquestImageSemantics(String name) {
    return 'Imagen de la conquista de $name';
  }

  @override
  String get likeAction => 'Me gusta';

  @override
  String get applauseAction => 'Aplauso';

  @override
  String get commentsTitle => 'Comentarios';

  @override
  String likeCountSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString me gusta',
      one: '1 me gusta',
      zero: 'Ningún me gusta',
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
      other: '$countString aplausos',
      one: '1 aplauso',
      zero: 'Ningún aplauso',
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
      other: '$countString comentarios',
      one: '1 comentario',
      zero: 'Ningún comentario',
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
    return 'Avatar de $name';
  }

  @override
  String get storyBadge => 'Historia';

  @override
  String get invalidComment => 'Comentario no válido.';

  @override
  String get commentPublishError => 'No se pudo publicar el comentario.';

  @override
  String get commentDeleteError => 'No se pudo eliminar el comentario.';

  @override
  String get closeAction => 'Cerrar';

  @override
  String get commentsLoadError => 'No se pudieron cargar los comentarios.';

  @override
  String get commentsEmpty => 'Sé el primero en comentar.';

  @override
  String get commentHint => 'Escribe un comentario';

  @override
  String get publishComment => 'Publicar comentario';

  @override
  String get deleteComment => 'Eliminar comentario';

  @override
  String get invalidReportDetails => 'Los detalles no son válidos.';

  @override
  String get reportSubmitError => 'No se pudo enviar el reporte.';

  @override
  String get reportPrivacyDescription =>
      'Revisaremos el contenido sin compartir tu identidad con el autor.';

  @override
  String get reportReasonLabel => 'Motivo';

  @override
  String get optionalReportDetails => 'Detalles (opcional)';

  @override
  String get submitReport => 'Enviar reporte';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonHarassment => 'Acoso';

  @override
  String get reportReasonHateSpeech => 'Discurso de odio';

  @override
  String get reportReasonViolence => 'Violencia';

  @override
  String get reportReasonSexualContent => 'Contenido sexual';

  @override
  String get reportReasonDangerousActivity => 'Actividad peligrosa';

  @override
  String get reportReasonPrivacy => 'Privacidad';

  @override
  String get reportReasonMisinformation => 'Información falsa';

  @override
  String get reportReasonOther => 'Otro motivo';

  @override
  String get challengeCompletedCelebration => '¡Reto completado!';

  @override
  String levelReached(int level) {
    return '¡Nivel $level alcanzado!';
  }

  @override
  String newAchievement(String name) {
    return 'Nuevo logro: $name';
  }

  @override
  String get greatAction => 'Genial';

  @override
  String get mapYourTerritory => 'Tu territorio';

  @override
  String get mapNoTerritoryTitle => 'Aún sin territorio';

  @override
  String get mapNoTerritoryHint =>
      'Sal, vuelve al punto de partida y la zona que rodees será tuya.';

  @override
  String zonesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '1 zona',
    );
    return '$_temp0';
  }

  @override
  String get runCloseLoop => 'Cierra el cerco';

  @override
  String runDistanceToStart(String distance) {
    return '$distance m hasta el inicio';
  }

  @override
  String runMinimumLeft(String distance) {
    return 'Faltan $distance m para poder cerrar';
  }

  @override
  String get runPaused => 'En pausa';

  @override
  String get runPauseAction => 'Pausar carrera';

  @override
  String get runResumeAction => 'Reanudar carrera';

  @override
  String get runCapturing => 'Reclamando tu territorio…';

  @override
  String get runWaitingGps => 'Buscando señal GPS…';

  @override
  String get runFinishTitle => '¿Terminar la carrera?';

  @override
  String get runFinishBody =>
      'El cerco no está cerrado. La carrera se guarda, pero no conquistarás la zona.';

  @override
  String get runKeepRunning => 'Seguir corriendo';

  @override
  String get rankingYou => 'Tú';

  @override
  String get medalsTitle => 'Medallas';

  @override
  String get medalLocked => 'Por conseguir';

  @override
  String medalUnlockedOn(String date) {
    return 'Conseguida el $date';
  }

  @override
  String get rarityCommon => 'Común';

  @override
  String get rarityUncommon => 'Poco común';

  @override
  String get rarityRare => 'Rara';

  @override
  String get rarityEpic => 'Épica';

  @override
  String get rarityLegendary => 'Legendaria';

  @override
  String starsSemantics(int stars) {
    return '$stars de 5 estrellas';
  }

  @override
  String get seeAllAction => 'Ver todo';
}
