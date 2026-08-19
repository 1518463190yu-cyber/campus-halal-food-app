/// merchant_orders_screen.dart
/// Merchant order management screen with status update functionality.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/order.dart';
import '../utils/constants.dart';

class MerchantOrdersScreen extends StatefulWidget {
  final String stallId;

  const MerchantOrdersScreen({super.key, required this.stallId});

  @override
  State<MerchantOrdersScreen> createState() => _MerchantOrdersScreenState();
}

class _MerchantOrdersScreenState extends State<MerchantOrdersScreen> {
  final FirestoreService _db = FirestoreService();
  OrderStatusFilter _filter = OrderStatusFilter.active;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: TabBar(
            tabs: const [
              Tab(text: 'Active'),
              Tab(text: 'Ready'),
              Tab(text: 'History'),
            ],
            onTap: (index) {
              setState(() {
                _filter = OrderStatusFilter.values[index];
              });
            },
          ),
        ),
        body: StreamBuilder(
          stream: _db.streamStallOrders(widget.stallId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final allOrders = snapshot.data ?? [];

            // Filter orders
            List<Order> filteredOrders;
            switch (_filter) {
              case OrderStatusFilter.active:
                filteredOrders = allOrders
                    .where((o) =>
                        o.status == OrderStatus.pending ||
                        o.status == OrderStatus.accepted ||
                        o.status == OrderStatus.preparing)
                    .toList();
                break;
              case OrderStatusFilter.ready:
                filteredOrders = allOrders
                    .where((o) => o.status == OrderStatus.ready)
                    .toList();
                break;
              case OrderStatusFilter.history:
                filteredOrders = allOrders
                    .where((o) =>
                        o.status == OrderStatus.completed ||
                        o.status == OrderStatus.cancelled)
                    .toList();
                break;
            }

            if (filteredOrders.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                return _buildOrderCard(filteredOrders[index]);
              },
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order card
  // ---------------------------------------------------------------------------
  Widget _buildOrderCard(Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimens.paddingS),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(AppDimens.paddingM),
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status),
          child: Text(
            order.pickupCode,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        title: Text(
          order.userName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Row(
          children: [
            Text('${order.totalItems} items'),
            const SizedBox(width: AppDimens.paddingS),
            Text(
              'RM ${order.total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: AppDimens.paddingS),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(order.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimens.radiusS),
              ),
              child: Text(
                order.status.label,
                style: TextStyle(
                  fontSize: 10,
                  color: _getStatusColor(order.status),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order items
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(AppDimens.radiusS),
                            ),
                            child: Text(
                              '${item.quantity}x',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item.name)),
                          Text(item.formattedTotalPrice),
                        ],
                      ),
                    )),
                const Divider(),
                // Notes
                if (order.notes != null && order.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppDimens.radiusS),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.note, size: 16, color: AppColors.warning),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              order.notes!,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Payment info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment: ${order.paymentMethod.label}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    Text(
                      'Pickup: ${order.pickupCode}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.paddingS),
                // Action buttons
                _buildActionButtons(order),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action buttons based on current status
  // ---------------------------------------------------------------------------
  Widget _buildActionButtons(Order order) {
    final buttons = <Widget>[];

    switch (order.status) {
      case OrderStatus.pending:
        buttons.add(
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(order.id, OrderStatus.accepted),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
              child: const Text('Accept'),
            ),
          ),
        );
        buttons.add(const SizedBox(width: 8));
        buttons.add(
          Expanded(
            child: OutlinedButton(
              onPressed: () => _updateStatus(order.id, OrderStatus.cancelled),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Reject'),
            ),
          ),
        );
        break;
      case OrderStatus.accepted:
        buttons.add(
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(order.id, OrderStatus.preparing),
              child: const Text('Start Preparing'),
            ),
          ),
        );
        break;
      case OrderStatus.preparing:
        buttons.add(
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(order.id, OrderStatus.ready),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
              child: const Text('Mark Ready'),
            ),
          ),
        );
        break;
      case OrderStatus.ready:
        buttons.add(
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(order.id, OrderStatus.completed),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Mark Picked Up'),
            ),
          ),
        );
        break;
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return const SizedBox.shrink();
    }

    return Row(children: buttons);
  }

  // ---------------------------------------------------------------------------
  // Update order status
  // ---------------------------------------------------------------------------
  Future<void> _updateStatus(String orderId, OrderStatus status) async {
    try {
      await _db.updateOrderStatus(orderId, status.name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to: ${status.label}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long, size: 64, color: AppColors.textHint),
          const SizedBox(height: AppDimens.paddingM),
          const Text(
            'No orders in this category',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status color
  // ---------------------------------------------------------------------------
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.accepted:
        return AppColors.info;
      case OrderStatus.preparing:
        return AppColors.accent;
      case OrderStatus.ready:
        return AppColors.success;
      case OrderStatus.completed:
        return AppColors.primary;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }
}

enum OrderStatusFilter { active, ready, history }
