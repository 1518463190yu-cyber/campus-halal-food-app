/// user.dart
/// Data model representing an application user (customer or merchant).

import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String campusId;
  final String campusName;
  final String avatarUrl;
  final int loyaltyPoints;
  final int totalPoints;
  final int totalOrders;
  final double totalSpent;
  final String tier;
  final bool isMerchant;
  final List<String> favoriteStallIds;
  final List<String> savedCouponIds;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.phone = '',
    this.campusId = '',
    this.campusName = '',
    this.avatarUrl = '',
    this.loyaltyPoints = 0,
    this.totalPoints = 0,
    this.totalOrders = 0,
    this.totalSpent = 0.0,
    this.tier = 'Bronze',
    this.isMerchant = false,
    this.favoriteStallIds = const [],
    this.savedCouponIds = const [],
    this.createdAt,
    this.lastActiveAt,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  double get averageOrderValue =>
      totalOrders > 0 ? totalSpent / totalOrders : 0.0;

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      campusId: map['campusId'] ?? '',
      campusName: map['campusName'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      loyaltyPoints: map['loyaltyPoints'] ?? 0,
      totalPoints: map['totalPoints'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
      totalSpent: (map['totalSpent'] ?? 0).toDouble(),
      tier: map['tier'] ?? 'Bronze',
      isMerchant: map['isMerchant'] ?? false,
      favoriteStallIds: List<String>.from(map['favoriteStallIds'] ?? []),
      savedCouponIds: List<String>.from(map['savedCouponIds'] ?? []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      lastActiveAt: map['lastActiveAt'] != null
          ? (map['lastActiveAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'campusId': campusId,
      'campusName': campusName,
      'avatarUrl': avatarUrl,
      'loyaltyPoints': loyaltyPoints,
      'totalPoints': totalPoints,
      'totalOrders': totalOrders,
      'totalSpent': totalSpent,
      'tier': tier,
      'isMerchant': isMerchant,
      'favoriteStallIds': favoriteStallIds,
      'savedCouponIds': savedCouponIds,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'lastActiveAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? campusId,
    String? campusName,
    String? avatarUrl,
    int? loyaltyPoints,
    int? totalPoints,
    int? totalOrders,
    double? totalSpent,
    String? tier,
    bool? isMerchant,
    List<String>? favoriteStallIds,
    List<String>? savedCouponIds,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      campusId: campusId ?? this.campusId,
      campusName: campusName ?? this.campusName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      totalPoints: totalPoints ?? this.totalPoints,
      totalOrders: totalOrders ?? this.totalOrders,
      totalSpent: totalSpent ?? this.totalSpent,
      tier: tier ?? this.tier,
      isMerchant: isMerchant ?? this.isMerchant,
      favoriteStallIds: favoriteStallIds ?? this.favoriteStallIds,
      savedCouponIds: savedCouponIds ?? this.savedCouponIds,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
