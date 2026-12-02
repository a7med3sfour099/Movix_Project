import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:movixapp/core/constants/app_colors.dart';

// Becomes true when the splash animation ends.
class _FinishedCubit extends Cubit<bool> {
  _FinishedCubit() : super(false);

  void finish() => emit(true);
}

class SplashScreen extends StatelessWidget {
  final Widget next;
  final VoidCallback? onFinished;

  const SplashScreen({super.key, required this.next, this.onFinished});

  void _onLoaded(BuildContext context, LottieComposition composition) {
    final finished = context.read<_FinishedCubit>();
    Future.delayed(composition.duration, () {
      if (!context.mounted) return;
      finished.finish();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          onFinished?.call();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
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
              backgroundColor: AppColors.background,
              body: SizedBox.expand(
                child: Lottie.asset(
                  'assets/lottie/splash.json',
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