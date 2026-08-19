/// firestore_service.dart
/// CRUD operations for Firestore collections.
/// Provides typed query methods for stalls, food items, orders, coupons, etc.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import '../models/food_item.dart';
import '../models/stall.dart';
import '../models/order.dart';
import '../models/coupon.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._();
  factory FirestoreService() => _instance;
  FirestoreService._();

  final FirebaseFirestore _db = FirebaseService.firestore;

  // ===========================================================================
  // Stalls
  // ===========================================================================

  /// Fetch all stalls, optionally filtered by campus.
  Future<List<Stall>> getStalls({String? campusId}) async {
    Query query = FirebaseService.stallsRef;

    if (campusId != null && campusId.isNotEmpty) {
      query = query.where('campusId', isEqualTo: campusId);
    }

    query = query.orderBy('rating', descending: true);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) {
      return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Stream stalls for real-time updates.
  Stream<List<Stall>> streamStalls({String? campusId}) {
    Query query = FirebaseService.stallsRef;

    if (campusId != null && campusId.isNotEmpty) {
      query = query.where('campusId', isEqualTo: campusId);
    }

    query = query.orderBy('rating', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Fetch a single stall by ID.
  Future<Stall?> getStall(String stallId) async {
    final doc = await FirebaseService.stallsRef.doc(stallId).get();
    if (!doc.exists) return null;
    return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Stream a single stall.
  Stream<Stall?> streamStall(String stallId) {
    return FirebaseService.stallsRef.doc(stallId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    });
  }

  /// Fetch stalls by merchant ID.
  Future<List<Stall>> getStallsByMerchant(String merchantId) async {
    final snapshot = await FirebaseService.stallsRef
        .where('merchantId', isEqualTo: merchantId)
        .get();
    return snapshot.docs.map((doc) {
      return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Search stalls by name or cuisine type.
  Future<List<Stall>> searchStalls(String query) async {
    final snapshot = await FirebaseService.stallsRef.get();
    final allStalls = snapshot.docs.map((doc) {
      return Stall.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();

    final lowerQuery = query.toLowerCase();
    return allStalls.where((stall) {
      return stall.name.toLowerCase().contains(lowerQuery) ||
          stall.cuisineType.toLowerCase().contains(lowerQuery) ||
          stall.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  // ===========================================================================
  // Food Items
  // ===========================================================================

  /// Fetch food items for a specific stall.
  Future<List<FoodItem>> getFoodItems(String stallId) async {
    final snapshot = await FirebaseService.foodItemsRef
        .where('stallId', isEqualTo: stallId)
        .orderBy('isPopular', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Stream food items for a stall.
  Stream<List<FoodItem>> streamFoodItems(String stallId) {
    return FirebaseService.foodItemsRef
        .where('stallId', isEqualTo: stallId)
        .orderBy('isPopular', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Fetch popular food items across all stalls.
  Future<List<FoodItem>> getPopularFood({int limit = 20}) async {
    final snapshot = await FirebaseService.foodItemsRef
        .where('isPopular', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Search food items by name or category.
  Future<List<FoodItem>> searchFoodItems(String query) async {
    final snapshot = await FirebaseService.foodItemsRef
        .where('isAvailable', isEqualTo: true)
        .get();

    final allItems = snapshot.docs.map((doc) {
      return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();

    final lowerQuery = query.toLowerCase();
    return allItems.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          item.category.toLowerCase().contains(lowerQuery) ||
          item.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  /// Fetch food items by category.
  Future<List<FoodItem>> getFoodByCategory(String category) async {
    Query query = FirebaseService.foodItemsRef
        .where('isAvailable', isEqualTo: true);

    if (category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    final snapshot = await query.limit(50).get();

    return snapshot.docs.map((doc) {
      return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Fetch a single food item.
  Future<FoodItem?> getFoodItem(String foodId) async {
    final doc = await FirebaseService.foodItemsRef.doc(foodId).get();
    if (!doc.exists) return null;
    return FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // ===========================================================================
  // Orders
  // ===========================================================================

  /// Create a new order.
  Future<String> createOrder(Order order) async {
    final docRef = await FirebaseService.ordersRef.add(order.toMap());
    return docRef.id;
  }

  /// Fetch a single order.
  Future<Order?> getOrder(String orderId) async {
    final doc = await FirebaseService.ordersRef.doc(orderId).get();
    if (!doc.exists) return null;
    return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Stream a single order for real-time status tracking.
  Stream<Order?> streamOrder(String orderId) {
    return FirebaseService.ordersRef.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    });
  }

  /// Fetch all orders for a user.
  Future<List<Order>> getUserOrders(String userId) async {
    final snapshot = await FirebaseService.ordersRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Stream user orders for real-time list.
  Stream<List<Order>> streamUserOrders(String userId) {
    return FirebaseService.ordersRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Fetch orders for a merchant stall.
  Stream<List<Order>> streamStallOrders(String stallId) {
    return FirebaseService.ordersRef
        .where('stallId', isEqualTo: stallId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Update order status.
  Future<void> updateOrderStatus(String orderId, String status) async {
    await FirebaseService.ordersRef.doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
      if (status == 'completed')
        'completedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cancel an order.
  Future<void> cancelOrder(String orderId) async {
    await FirebaseService.ordersRef.doc(orderId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ===========================================================================
  // Coupons
  // ===========================================================================

  /// Fetch all active coupons.
  Future<List<Coupon>> getCoupons() async {
    final snapshot = await FirebaseService.couponsRef
        .where('isActive', isEqualTo: true)
        .orderBy('validUntil', descending: false)
        .get();

    return snapshot.docs.map((doc) {
      return Coupon.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  /// Stream active coupons.
  Stream<List<Coupon>> streamCoupons() {
    return FirebaseService.couponsRef
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Coupon.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Claim a coupon (increment claimed count).
  Future<void> claimCoupon(String couponId, String userId) async {
    await FirebaseService.userCouponsRef.add({
      'userId': userId,
      'couponId': couponId,
      'claimedAt': FieldValue.serverTimestamp(),
      'isUsed': false,
    });

    await FirebaseService.couponsRef.doc(couponId).update({
      'claimedCount': FieldValue.increment(1),
    });
  }

  /// Fetch user's claimed coupons.
  Stream<List<Map<String, dynamic>>> streamUserCoupons(String userId) {
    return FirebaseService.userCouponsRef
        .where('userId', isEqualTo: userId)
        .where('isUsed', isEqualTo: false)
        .snapshots()
        .asyncMap((snapshot) async {
      final coupons = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final couponDoc =
            await FirebaseService.couponsRef.doc(data['couponId']).get();
        if (couponDoc.exists) {
          final coupon = Coupon.fromMap(
              couponDoc.id, couponDoc.data() as Map<String, dynamic>);
          coupons.add({
            'userCouponId': doc.id,
            'coupon': coupon,
          });
        }
      }
      return coupons;
    });
  }

  /// Mark coupon as used.
  Future<void> useCoupon(String userCouponId) async {
    await FirebaseService.userCouponsRef.doc(userCouponId).update({
      'isUsed': true,
      'usedAt': FieldValue.serverTimestamp(),
    });
  }

  // ===========================================================================
  // Banners
  // ===========================================================================

  /// Fetch promotional banners for the home screen carousel.
  Future<List<Map<String, dynamic>>> getBanners() async {
    final snapshot = await FirebaseService.bannersRef
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  }

  // ===========================================================================
  // Merchant Statistics
  // ===========================================================================

  /// Fetch merchant daily sales stats.
  Future<Map<String, dynamic>> getMerchantStats(String stallId) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    final allOrders = await FirebaseService.ordersRef
        .where('stallId', isEqualTo: stallId)
        .get();

    double todayRevenue = 0;
    double weekRevenue = 0;
    double monthRevenue = 0;
    double totalRevenue = 0;
    int todayOrders = 0;
    int totalOrders = 0;

    for (final doc in allOrders.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as String?;
      if (status == 'cancelled') continue;

      final orderDate = data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null;
      final total = (data['total'] ?? 0).toDouble();

      if (orderDate != null) {
        if (orderDate.isAfter(todayStart)) {
          todayRevenue += total;
          todayOrders++;
        }
        if (orderDate.isAfter(weekStart)) {
          weekRevenue += total;
        }
        if (orderDate.isAfter(monthStart)) {
          monthRevenue += total;
        }
      }
      totalRevenue += total;
      totalOrders++;
    }

    return {
      'todayRevenue': todayRevenue,
      'todayOrders': todayOrders,
      'weekRevenue': weekRevenue,
      'monthRevenue': monthRevenue,
      'totalRevenue': totalRevenue,
      'totalOrders': totalOrders,
      'avgOrderValue': totalOrders > 0 ? totalRevenue / totalOrders : 0,
    };
  }
}
