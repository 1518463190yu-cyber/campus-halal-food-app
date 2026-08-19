/// order.dart
/// Data model representing a customer order, including items, payment,
/// pickup details, and loyalty rewards.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';
import '../utils/constants.dart';

class Order {
  final String id;
  final String userId;
  final String userName;
  final String stallId;
  final String stallName;
  final String campusId;
  final String campusName;
  final List<CartItem> items;
  final double subtotal;
  final double serviceFee;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final String pickupCode;
  final String? notes;
  final int loyaltyPointsEarned;
  final String? couponId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.stallId,
    required this.stallName,
    required this.campusId,
    required this.campusName,
    required this.items,
    required this.subtotal,
    required this.serviceFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    this.status = OrderStatus.pending,
    required this.pickupCode,
    this.notes,
    this.loyaltyPointsEarned = 0,
    this.couponId,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);

  String get formattedTotal => 'RM ${total.toStringAsFixed(2)}';

  String get formattedSubtotal => 'RM ${subtotal.toStringAsFixed(2)}';

  String get statusLabel => status.label;

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory Order.fromMap(String id, Map<String, dynamic> map) {
    return Order(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      stallId: map['stallId'] ?? '',
      stallName: map['stallName'] ?? '',
      campusId: map['campusId'] ?? '',
      campusName: map['campusName'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((e) => CartItem.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      serviceFee: (map['serviceFee'] ?? 0).toDouble(),
      discount: (map['discount'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == map['paymentMethod'],
        orElse: () => PaymentMethod.cashOnPickup,
      ),
      status: OrderStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      pickupCode: map['pickupCode'] ?? '',
      notes: map['notes'],
      loyaltyPointsEarned: map['loyaltyPointsEarned'] ?? 0,
      couponId: map['couponId'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      completedAt: map['completedAt'] != null
          ? (map['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'stallId': stallId,
      'stallName': stallName,
      'campusId': campusId,
      'campusName': campusName,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'serviceFee': serviceFee,
      'discount': discount,
      'total': total,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'pickupCode': pickupCode,
      'notes': notes,
      'loyaltyPointsEarned': loyaltyPointsEarned,
      'couponId': couponId,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : FieldValue.serverTimestamp(),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  Order copyWith({
    String? id,
    String? userId,
    String? userName,
    String? stallId,
    String? stallName,
    String? campusId,
    String? campusName,
    List<CartItem>? items,
    double? subtotal,
    double? serviceFee,
    double? discount,
    double? total,
    PaymentMethod? paymentMethod,
    OrderStatus? status,
    String? pickupCode,
    String? notes,
    int? loyaltyPointsEarned,
    String? couponId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      stallId: stallId ?? this.stallId,
      stallName: stallName ?? this.stallName,
      campusId: campusId ?? this.campusId,
      campusName: campusName ?? this.campusName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      serviceFee: serviceFee ?? this.serviceFee,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      pickupCode: pickupCode ?? this.pickupCode,
      notes: notes ?? this.notes,
      loyaltyPointsEarned: loyaltyPointsEarned ?? this.loyaltyPointsEarned,
      couponId: couponId ?? this.couponId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
