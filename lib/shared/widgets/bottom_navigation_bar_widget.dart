import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/colors.dart';

/// A custom bottom navigation bar for the main app layout.
/// This is a placeholder and will be fully implemented later.
class CustomBottomNavigationBar extends StatelessWidget {
  const CustomBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    // This is a basic implementation. It will be updated to handle state
    // and navigation when connected to the main app structure.
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed, // Shows all labels
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.grey,
      currentIndex: 0, // This will be managed by a BLoC or StateProvider
      onTap: (index) {
        // Navigation logic will go here
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home', // Will be replaced with AppLocalizations
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.message_outlined),
          activeIcon: Icon(Icons.message),
          label: 'Message',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          activeIcon: Icon(Icons.favorite),
          label: 'Favorite',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_outlined),
          activeIcon: Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
