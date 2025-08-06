import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(curve);

    _controller.forward();
    _handleSplashLogic(); // Start onboarding/login logic
  }

  Future<void> _handleSplashLogic() async {
  await Future.delayed(const Duration(milliseconds: 3000));

  if (!mounted) return; // <- prevent crash if disposed during delay

  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('seen_onboarding') ?? false;

  if (!hasSeenOnboarding) {
    await prefs.setBool('seen_onboarding', true);
    if (mounted) context.go('/onboarding');
  } else {
    if (mounted) context.go('/login');
  }
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                size: 100,
                color: AppColors.white,
              ),
              AppDimensions.verticalSpaceLarge,
              const Text(
                'VibeBuy',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black26,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),
              AppDimensions.verticalSpaceMassive,
              const LoadingIndicator(), // Your custom loading widget
            ],
          ),
        ),
      ),
    );
  }
}
