import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class TestInternetCubit extends Cubit<InternetState>
    with WidgetsBindingObserver
    implements InternetCubit {
  TestInternetCubit([super.state = const InternetState()]);
  @override
  void dismissOfflineScreen() {}
  @override
  Future<void> checkConnection() async {}
}

void main() {
  Widget createWidget({
    required String title,
    bool loading = false,
    AppException? error,
    VoidCallback? onRetry,
    Widget? body,
    Widget? loadingBody,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetCubit>(create: (_) => TestInternetCubit()),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DetailsScaffold(
          title: title,
          loading: loading,
          error: error,
          onRetry: onRetry,
          body: body,
          loadingBody: loadingBody,
        ),
      ),
    );
  }

  group('DetailsScaffold', () {
    testWidgets('renders title and body content', (tester) async {
      await tester.pumpWidget(
        createWidget(title: 'Movie Details', body: const Text('Body Content')),
      );

      expect(find.text('Movie Details'), findsOneWidget);
      expect(find.text('Body Content'), findsOneWidget);
    });

    testWidgets('renders loading state when loading is true', (tester) async {
      await tester.pumpWidget(
        createWidget(title: 'Movie Details', loading: true),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders custom loading body when provided', (tester) async {
      await tester.pumpWidget(
        createWidget(
          title: 'Movie Details',
          loading: true,
          loadingBody: const Text('Custom Loader'),
        ),
      );

      expect(find.text('Custom Loader'), findsOneWidget);
    });

    testWidgets(
      'renders error message and retry button when error is provided',
      (tester) async {
        bool retried = false;
        await tester.pumpWidget(
          createWidget(
            title: 'Movie Details',
            error: const UnknownException(),
            onRetry: () => retried = true,
          ),
        );

        final context = tester.element(find.byType(DetailsScaffold));
        final l10n = AppLocalizations.of(context)!;

        expect(
          find.text(
            AppExceptionLocalizer.getMessage(l10n, const UnknownException()),
          ),
          findsOneWidget,
        );

        expect(find.text(l10n.tryAgain), findsOneWidget);

        await tester.tap(find.text('Try again'));
        await tester.pump();

        expect(retried, isTrue);
      },
    );
  });
}
