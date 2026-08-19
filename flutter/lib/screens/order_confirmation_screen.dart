/// order_confirmation_screen.dart
/// Order confirmation screen showing pickup code and order status.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'order_tracking_screen.dart';
import 'home_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;

  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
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
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          final order = orderProvider.currentOrder;

          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Success header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(
                    top: AppDimens.paddingXL + AppDimens.paddingL,
                    bottom: AppDimens.paddingL,
                    left: AppDimens.paddingL,
                    right: AppDimens.paddingL,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppDimens.radiusXL),
                      bottomRight: Radius.circular(AppDimens.radiusXL),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Success icon
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: AppDimens.paddingM),
                      const Text(
                        'Order Placed!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppDimens.paddingS),
                      Text(
                        'Your order from ${order.stallName} has been placed successfully',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // Pickup code
                Padding(
                  padding: const EdgeInsets.all(AppDimens.paddingL),
                  child: Column(
                    children: [
                      // Pickup code card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppDimens.paddingL),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppDimens.radiusL),
                          border: Border.all(
                            color: AppColors.accent.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Your Pickup Code',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: AppDimens.paddingS),
                            // Code
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingXL,
                                vertical: AppDimens.paddingM,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(AppDimens.radiusM),
                              ),
                              child: Text(
                                order.pickupCode,
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 8,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimens.paddingS),
                            const Text(
                              'Show this code at the stall to collect your order',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimens.paddingM),

                      // Order info
                      _buildOrderInfo(order),
                      const SizedBox(height: AppDimens.paddingM),

                      // Status preview
                      _buildStatusPreview(order),
                      const SizedBox(height: AppDimens.paddingL),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OrderTrackingScreen(orderId: order.id),
                                ),
                              ),
                              icon: const Icon(Icons.track_changes),
                              label: const Text('Track Order'),
                            ),
                          ),
                          const SizedBox(width: AppDimens.paddingS),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const HomeScreen()),
                                (route) => false,
                              ),
                              icon: const Icon(Icons.home),
                              label: const Text('Home'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order info
  // ---------------------------------------------------------------------------
  Widget _buildOrderInfo(order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          children: [
            _buildInfoRow('Order ID', '#${order.id.substring(0, 8).toUpperCase()}'),
            _buildInfoRow('Stall', order.stallName),
            _buildInfoRow('Total Items', '${order.totalItems} items'),
            _buildInfoRow('Total Amount', order.formattedTotal),
            _buildInfoRow('Payment', order.paymentMethod.label),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status preview
  // ---------------------------------------------------------------------------
  Widget _buildStatusPreview(order) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimens.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.status.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.status.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
