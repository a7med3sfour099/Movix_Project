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
