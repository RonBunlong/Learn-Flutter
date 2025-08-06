import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_detail_bloc.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/error_display_widget.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class OrderDetailPage extends StatelessWidget {
  final String orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return const Scaffold(
        body: ErrorDisplayWidget(message: 'Please log in to view order details.'),
      );
    }
    final userId = authState.user.id;

    return BlocProvider(
      create: (context) => sl<OrderDetailBloc>()
        ..add(FetchOrderDetail(orderId: orderId, userId: userId)),
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderedDetails),
        backgroundColor: theme.colorScheme.surface,
        elevation: 1,
      ),
      body: BlocBuilder<OrderDetailBloc, OrderDetailState>(
        builder: (context, state) {
          if (state is OrderDetailLoading || state is OrderDetailInitial) {
            return const LoadingIndicator();
          }
          if (state is OrderDetailError) {
            return ErrorDisplayWidget(message: state.message);
          }
          if (state is OrderDetailLoaded) {
            return _buildOrderDetailContent(context, state.order, l10n, theme);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOrderDetailContent(
      BuildContext context, OrderEntity order, AppLocalizations l10n, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.p8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Order Info Card ---
          _buildInfoCard(
            context: context,
            title: l10n.orderedInformation,
            children: [
              _buildInfoRow(l10n.orderId, '#${order.id.substring(0, 8)}'),
              _buildInfoRow(l10n.orderDate, DateFormat.yMMMd().format(order.createdAt)),
              _buildInfoRow(l10n.orderStatus, order.status,
                  valueColor: _getStatusColor(context, order.status)),
            ],
          ),
          AppDimensions.verticalSpaceLarge,

          // --- Items Section ---
          Text(l10n.items, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          AppDimensions.verticalSpaceSmall,
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.r12)),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.p8),
              child: Column(
                children: order.items.map((item) => _OrderItemTile(item: item)).toList(),
              ),
            ),
          ),
          AppDimensions.verticalSpaceLarge,

          // --- Shipping Address Card ---
          _buildInfoCard(
            context: context,
            title: l10n.shippingAddress,
            children: [
              Text(order.shippingAddress.fullName, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              AppDimensions.verticalSpaceSmall,
              Text(order.shippingAddress.addressLine1, style: theme.textTheme.bodyMedium),
              if (order.shippingAddress.addressLine2 != null && order.shippingAddress.addressLine2!.isNotEmpty)
                Text(order.shippingAddress.addressLine2!, style: theme.textTheme.bodyMedium),
              Text(
                '${order.shippingAddress.city}, ${order.shippingAddress.state} ${order.shippingAddress.postalCode}',
                style: theme.textTheme.bodyMedium,
              ),
              Text(order.shippingAddress.country, style: theme.textTheme.bodyMedium),
            ],
          ),
          AppDimensions.verticalSpaceLarge,

          // --- Order Summary Card ---
          _buildInfoCard(
            context: context,
            title: l10n.orderSummary,
            children: [
              _buildInfoRow(l10n.subtotal, '\$${order.subtotal.toStringAsFixed(2)}'),
              _buildInfoRow(l10n.shippingCost, '\$${order.shippingCost.toStringAsFixed(2)}'),
              const Divider(height: AppDimensions.p24),
              _buildInfoRow(l10n.total, '\$${order.total.toStringAsFixed(2)}', isTotal: true),
            ],
          ),
        ],
      ),
    );
  }

  // Helper widget to create styled info cards
  Widget _buildInfoCard({required BuildContext context, required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.r12)),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.p8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(height: AppDimensions.p24),
            ...children,
          ],
        ),
      ),
    );
  }

  // Helper widget for a row in an info card
  Widget _buildInfoRow(String label, String value, {Color? valueColor, bool isTotal = false}) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final textStyle = isTotal 
            ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold) 
            : theme.textTheme.bodyLarge;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.p4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: textStyle),
              Text(value, style: textStyle?.copyWith(color: valueColor)),
            ],
          ),
        );
      }
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'processing': return Colors.orange.shade700;
      case 'shipped': return Colors.blue.shade700;
      case 'delivered': return Colors.green.shade700;
      case 'cancelled': return Theme.of(context).colorScheme.error;
      default: return Theme.of(context).colorScheme.onSurface;
    }
  }
}

/// A helper widget to display a single item within the order details.
class _OrderItemTile extends StatelessWidget {
  final CartItemEntity item;
  const _OrderItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // --- FIX: Build the variant text more robustly ---
    final variantParts = [
      item.selectedVariant?['color'],
      item.selectedVariant?['size']
    ].where((s) => s != null && s.isNotEmpty).toList();
    final variantText = variantParts.join(', ');
    
    // --- FIX: Use the 'price' getter from the entity for accuracy ---
    final itemPrice = item.price;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.p8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.r8),
            child: CachedNetworkImage(
              imageUrl: item.selectedVariant?['imageUrl'] ?? item.product.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          AppDimensions.horizontalSpaceMedium,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name, style: theme.textTheme.titleMedium),
                // --- FIX: Display the variant text if it exists ---
                if (variantText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      variantText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                Text('Qty: ${item.quantity}', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          AppDimensions.horizontalSpaceMedium,
          Text(
            '\$${(itemPrice * item.quantity).toStringAsFixed(2)}',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
