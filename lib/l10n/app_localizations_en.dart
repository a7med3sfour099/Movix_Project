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

  @override
  String get authComment =>
      '--------------------Authentication----------------------------';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get loginSuccessful => 'Login Successful!';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign Up';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithFacebook => 'Continue with Facebook';

  @override
  String get continueWithX => 'Continue with X';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get guestExploreMessage =>
      'Explore MOVIX without creating an account.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get confirmPassword => 'Password Confirmation';

  @override
  String get passwordMustMatch => 'Password must match';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get accountCreatedVerifyEmail =>
      'Account created! Please check your email to verify your account.';

  @override
  String get passwordMinLength => 'At least 8 characters';

  @override
  String get passwordUppercase => 'At least one uppercase letter';

  @override
  String get passwordLowercase => 'At least one lowercase letter';

  @override
  String get passwordNumberSpecial =>
      'At least one number and one special character';

  @override
  String get authEmailAlreadyInUse => 'This email is already registered.';

  @override
  String get authInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authWeakPassword => 'Your password is too weak.';

  @override
  String get authOperationNotAllowed =>
      'This authentication method is not enabled.';

  @override
  String get authUserNotFound => 'No account found with this email.';

  @override
  String get authInvalidCredential => 'Incorrect email or password.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authNetworkError =>
      'Check your internet connection and try again.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authRequiresRecentLogin =>
      'Please log in again to perform this action.';

  @override
  String get authCredentialAlreadyInUse =>
      'This credential is already linked to another account.';

  @override
  String get authEmailNotVerified =>
      'Please verify your email before logging in.';

  @override
  String get authUnknownError => 'Something went wrong. Please try again.';

  @override
  String get authNoCurrentUser =>
      'No user is currently logged in. Please log in and try again.';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get createNewPassword => 'Create New Password';

  @override
  String get passwordChangedSuccessfully => 'Password changed successfully!';

  @override
  String get passwordResetSuccessfully => 'Password reset successfully!';

  @override
  String get forgetPasswordTitle => 'Password Reset';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get forgetPasswordDescription =>
      'We will send you an email to reset your password.';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get passwordResetEmailSent =>
      'If an account exists with this email, you\'ll receive a password reset link shortly. Please check your inbox.';

  @override
  String get emailVerifiedTitle => 'Email Verified!';

  @override
  String get emailVerifiedDescription =>
      'Your email address has been successfully verified. You can now sign in to your Movix account and enjoy your experience.';

  @override
  String get continueToLogin => 'Continue to Login';

  @override
  String get validationNameRequired => 'Name is required';

  @override
  String get validationNameTooShort => 'Name is too short';

  @override
  String get validationNameStartsWithNumber =>
      'Name cannot start with a number';

  @override
  String get validationEmailRequired => 'Email is required';

  @override
  String get validationInvalidEmail => 'Invalid email';

  @override
  String get validationPasswordRequired => 'Password is required';

  @override
  String get validationPasswordUppercase =>
      'Password must contain an uppercase letter';

  @override
  String get validationPasswordLowercase =>
      'Password must contain a lowercase letter';

  @override
  String get validationPasswordMinLength =>
      'Password must be at least 8 characters';

  @override
  String get validationPasswordNumber => 'Password must contain a number';

  @override
  String get validationPasswordSpecialCharacter =>
      'Password must contain a special character';

  @override
  String get validationConfirmPassword => 'Confirm your password';

  @override
  String get validationPasswordsMismatch => 'Passwords do not match';

  @override
  String get validationCurrentPasswordRequired =>
      'Please enter your current password';

  @override
  String get homeComment =>
      '--------------------Home----------------------------';

  @override
  String get all => 'All';

  @override
  String get actors => 'Actors';

  @override
  String get tvShows => 'TV Shows';

  @override
  String get searchAllHint => 'Search movies, TV shows, actors...';

  @override
  String get searchMoviesHint => 'Search movies...';

  @override
  String get searchTvShowsHint => 'Search TV shows...';

  @override
  String get searchActorsHint => 'Search actors...';

  @override
  String get trendingToday => 'Trending Today';

  @override
  String get trendingThisWeek => 'Trending This Week';

  @override
  String get discover => 'Discover';

  @override
  String get topMovies => 'Top Movies';

  @override
  String get topTvShows => 'Top TV Shows';

  @override
  String get popularMovies => 'Popular Movies';

  @override
  String get popularTvShows => 'Popular TV Shows';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get onTheAir => 'On The Air';

  @override
  String get airingToday => 'Airing Today';

  @override
  String get popularActors => 'Popular Actors';

  @override
  String get nothingHereYet => 'Nothing here yet';

  @override
  String get tryAgain => 'Try again';

  @override
  String get seeMore => 'See More';

  @override
  String get allActors => 'All Actors';

  @override
  String get actresses => 'Actresses';

  @override
  String get maleActors => 'Actors (Male)';

  @override
  String get filter => 'Filter';

  @override
  String get show => 'Show';

  @override
  String get allGenres => 'All Genres';

  @override
  String get sort => 'Sort';

  @override
  String get genres => 'Genres';

  @override
  String get apply => 'Apply';

  @override
  String get sortBy => 'Sort by';

  @override
  String get mostPopular => 'Most popular';

  @override
  String get topRated => 'Top rated';

  @override
  String get newest => 'Newest';

  @override
  String get genre => 'Genre';

  @override
  String selectedGenresCount(int count) {
    return '$count Genres';
  }

  @override
  String searchIn(String title) {
    return 'Search in $title';
  }

  @override
  String get defaultSort => 'Default';

  @override
  String get sortAZ => 'A → Z';

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get loadMore => 'Load more';

  @override
  String get retry => 'Retry';

  @override
  String get failedToLoadMoreItems => 'Failed to load more items';

  @override
  String get exploreVaults => 'Explore Vaults';

  @override
  String itemsCount(String count) {
    return '$count items';
  }

  @override
  String get genericError => 'Error';

  @override
  String get watchTrailer => 'Watch Trailer';

  @override
  String get removeFromWatchlistTitle => 'Remove from watchlist?';

  @override
  String get removeMovieFromWatchlistConfirmation =>
      'Are you sure you want to remove this movie from your watchlist? It will no longer appear in your saved library.';

  @override
  String get remove => 'Remove';

  @override
  String get alreadyWatchedCannotAddToWatchlist =>
      'Already watched, so it can\'t go to the watchlist';

  @override
  String get premiere => 'PREMIERE';

  @override
  String get movieType => 'MOVIE';

  @override
  String get tvType => 'TV';

  @override
  String get noMoviesFound => 'No movies found';

  @override
  String get noTvShowsFound => 'No TV shows found';

  @override
  String get noRecommendationsAvailableYet =>
      'No recommendations available yet.';

  @override
  String get actorProfile => 'Actor Profile';

  @override
  String get age => 'Age';

  @override
  String get ageAtDeath => 'Age at death';

  @override
  String get years => 'Years';

  @override
  String get born => 'Born';

  @override
  String get birthplace => 'Birthplace';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get recommendedForYou => 'Recommended For You';

  @override
  String get networkError =>
      'No internet connection. Please check your network.';

  @override
  String get requestCancelled => 'The request was cancelled.';

  @override
  String get requestTimeout => 'The request took too long. Please try again.';

  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get permissionDenied =>
      'You don\'t have permission to perform this action.';

  @override
  String get requestedItemNotFound => 'The requested item was not found.';

  @override
  String get tooManyRequests => 'Too many requests. Please try again later.';

  @override
  String get serverError =>
      'Something went wrong on the server. Please try again.';

  @override
  String get unexpectedResponseFormat =>
      'The server returned an unexpected response.';

  @override
  String get unexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get calendarComment =>
      '--------------------Calendar----------------------------';

  @override
  String get reminderType => 'Reminder Type';

  @override
  String get movie => 'Movie';

  @override
  String get tvShow => 'TV Show';

  @override
  String get selectMovie => 'Select a movie';

  @override
  String get selectShow => 'Select a show';

  @override
  String get reminderTitle => 'Reminder Title';

  @override
  String get enterTitle => 'Enter a title';

  @override
  String get reminderSchedule => 'Reminder Schedule';

  @override
  String get enterDate => 'Enter a date';

  @override
  String get enterTime => 'Enter a time';

  @override
  String get repeatFrequency => 'Repeat Frequency';

  @override
  String get none => 'None';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get saveReminder => 'Save reminder';

  @override
  String get selectMediaOrEnterTitle =>
      'Please select a movie/show or enter a title';

  @override
  String get pleaseSelectDate => 'Please select a date';

  @override
  String get pleaseSelectTime => 'Please select a time';

  @override
  String get failedToSaveReminder =>
      'Failed to save reminder. Please try again.';

  @override
  String get editReminder => 'Edit Reminder';

  @override
  String get appReminder => 'App Reminder';

  @override
  String get scheduleAlertsDescription =>
      'Schedule alerts for upcoming premieres';

  @override
  String get searchMovies => 'Search movies...';

  @override
  String get searchTvShows => 'Search TV shows...';

  @override
  String get removeReminderTitle => 'Remove Reminder?';

  @override
  String removeReminderConfirmation(String title) {
    return 'Are you sure you want to remove this reminder for \"$title\"?';
  }

  @override
  String get moviePremiere => 'MOVIE PREMIERE';

  @override
  String get tvShowCategory => 'TV SHOW';

  @override
  String get showPremiere => 'SHOW PREMIERE';

  @override
  String get scheduledPremiere => 'Scheduled Premiere';

  @override
  String get customAlert => 'Custom Alert';

  @override
  String get remindersLoadedWithNotificationErrors =>
      'Reminders loaded, but some notifications could not be scheduled.';

  @override
  String get failedToLoadReminders =>
      'Failed to load reminders. Please try again.';

  @override
  String get notificationPermissionNotGranted =>
      'Reminder saved, but notification permission was not granted.';

  @override
  String get notificationUpdateFailed =>
      'Reminder saved, but its notification could not be updated.';

  @override
  String get signInRequired => 'Please sign in to manage reminders.';

  @override
  String remindersScheduled(int count) {
    return '$count Reminders Scheduled';
  }

  @override
  String get calendar => 'Calendar';

  @override
  String get scheduledQueue => 'SCHEDULED QUEUE';

  @override
  String get addReminder => 'Add Reminder';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get noRemindersScheduled => 'No reminders scheduled yet';
}
