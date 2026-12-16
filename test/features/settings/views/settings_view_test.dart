import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/core/theme/app_theme_cubit.dart';
import 'package:movixapp/features/settings/views/settings_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class FakeFirebasePlatform extends FirebasePlatform {
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) =>
      FakeFirebaseAppPlatform();

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async => FakeFirebaseAppPlatform();

  @override
  List<FirebaseAppPlatform> get apps => [FakeFirebaseAppPlatform()];
}

class FakeFirebaseAppPlatform extends FirebaseAppPlatform {
  FakeFirebaseAppPlatform()
    : super(
        defaultFirebaseAppName,
        const FirebaseOptions(
          apiKey: 'test',
          appId: 'test',
          messagingSenderId: 'test',
          projectId: 'test',
        ),
      );
}

class FakeAndroidNotificationsPlugin
    extends AndroidFlutterLocalNotificationsPlugin {
  @override
  Future<bool> initialize({
    required AndroidInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    return true;
  }

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    return const NotificationAppLaunchDetails(false);
  }

  @override
  Future<bool?> areNotificationsEnabled() async => true;
}

const timezoneChannel = MethodChannel('flutter_timezone');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFirebaseAuth mockFirebaseAuth;
  late AuthService originalAuthService;

  setUpAll(() async {
    FirebasePlatform.instance = FakeFirebasePlatform();
    await Firebase.initializeApp();

    FlutterLocalNotificationsPlatform.instance =
        FakeAndroidNotificationsPlugin();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/firebase_auth'),
          (call) async => null,
        );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          timezoneChannel,
          (call) async => {'identifier': 'UTC', 'name': 'UTC'},
        );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    mockFirebaseAuth = MockFirebaseAuth();
    originalAuthService = authService.value;

    when(() => mockFirebaseAuth.currentUser).thenReturn(null);

    authService.value = AuthService(firebaseAuth: mockFirebaseAuth);
  });

  tearDown(() {
    authService.value = originalAuthService;
  });

  late ThemeCubit themeCubit;

  Future<void> pumpSettingsView(WidgetTester tester) async {
    themeCubit = ThemeCubit(ThemeMode.dark);
    final localeCubit = await LocaleCubit.create();

    addTearDown(themeCubit.close);
    addTearDown(localeCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<LocaleCubit>.value(value: localeCubit),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsView(),
        ),
      ),
    );

    await tester.pump();
  }

  group('SettingsView', () {
    testWidgets('should display settings sections and main tiles', (
      tester,
    ) async {
      await pumpSettingsView(tester);

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Preference'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
    });

    testWidgets('should toggle dark mode', (tester) async {
      await pumpSettingsView(tester);

      expect(themeCubit.state, ThemeMode.dark);

      await tester.ensureVisible(find.text('Dark Mode'));
      await tester.tap(find.text('Dark Mode'));
      await tester.pumpAndSettle();

      expect(themeCubit.state, ThemeMode.light);
    });

    testWidgets('should open language dialog', (tester) async {
      await pumpSettingsView(tester);

      await tester.ensureVisible(find.text('Language'));
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('should open logout dialog', (tester) async {
      await pumpSettingsView(tester);

      // Locate the logout button by its button type.
      final logoutButton = find.byType(OutlinedButton);

      expect(logoutButton, findsWidgets);

      await tester.ensureVisible(logoutButton.last);
      await tester.tap(logoutButton.last);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
    });
  });
}
