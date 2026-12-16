import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:movixapp/core/services/auth_service.dart';

import 'package:responsive_sizer/responsive_sizer.dart';

import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/env_config.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/core/network/internet_cubit.dart';

import 'package:movixapp/core/routes/app_routes.dart';
import 'package:movixapp/core/routes/nav_key.dart';

import 'package:movixapp/core/services/app_link_service.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/core/services/notification_service.dart';

import 'package:movixapp/core/theme/app_theme.dart';
import 'package:movixapp/core/theme/app_theme_cubit.dart';

import 'package:movixapp/core/localization/locale_cubit.dart';

import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/views/login_view.dart';

import 'package:movixapp/features/home/cubit/home_tab_cubit.dart';
import 'package:movixapp/features/home/screens/home_screen.dart';

import 'package:movixapp/features/onboarding/data/onboarding_prefs.dart';
import 'package:movixapp/features/onboarding/screens/onboarding_screen.dart';

import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';

import 'package:movixapp/features/Errors/offline_error_view.dart';
import 'package:movixapp/features/splash/screens/splash_screen.dart';

import 'package:movixapp/firebase_options.dart';
import 'package:movixapp/l10n/app_localizations.dart';

final AppLinkService appLinkService = AppLinkService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authStateChangesStream = FirebaseAuth.instance.userChanges();

  await NotificationService.instance.initialize();

  await appLinkService.init(
    onPasswordResetLink: AppNavigationService.instance.handlePasswordResetLink,
    onEmailVerificationLink:
        AppNavigationService.instance.handleEmailVerificationLink,
  );

  await EnvConfig.init();

  // Load saved language
  final localeCubit = await LocaleCubit.create();

  // Initialize TMDB language
  TmdbConfig.updateLanguage(localeCubit.state.languageCode);

  // Load genres using the selected language
  GenresService.instance.ensureLoaded(
    languageCode: localeCubit.state.languageCode,
  );

  // Initialize saved theme
  final themeCubit = await ThemeCubit.create();

  const resetOnboarding = bool.fromEnvironment('RESET_ONBOARDING');

  if (resetOnboarding) {
    await OnboardingPrefs.reset();
  }

  final onboardingSeen = await OnboardingPrefs.isSeen();

  runApp(
    MyApp(
      onboardingSeen: onboardingSeen,
      authStateChangesStream: authStateChangesStream,
      localeCubit: localeCubit,
      themeCubit: themeCubit,
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool onboardingSeen;
  final Stream<User?> authStateChangesStream;
  final LocaleCubit localeCubit;
  final ThemeCubit themeCubit;

  const MyApp({
    super.key,
    required this.onboardingSeen,
    required this.authStateChangesStream,
    required this.localeCubit,
    required this.themeCubit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => localeCubit),
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => ProfileCubit()),
        BlocProvider(create: (context) => HomeTabCubit()),
        BlocProvider(create: (context) => BottomBarCubit()),
        BlocProvider(create: (context) => LibraryCubit()),
        BlocProvider(create: (context) => InternetCubit()),
        BlocProvider(create: (context) => themeCubit),

        BlocProvider(
          create: (context) {
            final library = context.read<LibraryCubit>().state;

            return RecommendationCubit()..loadRecommendations(
              favorites: library.favorites,
              watchlist: library.watchlist,
              history: library.history,
            );
          },
        ),
      ],

      // Listen for language changes
      child: BlocListener<LocaleCubit, Locale>(
        listener: (context, locale) {
          TmdbConfig.updateLanguage(locale.languageCode);

          GenresService.instance.ensureLoaded(
            languageCode: locale.languageCode,
          );
        },

        child: ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,

                  navigatorKey: NavKey.navigatorKey,

                  // Localization
                  locale: locale,

                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],

                  supportedLocales: AppLocalizations.supportedLocales,

                  // Light and Dark Themes
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: context.watch<ThemeCubit>().state,

                  builder: (context, child) {
                    return BlocBuilder<InternetCubit, InternetState>(
                      builder: (context, state) {
                        return Stack(
                          children: [
                            child ?? const SizedBox.shrink(),

                            if (!state.isConnected && state.showOfflineScreen)
                              const Positioned.fill(child: OfflineErrorView()),
                          ],
                        );
                      },
                    );
                  },

                  // App Navigation
                  home: SplashScreen(
                    onFinished: () async {
                      final navigation = AppNavigationService.instance;

                      if (navigation.hasPendingEmailVerificationLink) {
                        await navigation.handlePendingEmailVerificationLink();
                      } else if (navigation.hasPendingPasswordResetLink) {
                        await navigation.handlePendingPasswordResetLink();
                      } else {
                        navigation.handlePendingNotificationNavigation();
                      }
                    },

                    next: StreamBuilder<User?>(
                      stream: authStateChangesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Scaffold(
                            body: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final user = snapshot.data;

                        if (user == null) {
                          return onboardingSeen
                              ? const LoginView()
                              : const OnboardingScreen();
                        }

                        return FutureBuilder<bool>(
                          key: ValueKey(user.uid),
                          future: authService.value.canAccessApp(user),
                          builder: (context, accessSnapshot) {
                            if (accessSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Scaffold(
                                body: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (accessSnapshot.data == true) {
                              return const HomeScreen();
                            }

                            return onboardingSeen
                                ? const LoginView()
                                : const OnboardingScreen();
                          },
                        );
                      },
                    ),
                  ),

                  routes: AppRoutes.routes,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
