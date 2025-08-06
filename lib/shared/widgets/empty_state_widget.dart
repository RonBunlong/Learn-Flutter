import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/dimensions.dart';

/// A standardized widget for displaying an empty state (e.g., no search results, empty cart).
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.p16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.grey, size: 80),
            AppDimensions.verticalSpaceMedium,
            Text(
              message,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
