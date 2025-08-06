import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/dimensions.dart';

/// A reusable button for social media authentication (e.g., Google, Facebook).
class SocialAuthButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback onPressed;

  const SocialAuthButton({
    super.key,
    required this.assetPath,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Image.asset(
        assetPath,
        height: AppDimensions.p48,
        width: AppDimensions.p48,
      ),
    );
  }
}
