// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Movix';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get home => 'Home';

  @override
  String get comment => '----------------------------------------------';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get name => 'Name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get noEmail => 'No email';

  @override
  String get verified => 'Verified';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully';

  @override
  String get changePassword => 'Change Password';

  @override
  String get preference => 'Preference';

  @override
  String get notifications => 'Notifications';

  @override
  String get about => 'About';

  @override
  String get aboutApp => 'About App';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get chooseYourLanguage => 'Choose your language';

  @override
  String get selectYourPreferredLanguage => 'Select your preferred language';

  @override
  String get confirm => 'Confirm';

  @override
  String get logout => 'Log Out';

  @override
  String get logoutQuestion => 'Log out?';

  @override
  String get logoutConfirmationDescription =>
      'Are you sure you want to log out of your MOVIX account? Locally cached favorites will remain safe.';

  @override
  String get aboutUs => 'About Us';

  @override
  String get applicationDescription => 'APPLICATION DESCRIPTION';

  @override
  String get applicationDescriptionContent =>
      'Discover movies and TV shows, explore cast information, and keep track of your favorites and watchlist.';

  @override
  String get teamInformation => 'TEAM INFORMATION';

  @override
  String get appVersion => 'APP VERSION';

  @override
  String get informationWeCollect => '1. INFORMATION WE COLLECT';

  @override
  String get informationWeCollectContent =>
      'MOVIX processes strictly minimal metadata to fulfill personal cataloging workflows. We gather optional account credentials (display name, avatar selection) when you create an account. Your curated watchlists, favorites, and custom shelf classifications are stored within local device sandbox allocations and synchronized seamlessly with your private cloud vault.';

  @override
  String get tmdbApiIntegration => '2. TMDB API INTEGRATION';

  @override
  String get tmdbApiIntegrationContent =>
      'Our cinematic catalog is powered by public metadata retrieved through the TMDB (The Movie Database) application programming interface. MOVIX utilizes TMDB public endpoints solely to fetch posters, casting directories, synopses, and release schedules. This product uses the TMDB API but is not certified or endorsed by TMDB. Your queries transmit no personal tracking identifiers to TMDB servers.';

  @override
  String get localOfflineStorage => '3. LOCAL OFFLINE STORAGE';

  @override
  String get localOfflineStorageContent =>
      'MOVIX employs offline-first caching architectures using device-level secure key value stores and SQLite databases. All custom personal ratings, timestamped diary entries, and watch status flags remain locally accessible at full fidelity even when disconnected from the internet. When clearing app data or uninstalling without an active sync, locally held un-synced entries are erased in accordance with standard OS security policies.';

  @override
  String get acceptanceOfTerms => '1. ACCEPTANCE OF TERMS';

  @override
  String get acceptanceOfTermsContent =>
      'By launching, indexing, or synchronizing your vault via MOVIX, you explicitly agree to be bound by these legal provisions. MOVIX is designed exclusively for individual, non-commercial media cataloging, curation, and private screening record-keeping. If you do not consent to these parameters, please terminate your local session and disengage client synchronization.';

  @override
  String get tmdbDataAndContent => '2. TMDB DATA & CONTENT';

  @override
  String get tmdbDataAndContentText =>
      'All cinematic artwork, theatrical posters, 16:9 widescreen backdrops, actor biographies, and foundational filmographic metadata are integrated courtesy of The Movie Database (TMDB) API. This product uses the TMDB API but is not officially endorsed, certified, or maintained directly by TMDB.';

  @override
  String get limitationOfLiability =>
      '3. LIMITATION OF LIABILITY & DISCLAIMERS';

  @override
  String get limitationOfLiabilityContent =>
      'MOVIX is provisioned on an \"AS IS\" and \"AS AVAILABLE\" basis. While we provide resilient offline metadata caching engines, we disclaim all warranties concerning uninterrupted network transit from upstream third-party databases. Under no circumstances shall MOVIX directors, contractors, or contributors be liable for indirect, incidental, or exemplary damages resulting from data desynchronization or local device alterations.';
}
