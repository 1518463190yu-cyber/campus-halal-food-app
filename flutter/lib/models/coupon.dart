/// coupon.dart
/// Data model representing a discount coupon available to users.

import 'package:cloud_firestore/cloud_firestore.dart';

enum CouponType {
  percentage,  // e.g. 20% off
  fixedAmount,  // e.g. RM5 off
  freeItem,     // specific free item
}

class Coupon {
  final String id;
  final String title;
  final String description;
  final CouponType type;
  final double value;          // Percentage (0-100) or fixed amount in RM
  final double minSpend;       // Minimum order amount to apply
  final double maxDiscount;    // Max discount cap for percentage coupons
  final String? applicableStallId;
  final String? freeItemId;
  final DateTime validFrom;
  final DateTime validUntil;
  final int totalQuota;
  final int claimedCount;
  final bool isActive;
  final String colorHex;
  final String icon;
  final DateTime? createdAt;

  Coupon({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    this.minSpend = 0,
    this.maxDiscount = 0,
    this.applicableStallId,
    this.freeItemId,
    required this.validFrom,
    required this.validUntil,
    this.totalQuota = 0,
    this.claimedCount = 0,
    this.isActive = true,
    this.colorHex = '0B8457',
    this.icon = '🏷️',
    this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(validFrom) &&
        now.isBefore(validUntil) &&
        (totalQuota == 0 || claimedCount < totalQuota);
  }

  bool get isExpired => DateTime.now().isAfter(validUntil);

  int get daysRemaining =>
      validUntil.difference(DateTime.now()).inDays;

  String get discountDisplay {
    switch (type) {
      case CouponType.percentage:
        return '${value.toInt()}% OFF';
      case CouponType.fixedAmount:
        return 'RM ${value.toStringAsFixed(2)} OFF';
      case CouponType.freeItem:
        return 'FREE ITEM';
    }
  }

  String get validityText {
    if (isExpired) return 'Expired';
    if (daysRemaining == 0) return 'Expires today';
    if (daysRemaining == 1) return 'Expires tomorrow';
    return 'Expires in $daysRemaining days';
  }

  /// Calculate the discount amount for a given order subtotal.
  double calculateDiscount(double subtotal) {
    if (!isValid || subtotal < minSpend) return 0;

    double discount = 0;
    switch (type) {
      case CouponType.percentage:
        discount = subtotal * (value / 100);
        if (maxDiscount > 0 && discount > maxDiscount) {
          discount = maxDiscount;
        }
        break;
      case CouponType.fixedAmount:
        discount = value;
        break;
      case CouponType.freeItem:
        // Discount is handled at the item level
        discount = 0;
        break;
    }
    return discount;
  }

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory Coupon.fromMap(String id, Map<String, dynamic> map) {
    return Coupon(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: CouponType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => CouponType.percentage,
      ),
      value: (map['value'] ?? 0).toDouble(),
      minSpend: (map['minSpend'] ?? 0).toDouble(),
      maxDiscount: (map['maxDiscount'] ?? 0).toDouble(),
      applicableStallId: map['applicableStallId'],
      freeItemId: map['freeItemId'],
      validFrom: map['validFrom'] != null
          ? (map['validFrom'] as Timestamp).toDate()
          : DateTime.now(),
      validUntil: map['validUntil'] != null
          ? (map['validUntil'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(days: 7)),
      totalQuota: map['totalQuota'] ?? 0,
      claimedCount: map['claimedCount'] ?? 0,
      isActive: map['isActive'] ?? true,
      colorHex: map['colorHex'] ?? '0B8457',
      icon: map['icon'] ?? '🏷️',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type.name,
      'value': value,
      'minSpend': minSpend,
      'maxDiscount': maxDiscount,
      'applicableStallId': applicableStallId,
      'freeItemId': freeItemId,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'totalQuota': totalQuota,
      'claimedCount': claimedCount,
      'isActive': isActive,
      'colorHex': colorHex,
      'icon': icon,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  Coupon copyWith({
    String? id,
    String? title,
    String? description,
    CouponType? type,
    double? value,
    double? minSpend,
    double? maxDiscount,
    String? applicableStallId,
    String? freeItemId,
    DateTime? validFrom,
    DateTime? validUntil,
    int? totalQuota,
    int? claimedCount,
    bool? isActive,
    String? colorHex,
    String? icon,
    DateTime? createdAt,
  }) {
    return Coupon(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      value: value ?? this.value,
      minSpend: minSpend ?? this.minSpend,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      applicableStallId: applicableStallId ?? this.applicableStallId,
      freeItemId: freeItemId ?? this.freeItemId,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      totalQuota: totalQuota ?? this.totalQuota,
      claimedCount: claimedCount ?? this.claimedCount,
      isActive: isActive ?? this.isActive,
      colorHex: colorHex ?? this.colorHex,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
