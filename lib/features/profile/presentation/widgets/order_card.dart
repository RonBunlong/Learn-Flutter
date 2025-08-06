import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

class OrderCard extends StatelessWidget {
  final OrderEntity order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstItem = order.items.isNotEmpty ? order.items.first : null;

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.r12),
      ),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('${AppRoutes.orderDetail}/${order.id}'),
        borderRadius: BorderRadius.circular(AppDimensions.r12),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.p12),
          child: Column(
            children: [
              // Top row with Order ID and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${order.id.substring(0, 8)}',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  _StatusChip(status: order.status),
                ],
              ),
              const Divider(height: AppDimensions.p24),
              // Main content with image and details
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  if (firstItem != null)
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimensions.r8),
                        child: CachedNetworkImage(
                          imageUrl: firstItem.product.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey.shade200,
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                  if (firstItem != null) AppDimensions.horizontalSpaceMedium,
                  // Order Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Placed on: ${DateFormat.yMMMd().format(order.createdAt)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        AppDimensions.verticalSpaceSmall,
                        Text(
                          '${order.items.length} Items',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                         AppDimensions.verticalSpaceSmall,
                        Text(
                          'Total: \$${order.total.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // View Details Button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    context.push('${AppRoutes.orderDetail}/${order.id}');
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Details'),
                      Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A helper widget to display the order status in a styled chip.
class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color backgroundColor;
    final Color foregroundColor;

    switch (status.toLowerCase()) {
      case 'processing':
        backgroundColor = Colors.orange.shade100;
        foregroundColor = Colors.orange.shade800;
        break;
      case 'shipped':
        backgroundColor = Colors.blue.shade100;
        foregroundColor = Colors.blue.shade800;
        break;
      case 'delivered':
        backgroundColor = Colors.green.shade100;
        foregroundColor = Colors.green.shade800;
        break;
      case 'cancelled':
        backgroundColor = theme.colorScheme.errorContainer;
        foregroundColor = theme.colorScheme.onErrorContainer;
        break;
      default:
        backgroundColor = Colors.grey.shade200;
        foregroundColor = Colors.grey.shade800;
    }

    return Chip(
      label: Text(
        status,
        style: theme.textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      side: BorderSide.none,
    );
  }
}
