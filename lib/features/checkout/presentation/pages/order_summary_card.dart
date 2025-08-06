import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

/// A card that displays the order summary (subtotal, shipping, total).
class OrderSummaryCard extends StatelessWidget {
  final CheckoutInProgress state;
  const OrderSummaryCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.p16),
        child: Column(
          children: [
            _buildSummaryRow(
              context: context,
              label: l10n.subtotal,
              amount: state.subtotal,
            ),
            AppDimensions.verticalSpaceMedium,
            _buildSummaryRow(
              context: context,
              label: l10n.shippingOptions, // Using this string as placeholder
              amount: state.shippingCost,
            ),
            const Divider(height: AppDimensions.p32),
            _buildSummaryRow(
              context: context,
              label: l10n.total,
              amount: state.total,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required BuildContext context,
    required String label,
    required double amount,
    bool isTotal = false,
  }) {
    final textStyle = isTotal
        ? Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
        
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textStyle),
        Text('\$${amount.toStringAsFixed(2)}', style: textStyle),
      ],
    );
  }
}
