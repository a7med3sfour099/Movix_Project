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
  String get settingComment =>
      '--------------------Setting-----------------------------';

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
      'MOVIX uses the information needed to provide account and app features. Account authentication is handled through Firebase Authentication. Your profile image, watchlist, favorites, watched history, ratings, and reminders are stored locally on your device using app storage and SQLite. MOVIX does not currently synchronize this library data across devices or to a cloud database. Clearing app data or uninstalling the app may remove locally stored information.';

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
      'By using MOVIX, you agree to these terms. MOVIX is designed for individual, non-commercial media cataloging, curation, and personal viewing records. Your library data is stored locally on your device and is not currently synchronized across devices. Some features require an internet connection to retrieve movie and TV show information. If you do not agree to these terms, please stop using the application.';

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
      'MOVIX is provided on an \"AS IS\" and \"AS AVAILABLE\" basis. We do not guarantee uninterrupted access to third-party services or databases. MOVIX is not responsible for data loss resulting from clearing app data, uninstalling the application, device failure, or changes made to the local device. Users are responsible for maintaining their own backups when needed.';

  @override
  String get profileComment =>
      '--------------------Profile----------------------------';

  @override
  String get watchedHistory => 'Watched History';

  @override
  String get totalWatchedMovies => 'Total Watched Movies';

  @override
  String get totalWatchedTvShows => 'Total Watched TV Shows';

  @override
  String get movies => 'Movies';

  @override
  String get series => 'Series';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get moviesInWatchlist => 'Movies in\nWatchlist';

  @override
  String get tvShowsInWatchlist => 'TV Shows in Watchlist';

  @override
  String get saved => 'Saved';

  @override
  String get allTimeFavorites => 'All-Time Favorites';

  @override
  String get favoriteMovies => 'Favorite Movies';

  @override
  String get favoriteTvShows => 'Favorite TV Shows';

  @override
  String get curated => 'Curated';

  @override
  String get user => 'User';
}
