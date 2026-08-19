/// cart_provider.dart
/// State management for the shopping cart using Provider.
/// Manages cart items, quantities, totals, and coupon application.

import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/food_item.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  Coupon? _appliedCoupon;
  String? _userCouponId;
  String _selectedStallId = '';
  String _selectedStallName = '';
  double _serviceFee = 0;
  String _pickupNotes = '';

  /// API 服务实例，用于下单
  final ApiService _api = ApiService();

  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  Coupon? get appliedCoupon => _appliedCoupon;
  String? get userCouponId => _userCouponId;
  String get selectedStallId => _selectedStallId;
  String get selectedStallName => _selectedStallName;
  String get pickupNotes => _pickupNotes;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get discount {
    if (_appliedCoupon == null) return 0;
    return _appliedCoupon!.calculateDiscount(subtotal);
  }

  double get serviceFee => _serviceFee;

  double get total {
    final t = subtotal - discount + serviceFee;
    return t < 0 ? 0 : t;
  }

  int get loyaltyPointsToEarn =>
      (total * LoyaltyConfig.pointsPerRinggit).round();

  // ---------------------------------------------------------------------------
  // Add Item to Cart
  // ---------------------------------------------------------------------------
  void addItem(FoodItem food, {int quantity = 1, String? notes}) {
    // Check if cart has items from a different stall
    if (_items.isNotEmpty && food.stallId != _selectedStallId) {
      // In production, prompt user to clear cart first
      // For now, we allow multi-stall but track the first stall
    }

    if (_items.isEmpty) {
      _selectedStallId = food.stallId;
      // Stall name should be set externally via setStallInfo
    }

    // Check if item already exists in cart
    final existingIndex = _items.indexWhere(
      (item) => item.foodId == food.id && item.notes == notes,
    );

    if (existingIndex >= 0) {
      // Increase quantity
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + quantity,
      );
    } else {
      _items.add(CartItem(
        foodId: food.id,
        stallId: food.stallId,
        stallName: _selectedStallName,
        name: food.name,
        imageUrl: food.imageUrl,
        price: food.price,
        quantity: quantity,
        notes: notes,
      ));
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Set Stall Info (called when entering a stall)
  // ---------------------------------------------------------------------------
  void setStallInfo(String stallId, String stallName, double serviceFee) {
    if (_items.isEmpty) {
      _selectedStallId = stallId;
      _selectedStallName = stallName;
      _serviceFee = serviceFee;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Update Item Quantity
  // ---------------------------------------------------------------------------
  void updateQuantity(String foodId, int quantity) {
    if (quantity <= 0) {
      removeItem(foodId);
      return;
    }

    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Increment / Decrement
  // ---------------------------------------------------------------------------
  void incrementQuantity(String foodId) {
    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      notifyListeners();
    }
  }

  void decrementQuantity(String foodId) {
    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity - 1,
        );
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Remove Item
  // ---------------------------------------------------------------------------
  void removeItem(String foodId) {
    _items.removeWhere((item) => item.foodId == foodId);
    if (_items.isEmpty) {
      _clearCartMeta();
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Apply Coupon
  // ---------------------------------------------------------------------------
  bool applyCoupon(Coupon coupon, {String? userCouponId}) {
    if (subtotal < coupon.minSpend) {
      return false;
    }
    // Check if coupon is stall-specific
    if (coupon.applicableStallId != null &&
        coupon.applicableStallId != _selectedStallId) {
      return false;
    }

    _appliedCoupon = coupon;
    _userCouponId = userCouponId;
    notifyListeners();
    return true;
  }

  // ---------------------------------------------------------------------------
  // Remove Coupon
  // ---------------------------------------------------------------------------
  void removeCoupon() {
    _appliedCoupon = null;
    _userCouponId = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Set Pickup Notes
  // ---------------------------------------------------------------------------
  void setPickupNotes(String notes) {
    _pickupNotes = notes;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Clear Cart
  // ---------------------------------------------------------------------------
  void clearCart() {
    _items.clear();
    _clearCartMeta();
    notifyListeners();
  }

  void _clearCartMeta() {
    _appliedCoupon = null;
    _userCouponId = null;
    _selectedStallId = '';
    _selectedStallName = '';
    _serviceFee = 0;
    _pickupNotes = '';
  }

  // ---------------------------------------------------------------------------
  // Get Cart Summary (for order creation)
  // ---------------------------------------------------------------------------
  Map<String, dynamic> getCartSummary() {
    return {
      'items': _items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'serviceFee': serviceFee,
      'discount': discount,
      'total': total,
      'stallId': _selectedStallId,
      'stallName': _selectedStallName,
      'couponId': _appliedCoupon?.id,
      'userCouponId': _userCouponId,
      'pickupNotes': _pickupNotes,
      'loyaltyPointsToEarn': loyaltyPointsToEarn,
    };
  }

  // ---------------------------------------------------------------------------
  // 下单 (Place Order)
  // 调用 ApiService.createOrder 提交订单到后端，
  // 下单成功后清空购物车并增加积分。
  // 返回包含订单信息的 Map (含 orderId、pickupCode、loyaltyPointsEarned 等)。
  // 失败时抛出 ApiException。
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> placeOrder({
    required String userId,
    required String userName,
    required String campusId,
    required String campusName,
    required PaymentMethod paymentMethod,
    String? notes,
  }) async {
    // 保存下单前的购物车状态 (下单后需要清空)
    final pointsToEarn = loyaltyPointsToEarn;
    final orderTotal = total;

    // 构建订单数据
    final orderData = <String, dynamic>{
      'userId': userId,
      'userName': userName,
      'campusId': campusId,
      'campusName': campusName,
      'stallId': _selectedStallId,
      'stallName': _selectedStallName,
      'items': _items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'serviceFee': serviceFee,
      'discount': discount,
      'total': total,
      'paymentMethod': paymentMethod.name,
      'couponId': _appliedCoupon?.id,
      'userCouponId': _userCouponId,
      'notes': notes ?? (_pickupNotes.isNotEmpty ? _pickupNotes : null),
      'loyaltyPointsToEarn': pointsToEarn,
    };

    // 调用后端创建订单接口
    final response = await _api.createOrder(orderData);

    // 下单成功后清空购物车
    clearCart();

    // 增加用户积分：调用后端接口更新积分
    try {
      await _api.putRequest('/users/loyalty-points', body: {
        'pointsEarned': pointsToEarn,
        'amountSpent': orderTotal,
      });

      // 同步更新本地存储的用户数据
      final userData = await ApiService.getUserData();
      if (userData != null) {
        userData['loyaltyPoints'] =
            ApiService.parseInt(userData['loyaltyPoints']) + pointsToEarn;
        userData['totalPoints'] =
            ApiService.parseInt(userData['totalPoints']) + pointsToEarn;
        userData['totalOrders'] =
            ApiService.parseInt(userData['totalOrders']) + 1;
        userData['totalSpent'] =
            ApiService.parseDouble(userData['totalSpent']) + orderTotal;
        await ApiService.saveUserData(userData);
      }
    } catch (_) {
      // 积分更新失败不影响订单已完成的状态
      // 调用方可通过 authProvider.refreshUser() 重新获取最新积分
    }

    // 返回订单响应 (供调用方获取 orderId、pickupCode、积分等)
    return response;
  }
}
