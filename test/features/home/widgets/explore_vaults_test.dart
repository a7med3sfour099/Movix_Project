import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/cubit/count_cubit.dart';
import 'package:movixapp/features/home/cubit/count_state.dart';
import 'package:movixapp/features/home/widgets/explore_skeleton.dart';
import 'package:movixapp/features/home/widgets/explore_vaults.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class TestCountsCubit extends CountsCubit {
  TestCountsCubit();

  void setState(CountsState state) => emit(state);
}

void main() {
  late TestCountsCubit cubit;
  late AppLocalizations l10n;
  Widget createWidget() {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          l10n = AppLocalizations.of(context)!;

          return Scaffold(
            body: BlocProvider<CountsCubit>.value(
              value: cubit,
              child: const ExploreVaults(),
            ),
          );
        },
      ),
    );
  }

  setUp(() {
    cubit = TestCountsCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  group('ExploreVaults', () {
    testWidgets('displays title and all three vaults', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text(l10n.exploreVaults), findsOneWidget);
      expect(find.text(l10n.movies), findsOneWidget);
      expect(find.text(l10n.tvShows), findsOneWidget);
      expect(find.text(l10n.actors), findsOneWidget);
    });

    testWidgets('displays three skeletons in initial state', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(ExploreSkeleton), findsNWidgets(3));
    });

    testWidgets('displays three skeletons in loading state', (tester) async {
      await tester.pumpWidget(createWidget());

      cubit.setState(CountsLoading());
      await tester.pump();

      expect(find.byType(ExploreSkeleton), findsNWidgets(3));
    });

    testWidgets('displays formatted counts when loaded', (tester) async {
      await tester.pumpWidget(createWidget());

      cubit.setState(
        const CountsLoaded(movies: 1234, tvShows: 85, actors: 10000),
      );
      await tester.pump();

      expect(find.text('1,200+ items'), findsOneWidget);
      expect(find.text('85 items'), findsOneWidget);
      expect(find.text('10,000+ items'), findsOneWidget);
      expect(find.byType(ExploreSkeleton), findsNothing);
    });

    testWidgets('displays error for all vaults on failure', (tester) async {
      await tester.pumpWidget(createWidget());

      cubit.setState(const CountsFailure(NetworkException()));
      await tester.pump();

      expect(find.text('Error'), findsNWidgets(3));
      expect(find.byType(ExploreSkeleton), findsNothing);
    });
  });
}
