import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class _FinishedCubit extends Cubit<bool> {
  _FinishedCubit() : super(false);

  void finish() => emit(true);
}

class SplashScreen extends StatelessWidget {
  final Widget next;
  final Future<void> Function()? onFinished;

  const SplashScreen({super.key, required this.next, this.onFinished});

  Future<void> _onLoaded(
    BuildContext context,
    LottieComposition composition,
  ) async {
    final finished = context.read<_FinishedCubit>();

    await Future.delayed(composition.duration);

    if (!context.mounted) return;

    await onFinished?.call();

    if (!context.mounted) return;

    finished.finish();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final animationAsset = isDark
        ? 'assets/lottie/splash.json'
        : 'assets/lottie/splash_light.json';

    final backgroundColor = Theme.of(context).colorScheme.surface;

    return BlocProvider(
      create: (_) => _FinishedCubit(),
      child: BlocBuilder<_FinishedCubit, bool>(
        builder: (context, finished) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: finished
                ? next
                : Scaffold(
                    key: const ValueKey('splash'),
                    backgroundColor: backgroundColor,
                    body: SizedBox.expand(
                      child: Lottie.asset(
                        animationAsset,
                        fit: BoxFit.cover,
                        repeat: false,
                        onLoaded: (composition) =>
                            _onLoaded(context, composition),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
