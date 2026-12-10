import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Movix'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settingComment.
  ///
  /// In en, this message translates to:
  /// **'--------------------Setting-----------------------------'**
  String get settingComment;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @noEmail.
  ///
  /// In en, this message translates to:
  /// **'No email'**
  String get noEmail;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @preference.
  ///
  /// In en, this message translates to:
  /// **'Preference'**
  String get preference;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseYourLanguage;

  /// No description provided for @selectYourPreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectYourPreferredLanguage;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @logoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutQuestion;

  /// No description provided for @logoutConfirmationDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your MOVIX account? Locally cached favorites will remain safe.'**
  String get logoutConfirmationDescription;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @applicationDescription.
  ///
  /// In en, this message translates to:
  /// **'APPLICATION DESCRIPTION'**
  String get applicationDescription;

  /// No description provided for @applicationDescriptionContent.
  ///
  /// In en, this message translates to:
  /// **'Discover movies and TV shows, explore cast information, and keep track of your favorites and watchlist.'**
  String get applicationDescriptionContent;

  /// No description provided for @teamInformation.
  ///
  /// In en, this message translates to:
  /// **'TEAM INFORMATION'**
  String get teamInformation;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'APP VERSION'**
  String get appVersion;

  /// No description provided for @informationWeCollect.
  ///
  /// In en, this message translates to:
  /// **'1. INFORMATION WE COLLECT'**
  String get informationWeCollect;

  /// No description provided for @informationWeCollectContent.
  ///
  /// In en, this message translates to:
  /// **'MOVIX uses the information needed to provide account and app features. Account authentication is handled through Firebase Authentication. Your profile image, watchlist, favorites, watched history, ratings, and reminders are stored locally on your device using app storage and SQLite. MOVIX does not currently synchronize this library data across devices or to a cloud database. Clearing app data or uninstalling the app may remove locally stored information.'**
  String get informationWeCollectContent;

  /// No description provided for @tmdbApiIntegration.
  ///
  /// In en, this message translates to:
  /// **'2. TMDB API INTEGRATION'**
  String get tmdbApiIntegration;

  /// No description provided for @tmdbApiIntegrationContent.
  ///
  /// In en, this message translates to:
  /// **'Our cinematic catalog is powered by public metadata retrieved through the TMDB (The Movie Database) application programming interface. MOVIX utilizes TMDB public endpoints solely to fetch posters, casting directories, synopses, and release schedules. This product uses the TMDB API but is not certified or endorsed by TMDB. Your queries transmit no personal tracking identifiers to TMDB servers.'**
  String get tmdbApiIntegrationContent;

  /// No description provided for @localOfflineStorage.
  ///
  /// In en, this message translates to:
  /// **'3. LOCAL OFFLINE STORAGE'**
  String get localOfflineStorage;

  /// No description provided for @localOfflineStorageContent.
  ///
  /// In en, this message translates to:
  /// **'MOVIX employs offline-first caching architectures using device-level secure key value stores and SQLite databases. All custom personal ratings, timestamped diary entries, and watch status flags remain locally accessible at full fidelity even when disconnected from the internet. When clearing app data or uninstalling without an active sync, locally held un-synced entries are erased in accordance with standard OS security policies.'**
  String get localOfflineStorageContent;

  /// No description provided for @acceptanceOfTerms.
  ///
  /// In en, this message translates to:
  /// **'1. ACCEPTANCE OF TERMS'**
  String get acceptanceOfTerms;

  /// No description provided for @acceptanceOfTermsContent.
  ///
  /// In en, this message translates to:
  /// **'By using MOVIX, you agree to these terms. MOVIX is designed for individual, non-commercial media cataloging, curation, and personal viewing records. Your library data is stored locally on your device and is not currently synchronized across devices. Some features require an internet connection to retrieve movie and TV show information. If you do not agree to these terms, please stop using the application.'**
  String get acceptanceOfTermsContent;

  /// No description provided for @tmdbDataAndContent.
  ///
  /// In en, this message translates to:
  /// **'2. TMDB DATA & CONTENT'**
  String get tmdbDataAndContent;

  /// No description provided for @tmdbDataAndContentText.
  ///
  /// In en, this message translates to:
  /// **'All cinematic artwork, theatrical posters, 16:9 widescreen backdrops, actor biographies, and foundational filmographic metadata are integrated courtesy of The Movie Database (TMDB) API. This product uses the TMDB API but is not officially endorsed, certified, or maintained directly by TMDB.'**
  String get tmdbDataAndContentText;

  /// No description provided for @limitationOfLiability.
  ///
  /// In en, this message translates to:
  /// **'3. LIMITATION OF LIABILITY & DISCLAIMERS'**
  String get limitationOfLiability;

  /// No description provided for @limitationOfLiabilityContent.
  ///
  /// In en, this message translates to:
  /// **'MOVIX is provided on an \"AS IS\" and \"AS AVAILABLE\" basis. We do not guarantee uninterrupted access to third-party services or databases. MOVIX is not responsible for data loss resulting from clearing app data, uninstalling the application, device failure, or changes made to the local device. Users are responsible for maintaining their own backups when needed.'**
  String get limitationOfLiabilityContent;

  /// No description provided for @profileComment.
  ///
  /// In en, this message translates to:
  /// **'--------------------Profile----------------------------'**
  String get profileComment;

  /// No description provided for @watchedHistory.
  ///
  /// In en, this message translates to:
  /// **'Watched History'**
  String get watchedHistory;

  /// No description provided for @totalWatchedMovies.
  ///
  /// In en, this message translates to:
  /// **'Total Watched Movies'**
  String get totalWatchedMovies;

  /// No description provided for @totalWatchedTvShows.
  ///
  /// In en, this message translates to:
  /// **'Total Watched TV Shows'**
  String get totalWatchedTvShows;

  /// No description provided for @movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get movies;

  /// No description provided for @series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @watchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlist;

  /// No description provided for @moviesInWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Movies in\nWatchlist'**
  String get moviesInWatchlist;

  /// No description provided for @tvShowsInWatchlist.
  ///
  /// In en, this message translates to:
  /// **'TV Shows in Watchlist'**
  String get tvShowsInWatchlist;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @allTimeFavorites.
  ///
  /// In en, this message translates to:
  /// **'All-Time Favorites'**
  String get allTimeFavorites;

  /// No description provided for @favoriteMovies.
  ///
  /// In en, this message translates to:
  /// **'Favorite Movies'**
  String get favoriteMovies;

  /// No description provided for @favoriteTvShows.
  ///
  /// In en, this message translates to:
  /// **'Favorite TV Shows'**
  String get favoriteTvShows;

  /// No description provided for @curated.
  ///
  /// In en, this message translates to:
  /// **'Curated'**
  String get curated;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @authComment.
  ///
  /// In en, this message translates to:
  /// **'--------------------Authentication----------------------------'**
  String get authComment;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login Successful!'**
  String get loginSuccessful;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get continueWithFacebook;

  /// No description provided for @continueWithX.
  ///
  /// In en, this message translates to:
  /// **'Continue with X'**
  String get continueWithX;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @guestExploreMessage.
  ///
  /// In en, this message translates to:
  /// **'Explore MOVIX without creating an account.'**
  String get guestExploreMessage;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Password Confirmation'**
  String get confirmPassword;

  /// No description provided for @passwordMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Password must match'**
  String get passwordMustMatch;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @accountCreatedVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Account created! Please check your email to verify your account.'**
  String get accountCreatedVerifyEmail;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordUppercase.
  ///
  /// In en, this message translates to:
  /// **'At least one uppercase letter'**
  String get passwordUppercase;

  /// No description provided for @passwordLowercase.
  ///
  /// In en, this message translates to:
  /// **'At least one lowercase letter'**
  String get passwordLowercase;

  /// No description provided for @passwordNumberSpecial.
  ///
  /// In en, this message translates to:
  /// **'At least one number and one special character'**
  String get passwordNumberSpecial;

  /// No description provided for @authEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get authEmailAlreadyInUse;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password is too weak.'**
  String get authWeakPassword;

  /// No description provided for @authOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This authentication method is not enabled.'**
  String get authOperationNotAllowed;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email.'**
  String get authUserNotFound;

  /// No description provided for @authInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authInvalidCredential;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authUserDisabled;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get authNetworkError;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authTooManyRequests;

  /// No description provided for @authRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to perform this action.'**
  String get authRequiresRecentLogin;

  /// No description provided for @authCredentialAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This credential is already linked to another account.'**
  String get authCredentialAlreadyInUse;

  /// No description provided for @authEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email before logging in.'**
  String get authEmailNotVerified;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authUnknownError;

  /// No description provided for @authNoCurrentUser.
  ///
  /// In en, this message translates to:
  /// **'No user is currently logged in. Please log in and try again.'**
  String get authNoCurrentUser;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @createNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create New Password'**
  String get createNewPassword;

  /// No description provided for @passwordChangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully!'**
  String get passwordChangedSuccessfully;

  /// No description provided for @passwordResetSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully!'**
  String get passwordResetSuccessfully;

  /// No description provided for @forgetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Reset'**
  String get forgetPasswordTitle;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @forgetPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'We will send you an email to reset your password.'**
  String get forgetPasswordDescription;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists with this email, you\'ll receive a password reset link shortly. Please check your inbox.'**
  String get passwordResetEmailSent;

  /// No description provided for @emailVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Verified!'**
  String get emailVerifiedTitle;

  /// No description provided for @emailVerifiedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your email address has been successfully verified. You can now sign in to your Movix account and enjoy your experience.'**
  String get emailVerifiedDescription;

  /// No description provided for @continueToLogin.
  ///
  /// In en, this message translates to:
  /// **'Continue to Login'**
  String get continueToLogin;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get validationNameTooShort;

  /// No description provided for @validationNameStartsWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Name cannot start with a number'**
  String get validationNameStartsWithNumber;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get validationInvalidEmail;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain an uppercase letter'**
  String get validationPasswordUppercase;

  /// No description provided for @validationPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a lowercase letter'**
  String get validationPasswordLowercase;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validationPasswordMinLength;

  /// No description provided for @validationPasswordNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a number'**
  String get validationPasswordNumber;

  /// No description provided for @validationPasswordSpecialCharacter.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a special character'**
  String get validationPasswordSpecialCharacter;

  /// No description provided for @validationConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get validationConfirmPassword;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsMismatch;

  /// No description provided for @validationCurrentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get validationCurrentPasswordRequired;

  /// No description provided for @homeComment.
  ///
  /// In en, this message translates to:
  /// **'--------------------Home----------------------------'**
  String get homeComment;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @actors.
  ///
  /// In en, this message translates to:
  /// **'Actors'**
  String get actors;

  /// No description provided for @tvShows.
  ///
  /// In en, this message translates to:
  /// **'TV Shows'**
  String get tvShows;

  /// No description provided for @searchAllHint.
  ///
  /// In en, this message translates to:
  /// **'Search movies, TV shows, actors...'**
  String get searchAllHint;

  /// No description provided for @searchMoviesHint.
  ///
  /// In en, this message translates to:
  /// **'Search movies...'**
  String get searchMoviesHint;

  /// No description provided for @searchTvShowsHint.
  ///
  /// In en, this message translates to:
  /// **'Search TV shows...'**
  String get searchTvShowsHint;

  /// No description provided for @searchActorsHint.
  ///
  /// In en, this message translates to:
  /// **'Search actors...'**
  String get searchActorsHint;

  /// No description provided for @trendingToday.
  ///
  /// In en, this message translates to:
  /// **'Trending Today'**
  String get trendingToday;

  /// No description provided for @trendingThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Trending This Week'**
  String get trendingThisWeek;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @topMovies.
  ///
  /// In en, this message translates to:
  /// **'Top Movies'**
  String get topMovies;

  /// No description provided for @topTvShows.
  ///
  /// In en, this message translates to:
  /// **'Top TV Shows'**
  String get topTvShows;

  /// No description provided for @popularMovies.
  ///
  /// In en, this message translates to:
  /// **'Popular Movies'**
  String get popularMovies;

  /// No description provided for @popularTvShows.
  ///
  /// In en, this message translates to:
  /// **'Popular TV Shows'**
  String get popularTvShows;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get nowPlaying;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @onTheAir.
  ///
  /// In en, this message translates to:
  /// **'On The Air'**
  String get onTheAir;

  /// No description provided for @airingToday.
  ///
  /// In en, this message translates to:
  /// **'Airing Today'**
  String get airingToday;

  /// No description provided for @popularActors.
  ///
  /// In en, this message translates to:
  /// **'Popular Actors'**
  String get popularActors;

  /// No description provided for @nothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHereYet;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get seeMore;

  /// No description provided for @allActors.
  ///
  /// In en, this message translates to:
  /// **'All Actors'**
  String get allActors;

  /// No description provided for @actresses.
  ///
  /// In en, this message translates to:
  /// **'Actresses'**
  String get actresses;

  /// No description provided for @maleActors.
  ///
  /// In en, this message translates to:
  /// **'Actors (Male)'**
  String get maleActors;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @allGenres.
  ///
  /// In en, this message translates to:
  /// **'All Genres'**
  String get allGenres;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get mostPopular;

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get topRated;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// No description provided for @genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @selectedGenresCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Genres'**
  String selectedGenresCount(int count);

  /// No description provided for @searchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {title}'**
  String searchIn(String title);

  /// No description provided for @defaultSort.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultSort;

  /// No description provided for @sortAZ.
  ///
  /// In en, this message translates to:
  /// **'A → Z'**
  String get sortAZ;

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsFor(String query);

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @failedToLoadMoreItems.
  ///
  /// In en, this message translates to:
  /// **'Failed to load more items'**
  String get failedToLoadMoreItems;

  /// No description provided for @exploreVaults.
  ///
  /// In en, this message translates to:
  /// **'Explore Vaults'**
  String get exploreVaults;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(String count);

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get genericError;

  /// No description provided for @watchTrailer.
  ///
  /// In en, this message translates to:
  /// **'Watch Trailer'**
  String get watchTrailer;

  /// No description provided for @removeFromWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from watchlist?'**
  String get removeFromWatchlistTitle;

  /// No description provided for @removeMovieFromWatchlistConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this movie from your watchlist? It will no longer appear in your saved library.'**
  String get removeMovieFromWatchlistConfirmation;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @alreadyWatchedCannotAddToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Already watched, so it can\'t go to the watchlist'**
  String get alreadyWatchedCannotAddToWatchlist;

  /// No description provided for @premiere.
  ///
  /// In en, this message translates to:
  /// **'PREMIERE'**
  String get premiere;

  /// No description provided for @movieType.
  ///
  /// In en, this message translates to:
  /// **'MOVIE'**
  String get movieType;

  /// No description provided for @tvType.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get tvType;

  /// No description provided for @noMoviesFound.
  ///
  /// In en, this message translates to:
  /// **'No movies found'**
  String get noMoviesFound;

  /// No description provided for @noTvShowsFound.
  ///
  /// In en, this message translates to:
  /// **'No TV shows found'**
  String get noTvShowsFound;

  /// No description provided for @noRecommendationsAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'No recommendations available yet.'**
  String get noRecommendationsAvailableYet;

  /// No description provided for @actorProfile.
  ///
  /// In en, this message translates to:
  /// **'Actor Profile'**
  String get actorProfile;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @ageAtDeath.
  ///
  /// In en, this message translates to:
  /// **'Age at death'**
  String get ageAtDeath;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @born.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get born;

  /// No description provided for @birthplace.
  ///
  /// In en, this message translates to:
  /// **'Birthplace'**
  String get birthplace;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended For You'**
  String get recommendedForYou;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network.'**
  String get networkError;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get requestCancelled;

  /// No description provided for @requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get requestTimeout;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to perform this action.'**
  String get permissionDenied;

  /// No description provided for @requestedItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get requestedItemNotFound;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get tooManyRequests;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again.'**
  String get serverError;

  /// No description provided for @unexpectedResponseFormat.
  ///
  /// In en, this message translates to:
  /// **'The server returned an unexpected response.'**
  String get unexpectedResponseFormat;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedError;

  /// No description provided for @calendarComment.
  ///
  /// In en, this message translates to:
  /// **'--------------------Calendar----------------------------'**
  String get calendarComment;

  /// No description provided for @reminderType.
  ///
  /// In en, this message translates to:
  /// **'Reminder Type'**
  String get reminderType;

  /// No description provided for @movie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get movie;

  /// No description provided for @tvShow.
  ///
  /// In en, this message translates to:
  /// **'TV Show'**
  String get tvShow;

  /// No description provided for @selectMovie.
  ///
  /// In en, this message translates to:
  /// **'Select a movie'**
  String get selectMovie;

  /// No description provided for @selectShow.
  ///
  /// In en, this message translates to:
  /// **'Select a show'**
  String get selectShow;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder Title'**
  String get reminderTitle;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get enterTitle;

  /// No description provided for @reminderSchedule.
  ///
  /// In en, this message translates to:
  /// **'Reminder Schedule'**
  String get reminderSchedule;

  /// No description provided for @enterDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a date'**
  String get enterDate;

  /// No description provided for @enterTime.
  ///
  /// In en, this message translates to:
  /// **'Enter a time'**
  String get enterTime;

  /// No description provided for @repeatFrequency.
  ///
  /// In en, this message translates to:
  /// **'Repeat Frequency'**
  String get repeatFrequency;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @saveReminder.
  ///
  /// In en, this message translates to:
  /// **'Save reminder'**
  String get saveReminder;

  /// No description provided for @selectMediaOrEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Please select a movie/show or enter a title'**
  String get selectMediaOrEnterTitle;

  /// No description provided for @pleaseSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get pleaseSelectDate;

  /// No description provided for @pleaseSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Please select a time'**
  String get pleaseSelectTime;

  /// No description provided for @failedToSaveReminder.
  ///
  /// In en, this message translates to:
  /// **'Failed to save reminder. Please try again.'**
  String get failedToSaveReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit Reminder'**
  String get editReminder;

  /// No description provided for @appReminder.
  ///
  /// In en, this message translates to:
  /// **'App Reminder'**
  String get appReminder;

  /// No description provided for @scheduleAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Schedule alerts for upcoming premieres'**
  String get scheduleAlertsDescription;

  /// No description provided for @searchMovies.
  ///
  /// In en, this message translates to:
  /// **'Search movies...'**
  String get searchMovies;

  /// No description provided for @searchTvShows.
  ///
  /// In en, this message translates to:
  /// **'Search TV shows...'**
  String get searchTvShows;

  /// No description provided for @removeReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Reminder?'**
  String get removeReminderTitle;

  /// No description provided for @removeReminderConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this reminder for \"{title}\"?'**
  String removeReminderConfirmation(String title);

  /// No description provided for @moviePremiere.
  ///
  /// In en, this message translates to:
  /// **'MOVIE PREMIERE'**
  String get moviePremiere;

  /// No description provided for @tvShowCategory.
  ///
  /// In en, this message translates to:
  /// **'TV SHOW'**
  String get tvShowCategory;

  /// No description provided for @showPremiere.
  ///
  /// In en, this message translates to:
  /// **'SHOW PREMIERE'**
  String get showPremiere;

  /// No description provided for @scheduledPremiere.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Premiere'**
  String get scheduledPremiere;

  /// No description provided for @customAlert.
  ///
  /// In en, this message translates to:
  /// **'Custom Alert'**
  String get customAlert;

  /// No description provided for @remindersLoadedWithNotificationErrors.
  ///
  /// In en, this message translates to:
  /// **'Reminders loaded, but some notifications could not be scheduled.'**
  String get remindersLoadedWithNotificationErrors;

  /// No description provided for @failedToLoadReminders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reminders. Please try again.'**
  String get failedToLoadReminders;

  /// No description provided for @notificationPermissionNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved, but notification permission was not granted.'**
  String get notificationPermissionNotGranted;

  /// No description provided for @notificationUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved, but its notification could not be updated.'**
  String get notificationUpdateFailed;

  /// No description provided for @signInRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to manage reminders.'**
  String get signInRequired;

  /// No description provided for @remindersScheduled.
  ///
  /// In en, this message translates to:
  /// **'{count} Reminders Scheduled'**
  String remindersScheduled(int count);

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @scheduledQueue.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULED QUEUE'**
  String get scheduledQueue;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add Reminder'**
  String get addReminder;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @noRemindersScheduled.
  ///
  /// In en, this message translates to:
  /// **'No reminders scheduled yet'**
  String get noRemindersScheduled;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
