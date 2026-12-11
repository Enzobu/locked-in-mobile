// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Locked In';

  @override
  String get home => 'Startseite';

  @override
  String get map => 'Karte';

  @override
  String get reservations => 'Reservierungen';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get theme => 'Thema';

  @override
  String get darkMode => 'Dunkelmodus';

  @override
  String get lightMode => 'Hellmodus';

  @override
  String get systemMode => 'System';

  @override
  String get login => 'Anmelden';

  @override
  String get register => 'Registrieren';

  @override
  String get logout => 'Abmelden';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get loginSubtitle =>
      'Melden Sie sich an, um auf Ihre Schließfächer zuzugreifen';

  @override
  String get emailRequired => 'E-Mail ist erforderlich';

  @override
  String get emailInvalid => 'E-Mail ist ungültig';

  @override
  String get passwordRequired => 'Passwort ist erforderlich';

  @override
  String get passwordTooShort =>
      'Das Passwort muss mindestens 8 Zeichen lang sein';

  @override
  String get loginTitle => 'Buchen Sie Ihre Schließfächer ganz einfach';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get noAccount => 'Noch kein Konto?';

  @override
  String get search => 'Suchen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get loading => 'Laden...';

  @override
  String get error => 'Fehler';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get italian => 'Italiano';

  @override
  String get registerTitle => 'Erstellen Sie Ihr Konto';

  @override
  String get registerSubtitle =>
      'Registrieren Sie sich, um Schließfächer zu buchen';

  @override
  String get firstname => 'Vorname';

  @override
  String get lastname => 'Nachname';

  @override
  String get phone => 'Telefon';

  @override
  String get confirmPassword => 'Passwort bestätigen';

  @override
  String get firstnameRequired => 'Vorname ist erforderlich';

  @override
  String get lastnameRequired => 'Nachname ist erforderlich';

  @override
  String get phoneRequired => 'Telefonnummer ist erforderlich';

  @override
  String get phoneInvalid => 'Telefonnummer ist ungültig';

  @override
  String get confirmPasswordRequired => 'Passwortbestätigung ist erforderlich';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get alreadyHaveAccount => 'Bereits ein Konto?';

  @override
  String get registerSuccess =>
      'Registrierung erfolgreich! Bitte melden Sie sich an.';

  @override
  String get invalidCredentials => 'Ungültige E-Mail oder Passwort';

  @override
  String get passwordPolicyHint =>
      'Mindestens 8 Zeichen. Ein leicht zu merkender Satz ist ideal.';

  @override
  String get sessionExpired =>
      'Ihre Sitzung ist abgelaufen. Bitte melden Sie sich erneut an.';

  @override
  String get loginUnverifiedHint =>
      'Gerade registriert? Bestätigen Sie zuerst Ihre Adresse über den Link in unserer E-Mail.';

  @override
  String get resendVerificationEmail => 'Bestätigungs-E-Mail erneut senden';

  @override
  String get forgotPasswordTitle => 'Passwort vergessen';

  @override
  String get forgotPasswordSubtitle =>
      'Geben Sie die Adresse Ihres Kontos ein: Wir senden Ihnen einen Link, um ein neues Passwort zu wählen.';

  @override
  String get sendResetLink => 'Link senden';

  @override
  String get resetLinkSentTitle => 'Prüfen Sie Ihr Postfach';

  @override
  String resetLinkSentBody(String email) {
    return 'Falls für $email ein Konto existiert, wurde soeben ein Link zum Festlegen eines neuen Passworts gesendet. Er ist 1 Stunde gültig.';
  }

  @override
  String get backToLogin => 'Zurück zur Anmeldung';

  @override
  String get resendLink => 'Link erneut senden';

  @override
  String resendLinkIn(int seconds) {
    return 'Link erneut senden in $seconds s';
  }

  @override
  String get resetPasswordTitle => 'Neues Passwort';

  @override
  String get resetPasswordSubtitle =>
      'Wählen Sie ein neues Passwort. Sie werden auf allen Geräten abgemeldet.';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get resetPasswordSubmit => 'Passwort speichern';

  @override
  String get resetPasswordSuccess =>
      'Passwort geändert. Melden Sie sich mit dem neuen an.';

  @override
  String get linkInvalidTitle => 'Ungültiger oder abgelaufener Link';

  @override
  String get resetLinkInvalidBody =>
      'Dieser Link ist nicht mehr gültig: Er wurde bereits verwendet oder ist älter als eine Stunde. Fordern Sie einen neuen an.';

  @override
  String get requestNewLink => 'Neuen Link anfordern';

  @override
  String get checkEmailTitle => 'Bestätigen Sie Ihre E-Mail-Adresse';

  @override
  String checkEmailBody(String email) {
    return 'Wir haben einen Bestätigungslink an $email gesendet. Öffnen Sie ihn auf diesem Telefon, um Ihr Konto zu aktivieren. Er ist 48 Stunden gültig.';
  }

  @override
  String get checkEmailBodyNoEmail =>
      'Geben Sie Ihre Adresse ein, um einen neuen Bestätigungslink zu erhalten.';

  @override
  String get checkEmailSpamHint =>
      'Nichts erhalten? Sehen Sie im Spam-Ordner nach und senden Sie den Link erneut.';

  @override
  String get verificationEmailResent =>
      'Falls diese Adresse auf Bestätigung wartet, wurde soeben ein neuer Link gesendet.';

  @override
  String get verifyingEmail => 'Ihre Adresse wird bestätigt…';

  @override
  String get emailVerified => 'Adresse bestätigt. Willkommen!';

  @override
  String get verifyLinkInvalidBody =>
      'Dieser Bestätigungslink ist nicht mehr gültig: Er wurde bereits verwendet oder ist älter als 48 Stunden. Fordern Sie einen neuen an.';

  @override
  String get legalAcceptance =>
      'Ich akzeptiere die Nutzungs- und Verkaufsbedingungen und habe die Datenschutzerklärung gelesen.';

  @override
  String get legalTermsOfService => 'Nutzungsbedingungen';

  @override
  String get legalTermsOfSale => 'Verkaufsbedingungen';

  @override
  String get legalPrivacyPolicy => 'Datenschutz';

  @override
  String get legalAcceptanceRequired =>
      'Akzeptieren Sie die Bedingungen, um Ihr Konto zu erstellen.';

  @override
  String get legalDocumentsLoadError =>
      'Die Bedingungen konnten nicht geladen werden.';

  @override
  String get linkOpenError => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get authNetworkError =>
      'Keine Verbindung. Prüfen Sie Ihr Netzwerk und versuchen Sie es erneut.';

  @override
  String get authServerError =>
      'Der Dienst ist vorübergehend nicht verfügbar. Versuchen Sie es gleich noch einmal.';

  @override
  String get authUnknownError =>
      'Ein Fehler ist aufgetreten. Versuchen Sie es erneut.';

  @override
  String get authValidationError => 'Einige Felder sind ungültig.';

  @override
  String get passwordTooLong => 'Das Passwort ist zu lang';

  @override
  String get homeGreeting => 'Willkommen';

  @override
  String get homeTitle => 'Finden Sie Ihr Schließfach';

  @override
  String availableLockers(int available, int total) {
    return '$available/$total verfügbar';
  }

  @override
  String get rechargeable => 'Aufladen';

  @override
  String get notRechargeable => 'Nicht aufladbar';

  @override
  String get noLockersTitle => 'Keine Schließfächer verfügbar';

  @override
  String get noLockersSubtitle =>
      'Derzeit sind keine Schließfachpunkte verfügbar. Bitte versuchen Sie es später erneut.';

  @override
  String get lockerBays => 'Schließfachpunkte';

  @override
  String get searchLockerBays => 'Schließfachpunkte suchen...';

  @override
  String noSearchResults(String query) {
    return 'Keine Ergebnisse für \"$query\". Versuchen Sie einen anderen Begriff.';
  }

  @override
  String get filters => 'Filter';

  @override
  String get resetFilters => 'Zurücksetzen';

  @override
  String get filterPrice => 'Preis';

  @override
  String get filterSize => 'Größe';

  @override
  String get filterMaterial => 'Material';

  @override
  String get filterRechargeable => 'Nur aufladbar';

  @override
  String get filterSizeSmall => 'S';

  @override
  String get filterSizeMedium => 'M';

  @override
  String get filterSizeLarge => 'L';

  @override
  String get filterDistance => 'Entfernung';

  @override
  String filterDistanceMax(String distance) {
    return 'Max. $distance km';
  }

  @override
  String get filterDistanceNoLimit => 'Unbegrenzt';

  @override
  String showResults(int count) {
    return '$count Ergebnisse anzeigen';
  }

  @override
  String get noFilterResults => 'Keine Schließfächer entsprechen Ihren Filtern';

  @override
  String get lockerBayDetail => 'Punktdetails';

  @override
  String get lockerBayAddress => 'Adresse';

  @override
  String get lockerBayCompany => 'Unternehmen';

  @override
  String get lockerBayLockers => 'Schließfächer';

  @override
  String lockerNumber(int number) {
    return 'Schließfach Nr. $number';
  }

  @override
  String get dimensions => 'Maße';

  @override
  String get lockerType => 'Typ';

  @override
  String lockerSize(int width, int height, int depth) {
    return '$width × $height × $depth cm';
  }

  @override
  String get lockerAvailable => 'Verfügbar';

  @override
  String get lockerReserved => 'Reserviert';

  @override
  String get lockerOccupied => 'Belegt';

  @override
  String get lockerOutOfOrder => 'Außer Betrieb';

  @override
  String get lockerOffline => 'Offline';

  @override
  String get reserveLocker => 'Reservieren';

  @override
  String pricePerDay(String price) {
    return '$price €';
  }

  @override
  String get mapLockerBays => 'Schließfachpunkte';

  @override
  String mapLockerBayCount(int count) {
    return '$count Schließfächer';
  }

  @override
  String get mapSeeDetails => 'Details anzeigen';

  @override
  String get mapAroundMe => 'In meiner Nähe';

  @override
  String get mapNearest => 'Nächstgelegene';

  @override
  String mapDistance(String distance) {
    return '$distance';
  }

  @override
  String get mapLocationDenied => 'Standortzugriff wurde verweigert';

  @override
  String get mapLocationDeniedForever =>
      'Standortzugriff ist deaktiviert. Aktivieren Sie ihn in den Einstellungen.';

  @override
  String get mapLocationServiceDisabled => 'Ortungsdienst ist deaktiviert';

  @override
  String get mapOpenSettings => 'Einstellungen öffnen';

  @override
  String get mapMyPosition => 'Meine Position';

  @override
  String get reservationFlowTitle => 'Schließfach reservieren';

  @override
  String get reservationSelectDate => 'Planen Sie Ihre Reservierung';

  @override
  String get reservationStartDate => 'Datum';

  @override
  String get reservationStartTime => 'Startzeit';

  @override
  String get reservationDurationLabel => 'Dauer';

  @override
  String reservationDurationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String reservationDurationHoursMinutes(int hours, String minutes) {
    return '${hours}h$minutes';
  }

  @override
  String get reservationNext => 'Weiter';

  @override
  String get reservationSummaryTitle => 'Zusammenfassung';

  @override
  String get reservationLocker => 'Schließfach';

  @override
  String get reservationLocation => 'Standort';

  @override
  String get reservationPeriod => 'Zeitraum';

  @override
  String get reservationTotalPrice => 'Gesamt';

  @override
  String reservationPrice(String price) {
    return '$price €';
  }

  @override
  String get reservationConfirm => 'Reservierung bestätigen';

  @override
  String get reservationSuccessTitle => 'Reservierung bestätigt!';

  @override
  String get reservationSuccessSubtitle =>
      'Ihr Schließfach ist reserviert. Zeigen Sie diesen Code bei der Ankunft.';

  @override
  String get reservationCode => 'Reservierungscode';

  @override
  String get reservationBackToHome => 'Zurück zur Startseite';

  @override
  String get reservationViewAll => 'Meine Reservierungen anzeigen';

  @override
  String get reservationSelectDateHint => 'Tippen zum Auswählen';

  @override
  String get reservationDateFrom => 'Beginn';

  @override
  String get reservationDateTo => 'Ende';

  @override
  String reservationMaxDuration(int minutes) {
    return 'Max. Dauer: $minutes Min.';
  }

  @override
  String get reservationErrorGeneric =>
      'Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get reservationsEmpty => 'Keine Reservierungen';

  @override
  String get reservationsEmptySubtitle =>
      'Sie haben noch keine Reservierungen. Buchen Sie Ihr erstes Schließfach!';

  @override
  String get reservationStatusPending => 'Ausstehend';

  @override
  String get reservationStatusConfirmed => 'Bestätigt';

  @override
  String get reservationStatusActive => 'Aktiv';

  @override
  String get reservationStatusCompleted => 'Abgeschlossen';

  @override
  String get reservationStatusCancelled => 'Storniert';

  @override
  String get reservationStatusExpired => 'Abgelaufen';

  @override
  String get reservationsUpcoming => 'Bevorstehend';

  @override
  String get reservationsPast => 'Vergangene';

  @override
  String get reservationCancelTitle => 'Reservierung stornieren';

  @override
  String get reservationCancelMessage =>
      'Möchten Sie diese Reservierung wirklich stornieren?';

  @override
  String get reservationCancelConfirm => 'Stornierung bestätigen';

  @override
  String get reservationDetailTitle => 'Reservierungsdetail';

  @override
  String get reservationDetailLocker => 'Schließfach';

  @override
  String get reservationDetailLockerBay => 'Abholpunkt';

  @override
  String get reservationDetailPeriod => 'Zeitraum';

  @override
  String get reservationDetailDuration => 'Dauer';

  @override
  String get reservationDetailPrice => 'Preis';

  @override
  String get reservationDetailSpecifications => 'Spezifikationen';

  @override
  String reservationDetailDimensions(int width, int height, int depth) {
    return '$width × $height × $depth cm';
  }

  @override
  String get reservationDetailMaterial => 'Material';

  @override
  String get reservationDetailCancelReservation => 'Reservierung stornieren';

  @override
  String get profilePersonalInfo => 'Persönliche Informationen';

  @override
  String get profilePreferences => 'Einstellungen';

  @override
  String get profileAbout => 'Über';

  @override
  String profileVersion(String version) {
    return 'Version $version';
  }

  @override
  String profileMemberSince(String date) {
    return 'Mitglied seit $date';
  }

  @override
  String get profileTerms => 'Nutzungsbedingungen';

  @override
  String get profilePrivacy => 'Datenschutzrichtlinie';

  @override
  String get profileHelp => 'Hilfe & Support';

  @override
  String get profileLogoutConfirm => 'Möchten Sie sich wirklich abmelden?';

  @override
  String get profileEdit => 'Profil bearbeiten';

  @override
  String get profileChangePassword => 'Passwort ändern';

  @override
  String get profileCurrentPassword => 'Aktuelles Passwort';

  @override
  String get profileNewPassword => 'Neues Passwort';

  @override
  String get profileEditSuccess => 'Profil erfolgreich aktualisiert';

  @override
  String get profileEditError => 'Fehler beim Aktualisieren des Profils';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get paymentTitle => 'Zahlung';

  @override
  String get paymentSubtitle => 'Schließen Sie Ihre Reservierung sicher ab';

  @override
  String get paymentCardDetails => 'Kartenzahlung';

  @override
  String get paymentStripeInfo =>
      'Sie werden zu einem sicheren Stripe-Zahlungsformular weitergeleitet.';

  @override
  String paymentPay(String price) {
    return '$price € bezahlen';
  }

  @override
  String get paymentProceed => 'Zur Zahlung';

  @override
  String get paymentSecure => 'Sichere Zahlung';

  @override
  String get paymentError =>
      'Zahlung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get errorNetwork =>
      'Verbindung nicht möglich. Überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get errorServer =>
      'Ein Serverfehler ist aufgetreten. Bitte versuchen Sie es später erneut.';

  @override
  String get errorUnknown =>
      'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get nearbyBays => 'Autour de vous';

  @override
  String get allBays => 'Tous les points';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get nearbyDescription =>
      'Les points de casiers les plus proches de vous';

  @override
  String totalLockers(int count) {
    return '$count casiers au total';
  }

  @override
  String cities(int count) {
    return '$count villes';
  }

  @override
  String fromPrice(String price) {
    return 'dès $price €';
  }

  @override
  String filteredResults(int count) {
    return '$count Schließfächer gefunden';
  }

  @override
  String get clearFilters => 'Filter löschen';

  @override
  String get openLocker => 'Schließfach öffnen';

  @override
  String get openLockerOpening => 'Schließfach wird geöffnet...';

  @override
  String get openLockerSuccess => 'Schließfach geöffnet!';

  @override
  String get openLockerSuccessSubtitle =>
      'Ihr Schließfach ist jetzt entriegelt. Sie können darauf zugreifen.';

  @override
  String get openLockerError =>
      'Schließfach konnte nicht geöffnet werden. Bitte versuchen Sie es erneut.';

  @override
  String get openLockerDone => 'Fertig';

  @override
  String get profilePasswordChangeSuccess => 'Passwort erfolgreich geändert';

  @override
  String get profileCurrentPasswordIncorrect =>
      'Das aktuelle Passwort ist falsch';

  @override
  String get profileNewPasswordInvalid => 'Das neue Passwort ist ungültig';

  @override
  String get profilePasswordChangeError =>
      'Passwort konnte nicht geändert werden. Bitte erneut versuchen.';

  @override
  String get profileNewPasswordTooShort =>
      'Das Passwort muss mindestens 8 Zeichen lang sein';

  @override
  String get profileNewPasswordSameAsCurrent =>
      'Das neue Passwort muss sich vom aktuellen unterscheiden';

  @override
  String get bookingSlotUnavailable =>
      'Dieser Zeitraum ist für dieses Schließfach nicht mehr verfügbar. Bitte wähle einen anderen.';

  @override
  String get bookingInvalidDuration =>
      'Die gewählte Dauer ist für dieses Schließfach ungültig.';

  @override
  String get bookingNetworkError =>
      'Verbindung fehlgeschlagen. Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get authTooManyAttempts =>
      'Zu viele Versuche. Versuche es in einer Minute erneut.';

  @override
  String get reservationRefundLabel => 'Erstattung';

  @override
  String get reservationRefundSucceeded => 'Abgeschlossen';

  @override
  String get reservationRefundPending => 'In Bearbeitung';

  @override
  String get reservationRefundFailed => 'Fehlgeschlagen';

  @override
  String get reservationRefundNotApplicable => 'Nicht zutreffend';

  @override
  String reservationCancelledOn(String date) {
    return 'Storniert am $date';
  }
}
