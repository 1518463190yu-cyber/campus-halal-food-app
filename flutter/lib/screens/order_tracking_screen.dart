/// order_tracking_screen.dart
/// Real-time order tracking screen with status updates and stall location.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/order_provider.dart';
import '../utils/constants.dart';
import '../widgets/order_status_tracker.dart';
import '../services/location_service.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    final orderProvider =
        Provider.of<OrderProvider>(context, listen: false);
    orderProvider.streamOrder(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        actions: [
          Consumer<OrderProvider>(
            builder: (context, provider, child) {
              final order = provider.currentOrder;
              if (order == null) return const SizedBox.shrink();

              // Show cancel button only for pending orders
              if (order.status == OrderStatus.pending) {
                return TextButton(
                  onPressed: () => _showCancelDialog(context, provider),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.error),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
          final order = provider.currentOrder;

          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pickup code banner
                _buildPickupCodeBanner(order),
                const SizedBox(height: AppDimens.paddingM),

                // Status tracker
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        OrderStatusTracker(
                          currentStatus: order.status,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.paddingM),

                // Estimated time
                _buildEstimatedTime(order),
                const SizedBox(height: AppDimens.paddingM),

                // Stall info & location
                _buildStallLocation(order),
                const SizedBox(height: AppDimens.paddingM),

                // Order items
                _buildOrderItems(order),
                const SizedBox(height: AppDimens.paddingM),

                // Payment info
                _buildPaymentInfo(order),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pickup code banner
  // ---------------------------------------------------------------------------
  Widget _buildPickupCodeBanner(order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, AppColors.accentDark],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusL),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code, color: Colors.white, size: 48),
          const SizedBox(width: AppDimens.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pickup Code',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                Text(
                  order.pickupCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 6,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Estimated time
  // ---------------------------------------------------------------------------
  Widget _buildEstimatedTime(order) {
    final status = order.status;
    String timeText = '';
    IconData icon = Icons.access_time;

    switch (status) {
      case OrderStatus.pending:
        timeText = 'Waiting for confirmation...';
        icon = Icons.hourglass_empty;
        break;
      case OrderStatus.accepted:
        timeText = 'Order accepted! Preparing soon...';
        icon = Icons.check_circle_outline;
        break;
      case OrderStatus.preparing:
        timeText = 'Your food is being prepared (~15 min)';
        icon = Icons.restaurant;
        break;
      case OrderStatus.ready:
        timeText = 'Ready for pickup! Collect now.';
        icon = Icons.shopping_bag;
        break;
      case OrderStatus.completed:
        timeText = 'Order completed. Enjoy your meal!';
        icon = Icons.done_all;
        break;
      case OrderStatus.cancelled:
        timeText = 'Order was cancelled';
        icon = Icons.cancel;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: status == OrderStatus.ready
            ? AppColors.success.withOpacity(0.08)
            : AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 32,
              color: status == OrderStatus.ready
                  ? AppColors.success
                  : AppColors.primary),
          const SizedBox(width: AppDimens.paddingM),
          Expanded(
            child: Text(
              timeText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: status == OrderStatus.ready
                    ? AppColors.success
                    : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stall location
  // ---------------------------------------------------------------------------
  Widget _buildStallLocation(order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.store, color: AppColors.primary),
                const SizedBox(width: AppDimens.paddingS),
                Expanded(
                  child: Text(
                    order.stallName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppDimens.paddingS),
                Expanded(
                  child: Text(
                    '${order.campusName} Campus',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    // Open Google Maps navigation
                  },
                  icon: const Icon(Icons.navigation, size: 16),
                  label: const Text('Navigate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order items
  // ---------------------------------------------------------------------------
  Widget _buildOrderItems(order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Items',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimens.radiusS),
                        child: CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            width: 40,
                            height: 40,
                            color: AppColors.background,
                            child: const Icon(Icons.fastfood, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingS),
                      Expanded(
                        child: Text(
                          '${item.quantity}x ${item.name}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        item.formattedTotalPrice,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  order.formattedTotal,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Payment info
  // ---------------------------------------------------------------------------
  Widget _buildPaymentInfo(order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Method', style: TextStyle(color: AppColors.textSecondary)),
                Text(order.paymentMethod.label),
              ],
            ),
            if (order.loyaltyPointsEarned > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Loyalty Points Earned',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Row(
                    children: [
                      const Icon(Icons.stars, color: AppColors.accent, size: 16),
                      const SizedBox(width: 4),
                      Text('+${order.loyaltyPointsEarned}'),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cancel dialog
  // ---------------------------------------------------------------------------
  void _showCancelDialog(BuildContext context, OrderProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text(
            'Are you sure you want to cancel this order? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, Keep Order'),
          ),
          TextButton(
            onPressed: () async {
              await provider.cancelOrder(widget.orderId);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}
