import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_event.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      // Use a background color from the theme for consistency
      backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
      appBar: AppBar(
        title: Text(l10n.profile),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            final user = state.user;
            return SingleChildScrollView(
              child: Column(
                children: [
                  // --- User Info Header Section ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimensions.p8),
                    color: theme.colorScheme.surface,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          backgroundImage: user.photoUrl != null
                              ? CachedNetworkImageProvider(user.photoUrl!)
                              : null,
                          child: user.photoUrl == null
                              ? Icon(Icons.person,
                                  size: 50,
                                  color: theme.colorScheme.onSecondaryContainer)
                              : null,
                        ),
                        AppDimensions.verticalSpaceMedium,
                        Text(
                          user.username,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        AppDimensions.verticalSpaceSmall,
                        Text(
                          user.email,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppDimensions.verticalSpaceLarge,

                  // --- Menu Options Section ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
                    child: Material(
                      elevation: 1,
                      borderRadius: BorderRadius.circular(AppDimensions.r12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppDimensions.r12),
                        ),
                        child: Column(
                          children: [
                            _ProfileMenuItem(
                              icon: Icons.person_outline,
                              title: l10n.editProfile, // Replace with l10n key
                               onTap: () => context.push(AppRoutes.editProfile, extra: user),
                            ),
                            _ProfileMenuItem(
                              icon: Icons.receipt_long_outlined,
                              title: l10n.myOrders, // Replace with l10n key
                              onTap: () => context.push(AppRoutes.orderHistory),
                            ),
                            _ProfileMenuItem(
                              icon: Icons.location_on_outlined,
                              title: l10n.myAddresses, // Replace with l10n key
                              onTap: () => context.push(AppRoutes.shippingAddress),
                            ),
                            _ProfileMenuItem(
                              icon: Icons.settings_outlined,
                              title: l10n.settings, // Replace with l10n key
                              onTap: () => context.push(AppRoutes.settings),
                              hasBorder: false, // No border for the last item
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppDimensions.verticalSpaceLarge,

                  // --- Sign Out Section ---
                   Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
                    child: Material(
                      elevation: 1,
                      borderRadius: BorderRadius.circular(AppDimensions.r12),
                      child: Container(
                         decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppDimensions.r12),
                        ),
                        child: _ProfileMenuItem(
                          icon: Icons.logout,
                          title: l10n.signOut, // Replace with l10n key
                          isDestructive: true,
                          hasBorder: false,
                          onTap: () {
                            context.read<AuthBloc>().add(SignOutRequested());
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          // Show a loading indicator or a login prompt if not authenticated
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

/// A helper widget to create consistent menu items on the profile page.
class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool hasBorder;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
    this.hasBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDestructive
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p16, vertical: AppDimensions.p12),
        decoration: BoxDecoration(
          border: hasBorder ? Border(
            bottom: BorderSide(color: theme.dividerColor, width: 0.5)
          ) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            AppDimensions.horizontalSpaceMedium,
            Expanded(child: Text(title, style: theme.textTheme.bodyLarge?.copyWith(color: color))),
            if (!isDestructive)
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
