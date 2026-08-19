/// order_provider.dart
/// State management for orders using Provider.
/// Manages order creation, tracking, history, and status updates.

import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import '../services/payment_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

class OrderProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final PaymentService _payment = PaymentService();
  final ApiService _api = ApiService();

  List<Order> _activeOrders = [];
  List<Order> _orderHistory = [];
  Order? _currentOrder;
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastOrderId;
  String? _lastPickupCode;

  // Getters
  List<Order> get activeOrders => List.unmodifiable(_activeOrders);
  List<Order> get orderHistory => List.unmodifiable(_orderHistory);
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get lastOrderId => _lastOrderId;
  String? get lastPickupCode => _lastPickupCode;

  // ---------------------------------------------------------------------------
  // Create Order
  // ---------------------------------------------------------------------------
  Future<String?> createOrder({
    required String userId,
    required String userName,
    required String stallId,
    required String stallName,
    required String campusId,
    required String campusName,
    required List<CartItem> items,
    required double subtotal,
    required double serviceFee,
    required double discount,
    required double total,
    required PaymentMethod paymentMethod,
    String? couponId,
    String? userCouponId,
    String? notes,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Generate pickup code (4-digit)
      final pickupCode = _generatePickupCode();

      // Calculate loyalty points
      final loyaltyPoints = (total * LoyaltyConfig.pointsPerRinggit).round();

      final order = Order(
        id: '',
        userId: userId,
        userName: userName,
        stallId: stallId,
        stallName: stallName,
        campusId: campusId,
        campusName: campusName,
        items: items,
        subtotal: subtotal,
        serviceFee: serviceFee,
        discount: discount,
        total: total,
        paymentMethod: paymentMethod,
        status: OrderStatus.pending,
        pickupCode: pickupCode,
        notes: notes,
        loyaltyPointsEarned: loyaltyPoints,
        couponId: couponId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Process payment (skip for cash on pickup)
      if (paymentMethod != PaymentMethod.cashOnPickup) {
        final paymentResult = await _payment.processPayment(
          amount: total,
          method: paymentMethod,
          orderId: '',
        );

        if (!paymentResult.success) {
          _errorMessage = paymentResult.message;
          _setLoading(false);
          notifyListeners();
          return null;
        }
      }

      // Save order to Firestore
      final orderId = await _db.createOrder(order);
      _lastOrderId = orderId;
      _lastPickupCode = pickupCode;

      // Record payment transaction
      if (paymentMethod != PaymentMethod.cashOnPickup) {
        final result = await _payment.processPayment(
          amount: total,
          method: paymentMethod,
          orderId: orderId,
        );
        await _payment.recordTransaction(
          orderId: orderId,
          result: result,
          amount: total,
        );
      }

      // Mark coupon as used if applicable
      if (userCouponId != null) {
        await _db.useCoupon(userCouponId);
      }

      // Send notification to user
      await NotificationService().showLocalNotification(
        title: 'Order Placed Successfully!',
        body: 'Your pickup code is $pickupCode. Track your order status.',
        payload: orderId,
      );

      // Store notification in Firestore
      await NotificationService().storeNotification(
        userId: userId,
        title: 'Order Placed Successfully!',
        body: 'Your pickup code is $pickupCode for $stallName.',
        data: {'orderId': orderId, 'pickupCode': pickupCode},
      );

      _setLoading(false);
      notifyListeners();
      return orderId;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      notifyListeners();
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Load User Orders
  // 通过 ApiService 从后端获取订单列表
  // ---------------------------------------------------------------------------
  Future<void> loadUserOrders(String userId) async {
    _setLoading(true);
    try {
      // 调用后端 API 获取订单列表
      final ordersJson = await _api.getOrders();

      // 将 JSON 转换为 Order 对象列表
      final orders = ordersJson
          .map((json) => _parseOrderFromApi(json as Map<String, dynamic>))
          .toList();

      // 按状态分类：活跃订单和历史订单
      _activeOrders = orders
          .where((o) =>
              o.status != OrderStatus.completed &&
              o.status != OrderStatus.cancelled)
          .toList();
      _orderHistory = orders
          .where((o) =>
              o.status == OrderStatus.completed ||
              o.status == OrderStatus.cancelled)
          .toList();
      _setLoading(false);
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Stream User Orders (real-time)
  // ---------------------------------------------------------------------------
  void streamUserOrders(String userId) {
    _db.streamUserOrders(userId).listen((orders) {
      _activeOrders = orders
          .where((o) =>
              o.status != OrderStatus.completed &&
              o.status != OrderStatus.cancelled)
          .toList();
      _orderHistory = orders
          .where((o) =>
              o.status == OrderStatus.completed ||
              o.status == OrderStatus.cancelled)
          .toList();
      notifyListeners();
    });
  }

  // ---------------------------------------------------------------------------
  // Load Single Order
  // ---------------------------------------------------------------------------
  Future<void> loadOrder(String orderId) async {
    try {
      final order = await _db.getOrder(orderId);
      _currentOrder = order;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Stream Single Order (for real-time tracking)
  // ---------------------------------------------------------------------------
  void streamOrder(String orderId) {
    _db.streamOrder(orderId).listen((order) {
      _currentOrder = order;
      if (order != null) {
        // Check for status changes and notify
        _checkStatusChange(order);
      }
      notifyListeners();
    });
  }

  // ---------------------------------------------------------------------------
  // Cancel Order
  // ---------------------------------------------------------------------------
  Future<bool> cancelOrder(String orderId) async {
    try {
      await _db.cancelOrder(orderId);

      await NotificationService().showLocalNotification(
        title: 'Order Cancelled',
        body: 'Your order has been cancelled.',
        payload: orderId,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Merchant: Update Order Status
  // ---------------------------------------------------------------------------
  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _db.updateOrderStatus(orderId, status.name);

      // Fetch order to get userId for notification
      final order = await _db.getOrder(orderId);
      if (order != null) {
        await NotificationService().storeNotification(
          userId: order.userId,
          title: 'Order Status Updated',
          body: 'Your order from ${order.stallName} is now: ${status.label}',
          data: {'orderId': orderId, 'status': status.name},
        );

        await NotificationService().showLocalNotification(
          title: 'Order Status Updated',
          body:
              'Your order from ${order.stallName} is now: ${status.label}. ${status.description}',
          payload: orderId,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Get order by ID from local cache
  // ---------------------------------------------------------------------------
  Order? getOrderById(String orderId) {
    final allOrders = [..._activeOrders, ..._orderHistory];
    for (final order in allOrders) {
      if (order.id == orderId) return order;
    }
    return _currentOrder;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------
  OrderStatus? _lastStatus;

  /// 将后端 API 返回的 JSON 转换为 Order 对象
  /// 不使用 Order.fromMap，因为它依赖 Firestore 的 Timestamp 类型；
  /// REST API 返回的日期为 ISO 字符串或时间戳，使用 ApiService 的辅助方法解析。
  Order _parseOrderFromApi(Map<String, dynamic> data) {
    // 解析订单中的商品列表 (CartItem.fromMap 不依赖 Timestamp，可直接使用)
    final itemsJson = data['items'] as List<dynamic>? ?? [];
    final items = itemsJson
        .map((json) => CartItem.fromMap(json as Map<String, dynamic>))
        .toList();

    return Order(
      id: ApiService.parseString(data['id']),
      userId: ApiService.parseString(data['userId']),
      userName: data['userName'] ?? '',
      stallId: ApiService.parseString(data['stallId']),
      stallName: data['stallName'] ?? '',
      campusId: data['campusId'] ?? '',
      campusName: data['campusName'] ?? '',
      items: items,
      subtotal: ApiService.parseDouble(data['subtotal']),
      serviceFee: ApiService.parseDouble(data['serviceFee']),
      discount: ApiService.parseDouble(data['discount']),
      total: ApiService.parseDouble(data['total']),
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == data['paymentMethod'],
        orElse: () => PaymentMethod.cashOnPickup,
      ),
      status: OrderStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      pickupCode: data['pickupCode'] ?? '',
      notes: data['notes']?.toString(),
      loyaltyPointsEarned: ApiService.parseInt(data['loyaltyPointsEarned']),
      couponId: data['couponId']?.toString(),
      createdAt: ApiService.parseDateTime(data['createdAt']),
      updatedAt: ApiService.parseDateTime(data['updatedAt']),
      completedAt: ApiService.parseDateTime(data['completedAt']),
    );
  }

  void _checkStatusChange(Order order) {
    if (_lastStatus != null && _lastStatus != order.status) {
      NotificationService().showLocalNotification(
        title: 'Order Update: ${order.stallName}',
        body: '${order.status.label} - ${order.status.description}',
        payload: order.id,
      );
    }
    _lastStatus = order.status;
  }

  String _generatePickupCode() {
    final now = DateTime.now();
    final code =
        '${now.millisecond.toString().padLeft(3, '0')}${now.second.toString().padLeft(2, '0')}';
    // Ensure 4 digits
    return code.substring(0, 4);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }

  void clearCurrentOrder() {
    _currentOrder = null;
    _lastStatus = null;
    notifyListeners();
  }
}
