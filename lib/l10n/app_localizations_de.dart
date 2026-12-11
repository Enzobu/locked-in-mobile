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
      'Das Passwort muss mindestens 6 Zeichen lang sein';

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
  String get profilePhoneHelper => 'Internationales Format, z. B. +33612345678';

  @override
  String get profileEmailChangeHint =>
      'Bestätigen Sie die Änderung Ihrer Adresse mit Ihrem Passwort. Ein Bestätigungslink wird an die neue Adresse gesendet.';

  @override
  String get profileEmailTaken => 'Diese E-Mail-Adresse wird bereits verwendet';

  @override
  String profileEmailChangePending(String email) {
    return 'Ein Bestätigungslink wurde an $email gesendet. Bis dahin bleibt Ihre aktuelle Adresse gültig.';
  }

  @override
  String profilePendingEmail(String email) {
    return 'Wartet auf Bestätigung: $email';
  }

  @override
  String get profilePendingEmailCancel => 'Änderung abbrechen';

  @override
  String get profileTooManyAttempts =>
      'Zu viele Versuche. Versuchen Sie es in 15 Minuten erneut.';

  @override
  String get profileNetworkError =>
      'Keine Verbindung. Prüfen Sie Ihr Netzwerk und versuchen Sie es erneut.';

  @override
  String get emailChangeConfirmTitle => 'E-Mail-Bestätigung';

  @override
  String get emailChangeConfirming => 'Ihre neue Adresse wird bestätigt…';

  @override
  String emailChangeConfirmed(String email) {
    return 'Ihre E-Mail-Adresse lautet jetzt $email.';
  }

  @override
  String get emailChangeInvalidLink =>
      'Dieser Link ist ungültig, abgelaufen oder wurde bereits verwendet. Fordern Sie in Ihrem Profil einen neuen an.';

  @override
  String get emailChangeTaken =>
      'Diese Adresse gehört inzwischen zu einem anderen Konto. Die Änderung wurde abgebrochen.';

  @override
  String get profileBackToProfile => 'Zurück zum Profil';

  @override
  String get profileAccountSection => 'Daten und Konto';

  @override
  String get profileInvoices => 'Zahlungen und Rechnungen';

  @override
  String get profileExportData => 'Meine Daten herunterladen';

  @override
  String get profileExportError =>
      'Ihre Daten konnten nicht heruntergeladen werden. Versuchen Sie es erneut.';

  @override
  String get profileDeleteAccount => 'Mein Konto löschen';

  @override
  String get deleteAccountWarning =>
      'Dieser Vorgang ist endgültig und kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountPersonalData =>
      'Ihre persönlichen Daten (Name, E-Mail, Telefon, Adressen) werden sofort gelöscht.';

  @override
  String get deleteAccountCards =>
      'Ihre gespeicherten Karten werden bei unserem Zahlungsdienstleister gelöscht.';

  @override
  String get deleteAccountRecords =>
      'Ihre früheren Reservierungen und Rechnungen werden ohne personenbezogene Daten aufbewahrt, wie es das Buchhaltungsrecht verlangt.';

  @override
  String get deleteAccountLogout =>
      'Sie werden abgemeldet. Sie können mit derselben Adresse ein neues Konto erstellen.';

  @override
  String get deleteAccountExportHint =>
      'Sie können zuerst eine Kopie Ihrer Daten herunterladen.';

  @override
  String get deleteAccountAcknowledge =>
      'Ich verstehe, dass die Löschung endgültig ist';

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get deleteAccountOpenReservation =>
      'Sie haben eine laufende Reservierung oder eine ausstehende Zahlung. Beenden oder stornieren Sie sie, bevor Sie Ihr Konto löschen.';

  @override
  String get deleteAccountUnavailable =>
      'Der Zahlungsdienst ist nicht erreichbar. Es wurde nichts gelöscht: Versuchen Sie es gleich erneut.';

  @override
  String get deleteAccountError =>
      'Das Konto konnte nicht gelöscht werden. Versuchen Sie es erneut.';

  @override
  String get deleteAccountDone => 'Ihr Konto wurde gelöscht.';

  @override
  String get legalTitle => 'Rechtliche Hinweise';

  @override
  String get legalTermsOfSale => 'Allgemeine Verkaufsbedingungen';

  @override
  String get legalNotice => 'Impressum';

  @override
  String legalVersion(String version) {
    return 'Fassung vom $version';
  }

  @override
  String legalAcceptedOn(String date) {
    return 'Akzeptiert am $date';
  }

  @override
  String get legalNotAccepted => 'Neue Fassung zu akzeptieren';

  @override
  String get legalUpdateRequired =>
      'Unsere Bedingungen wurden aktualisiert. Akzeptieren Sie sie, um wieder reservieren zu können.';

  @override
  String get legalAcceptButton => 'Ich akzeptiere die neuen Bedingungen';

  @override
  String get legalAccepted => 'Bedingungen akzeptiert';

  @override
  String get legalAcceptError =>
      'Ihre Zustimmung konnte nicht gespeichert werden. Versuchen Sie es erneut.';

  @override
  String get legalOpenError => 'Dieser Link kann nicht geöffnet werden.';

  @override
  String get supportIntro =>
      'Eine Frage, ein Problem mit einem Schließfach? Unser Team antwortet per E-Mail, meist innerhalb eines Werktags.';

  @override
  String get supportContact => 'Schreiben Sie uns';

  @override
  String get supportEmailSubject => 'Support-Anfrage';

  @override
  String get supportReportLocker => 'Blockiertes Schließfach melden';

  @override
  String get supportReportLockerSubtitle =>
      'Das Schließfach öffnet nicht, ein Gegenstand steckt fest…';

  @override
  String get supportReportLockerSubject => 'Blockiertes Schließfach';

  @override
  String get supportReportLockerBody =>
      'Reservierungscode:\nAdresse der Station:\nSchließfachnummer:\nBeschreibung des Problems:\n';

  @override
  String get supportHelpCenter => 'Hilfe-Center';

  @override
  String supportNoMailApp(String email) {
    return 'Keine E-Mail-App verfügbar. Schreiben Sie uns an $email.';
  }

  @override
  String get invoicesEmpty => 'Noch keine Rechnungen';

  @override
  String get invoicesEmptySubtitle =>
      'Ihre Rechnungen erscheinen hier nach jeder Zahlung.';

  @override
  String get invoicesNetPaid => 'Insgesamt bezahlt';

  @override
  String get invoiceBooking => 'Reservierung';

  @override
  String get invoiceOvertime => 'Überschreitung';

  @override
  String get invoiceCreditNote => 'Erstattung';

  @override
  String invoiceCredits(String number) {
    return 'Gutschrift zur Rechnung $number';
  }

  @override
  String invoiceIssuedOn(String date) {
    return 'Ausgestellt am $date';
  }

  @override
  String invoiceReservation(String code) {
    return 'Reservierung $code';
  }

  @override
  String get invoiceExclTax => 'Nettobetrag';

  @override
  String invoiceVat(String rate) {
    return 'MwSt. ($rate %)';
  }

  @override
  String get invoiceTotal => 'Gesamtbetrag inkl. MwSt.';

  @override
  String get invoiceDownload => 'PDF herunterladen';

  @override
  String get invoiceDownloadError =>
      'Die Rechnung konnte nicht heruntergeladen werden. Versuchen Sie es erneut.';

  @override
  String get invoicesLoadError =>
      'Ihre Rechnungen konnten nicht geladen werden.';

  @override
  String get reservationInvoices => 'Belege und Rechnungen';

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
