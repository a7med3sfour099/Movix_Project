import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final Widget next;
  final VoidCallback? onFinished;

  const SplashScreen({super.key, required this.next, this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _finished = false;

  void _onLoaded(LottieComposition composition) {
    Future.delayed(composition.duration, () {
      if (!mounted) return;
      setState(() => _finished = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onFinished?.call();
      }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _finished
          ? widget.next
          : Scaffold(
        key: const ValueKey('splash'),
        backgroundColor: AppColors.background,
        body: SizedBox.expand(
          child: Lottie.asset(
            'assets/lottie/splash.json',
            fit: BoxFit.cover,
            repeat: false,
            onLoaded: _onLoaded,
          ),
        ),
      ),
    );
  }
}