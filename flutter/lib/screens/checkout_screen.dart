/// checkout_screen.dart
/// Checkout screen with payment method selection and order summary.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../services/firestore_service.dart';
import '../models/stall.dart';
import '../models/coupon.dart';
import '../utils/constants.dart';
import 'order_confirmation_screen.dart';
import 'coupons_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedPayment = PaymentMethod.fpx;
  final _notesController = TextEditingController();
  bool _isProcessing = false;
  Stall? _stall;

  @override
  void initState() {
    super.initState();
    _loadStall();
  }

  Future<void> _loadStall() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    if (cart.selectedStallId.isNotEmpty) {
      final stall = await FirestoreService().getStall(cart.selectedStallId);
      setState(() => _stall = stall);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Place order
  // ---------------------------------------------------------------------------
  Future<void> _placeOrder() async {
    setState(() => _isProcessing = true);

    final cart = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null || _stall == null) {
      setState(() => _isProcessing = false);
      return;
    }

    final orderId = await orderProvider.createOrder(
      userId: user.id,
      userName: user.name,
      stallId: cart.selectedStallId,
      stallName: cart.selectedStallName,
      campusId: user.campusId,
      campusName: user.campusName,
      items: cart.items,
      subtotal: cart.subtotal,
      serviceFee: cart.serviceFee,
      discount: cart.discount,
      total: cart.total,
      paymentMethod: _selectedPayment,
      couponId: cart.appliedCoupon?.id,
      userCouponId: cart.userCouponId,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    setState(() => _isProcessing = false);

    if (orderId != null && mounted) {
      // Add loyalty points
      await authProvider.addLoyaltyPoints(
        points: cart.loyaltyPointsToEarn,
        amountSpent: cart.total,
      );

      // Clear cart
      cart.clearCart();

      // Navigate to confirmation
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(orderId: orderId),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProvider.errorMessage ??
              'Failed to place order. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(AppDimens.paddingM),
                children: [
                  // Stall info
                  _buildStallInfo(cart),
                  const SizedBox(height: AppDimens.paddingM),
                  // Order items summary
                  _buildOrderItems(cart),
                  const SizedBox(height: AppDimens.paddingM),
                  // Coupon
                  _buildCouponSection(cart),
                  const SizedBox(height: AppDimens.paddingM),
                  // Pickup notes
                  _buildPickupNotes(),
                  const SizedBox(height: AppDimens.paddingM),
                  // Payment methods
                  _buildPaymentMethods(),
                  const SizedBox(height: AppDimens.paddingM),
                  // Price breakdown
                  _buildPriceBreakdown(cart),
                  const SizedBox(height: 100),
                ],
              ),
              // Bottom checkout button
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildCheckoutButton(cart),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stall info
  // ---------------------------------------------------------------------------
  Widget _buildStallInfo(CartProvider cart) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimens.radiusM),
              ),
              child: const Icon(Icons.store, color: AppColors.primary),
            ),
            const SizedBox(width: AppDimens.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cart.selectedStallName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Est. ${_stall?.prepTimeMinutes ?? 15} min',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingM),
                      const Icon(Icons.location_on,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _stall?.fullAddress ?? 'Campus location',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order items
  // ---------------------------------------------------------------------------
  Widget _buildOrderItems(CartProvider cart) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order Items',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${cart.itemCount} items',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            ...cart.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingS,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppDimens.radiusS),
                        ),
                        child: Text(
                          '${item.quantity}x',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingS),
                      Expanded(
                        child: Text(
                          item.name,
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
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Coupon section
  // ---------------------------------------------------------------------------
  Widget _buildCouponSection(CartProvider cart) {
    if (cart.appliedCoupon != null) {
      return Card(
        color: AppColors.success.withOpacity(0.05),
        child: ListTile(
          leading: const Icon(Icons.local_offer, color: AppColors.success),
          title: Text(cart.appliedCoupon!.title),
          subtitle: Text(
            'You save RM ${cart.discount.toStringAsFixed(2)}',
            style: const TextStyle(color: AppColors.success, fontSize: 12),
          ),
          trailing: TextButton(
            onPressed: () => cart.removeCoupon(),
            child: const Text('Remove'),
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: const Icon(Icons.local_offer_outlined),
        title: const Text('Apply Coupon'),
        subtitle: const Text(
          'Save on your order',
          style: TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CouponsScreen(selectable: true),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pickup notes
  // ---------------------------------------------------------------------------
  Widget _buildPickupNotes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pickup Notes (Optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'e.g., Less spicy, extra sambal on the side...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Payment methods
  // ---------------------------------------------------------------------------
  Widget _buildPaymentMethods() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            ...PaymentMethod.values.map((method) {
              return RadioListTile<PaymentMethod>(
                value: method,
                groupValue: _selectedPayment,
                onChanged: (value) {
                  setState(() => _selectedPayment = value!);
                },
                title: Row(
                  children: [
                    Text(method.icon, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: AppDimens.paddingS),
                    Expanded(
                      child: Text(
                        method.label,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                dense: true,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Price breakdown
  // ---------------------------------------------------------------------------
  Widget _buildPriceBreakdown(CartProvider cart) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Price Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _buildPriceRow('Subtotal', cart.subtotal),
            if (cart.serviceFee > 0)
              _buildPriceRow('Service Fee', cart.serviceFee),
            if (cart.discount > 0)
              _buildPriceRow('Discount', -cart.discount,
                  color: AppColors.success),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'RM ${cart.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            // Loyalty points
            Container(
              padding: const EdgeInsets.all(AppDimens.paddingS),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimens.radiusS),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: AppColors.accent, size: 18),
                  const SizedBox(width: AppDimens.paddingS),
                  Text(
                    'You will earn ${cart.loyaltyPointsToEarn} loyalty points',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            '${amount < 0 ? '-' : ''}RM ${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Checkout button
  // ---------------------------------------------------------------------------
  Widget _buildCheckoutButton(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isProcessing ? null : _placeOrder,
            child: _isProcessing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Pay RM ${cart.total.toStringAsFixed(2)} & Place Order',
                  ),
          ),
        ),
      ),
    );
  }
}
