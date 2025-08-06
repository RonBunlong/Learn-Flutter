import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

/// A page displayed after a user successfully places an order.
class OrderConfirmationPage extends StatelessWidget {
  final OrderEntity order;
  const OrderConfirmationPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmed!'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.p16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 100),
              AppDimensions.verticalSpaceLarge,
              Text(
                'Thank you for your order!',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              AppDimensions.verticalSpaceMedium,
              Text(
                'Your order #${order.id.substring(0, 8)} has been placed and is being processed.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              AppDimensions.verticalSpaceLarge,
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: Text(l10n.continueShopping),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
