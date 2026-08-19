/// food_detail_screen.dart
/// Bottom sheet showing food item details with quantity selector and add to cart.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/food_item.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';

class FoodDetailScreen extends StatefulWidget {
  final FoodItem food;

  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int _quantity = 1;
  final _notesController = TextEditingController();
  List<String> _selectedAddons = [];

  // Sample addons (in production, fetch from Firestore)
  final List<Map<String, dynamic>> _availableAddons = [
    {'id': 'extra_rice', 'name': 'Extra Rice', 'price': 1.50},
    {'id': 'extra_sauce', 'name': 'Extra Sauce', 'price': 0.50},
    {'id': 'spicy', 'name': 'Extra Spicy', 'price': 0.00},
    {'id': 'cheese', 'name': 'Add Cheese', 'price': 2.00},
    {'id': 'egg', 'name': 'Add Egg', 'price': 1.50},
  ];

  double get _addonPrice {
    return _selectedAddons.fold(0.0, (sum, addonId) {
      final addon = _availableAddons.firstWhere((a) => a['id'] == addonId);
      return sum + (addon['price'] as double);
    });
  }

  double get _totalPrice =>
      (widget.food.price + _addonPrice) * _quantity;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _addToCart() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.addItem(
      widget.food,
      quantity: _quantity,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_quantity}x ${widget.food.name} added to cart'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimens.radiusXL),
          topRight: Radius.circular(AppDimens.radiusXL),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: AppDimens.paddingS),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textHint.withOpacity(0.3),
              borderRadius: BorderRadius.circular(AppDimens.radiusRound),
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food image
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppDimens.radiusXL),
                      topRight: Radius.circular(AppDimens.radiusXL),
                    ),
                    child: Stack(
                      children: [
                        CachedNetworkImage(
                          imageUrl: widget.food.imageUrl,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            height: 200,
                            color: AppColors.background,
                            child: const Icon(Icons.fastfood, size: 48),
                          ),
                        ),
                        // Discount badge
                        if (widget.food.hasDiscount)
                          Positioned(
                            top: AppDimens.paddingM,
                            left: AppDimens.paddingM,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingM,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.discount,
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusS),
                              ),
                              child: Text(
                                '${widget.food.discountPercentage.toInt()}% OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        // Halal badge
                        if (widget.food.isHalalCertified)
                          Positioned(
                            top: AppDimens.paddingM,
                            right: AppDimens.paddingM,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingS,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusS),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified,
                                      size: 12, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Halal',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppDimens.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name
                        Text(
                          widget.food.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingS),
                        // Rating & prep time
                        Row(
                          children: [
                            RatingBarIndicator(
                              rating: widget.food.rating,
                              itemBuilder: (context, index) =>
                                  const Icon(Icons.star, color: AppColors.star),
                              itemCount: 5,
                              itemSize: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.food.rating.toStringAsFixed(1)} (${widget.food.totalOrders} orders)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.access_time,
                                size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.food.prepTimeMinutes} min',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.paddingM),
                        // Description
                        Text(
                          widget.food.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingM),
                        // Price
                        Row(
                          children: [
                            if (widget.food.hasDiscount)
                              Text(
                                widget.food.formattedOriginalPrice,
                                style: const TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 14,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            if (widget.food.hasDiscount)
                              const SizedBox(width: AppDimens.paddingS),
                            Text(
                              widget.food.formattedPrice,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.paddingM),
                        const Divider(),
                        const SizedBox(height: AppDimens.paddingS),

                        // Addons
                        if (_availableAddons.isNotEmpty) ...[
                          const Text(
                            'Customize Your Order',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppDimens.paddingS),
                          ..._availableAddons.map((addon) {
                            final isSelected =
                                _selectedAddons.contains(addon['id']);
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedAddons.add(addon['id']);
                                  } else {
                                    _selectedAddons.remove(addon['id']);
                                  }
                                });
                              },
                              title: Text(addon['name']),
                              subtitle: Text(
                                (addon['price'] as double) > 0
                                    ? '+ RM ${(addon['price'] as double).toStringAsFixed(2)}'
                                    : 'Free',
                                style: TextStyle(
                                  color: (addon['price'] as double) > 0
                                      ? AppColors.accent
                                      : AppColors.success,
                                  fontSize: 13,
                                ),
                              ),
                              dense: true,
                              activeColor: AppColors.primary,
                              contentPadding: EdgeInsets.zero,
                            );
                          }),
                          const SizedBox(height: AppDimens.paddingS),
                        ],

                        // Notes
                        const Text(
                          'Special Instructions',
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
                            hintText: 'e.g., Less spicy, no onions...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom bar: quantity & add to cart
          Container(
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
              child: Row(
                children: [
                  // Quantity selector
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.textHint),
                      borderRadius: BorderRadius.circular(AppDimens.radiusM),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingM),
                  // Add to cart button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: widget.food.isAvailable ? _addToCart : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimens.paddingM,
                        ),
                      ),
                      child: Text(
                        widget.food.isAvailable
                            ? 'Add to Cart  |  RM ${_totalPrice.toStringAsFixed(2)}'
                            : 'Unavailable',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
