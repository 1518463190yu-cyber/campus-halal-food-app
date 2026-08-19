/// stall.dart
/// Data model representing a halal food stall located on a campus.

import 'package:cloud_firestore/cloud_firestore.dart';

class Stall {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String bannerUrl;
  final String campusId;
  final String campusName;
  final String category;
  final String cuisineType;
  final double rating;
  final int totalRatings;
  final int totalOrders;
  final double lat;
  final double lng;
  final String address;
  final String buildingName;
  final String floorLevel;
  final String operatingHours;
  final bool isOpen;
  final bool isHalalCertified;
  final String halalCertNumber;
  final String phone;
  final List<String> tags;
  final int prepTimeMinutes;
  final double serviceFee;
  final List<String> popularItemIds;
  final DateTime? createdAt;

  Stall({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.bannerUrl,
    required this.campusId,
    required this.campusName,
    required this.category,
    required this.cuisineType,
    this.rating = 0.0,
    this.totalRatings = 0,
    this.totalOrders = 0,
    this.lat = 0.0,
    this.lng = 0.0,
    this.address = '',
    this.buildingName = '',
    this.floorLevel = '',
    this.operatingHours = '',
    this.isOpen = true,
    this.isHalalCertified = true,
    this.halalCertNumber = '',
    this.phone = '',
    this.tags = const [],
    this.prepTimeMinutes = 15,
    this.serviceFee = 0.0,
    this.popularItemIds = const [],
    this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  String get ratingDisplay => rating.toStringAsFixed(1);

  String get fullAddress {
    final parts = <String>[];
    if (buildingName.isNotEmpty) parts.add(buildingName);
    if (floorLevel.isNotEmpty) parts.add(floorLevel);
    if (address.isNotEmpty) parts.add(address);
    return parts.join(', ');
  }

  String get estimatedWaitTime {
    if (!isOpen) return 'Closed';
    return '~$prepTimeMinutes min';
  }

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory Stall.fromMap(String id, Map<String, dynamic> map) {
    return Stall(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      bannerUrl: map['bannerUrl'] ?? '',
      campusId: map['campusId'] ?? '',
      campusName: map['campusName'] ?? '',
      category: map['category'] ?? '',
      cuisineType: map['cuisineType'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      totalRatings: map['totalRatings'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      address: map['address'] ?? '',
      buildingName: map['buildingName'] ?? '',
      floorLevel: map['floorLevel'] ?? '',
      operatingHours: map['operatingHours'] ?? '',
      isOpen: map['isOpen'] ?? true,
      isHalalCertified: map['isHalalCertified'] ?? true,
      halalCertNumber: map['halalCertNumber'] ?? '',
      phone: map['phone'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      prepTimeMinutes: map['prepTimeMinutes'] ?? 15,
      serviceFee: (map['serviceFee'] ?? 0).toDouble(),
      popularItemIds: List<String>.from(map['popularItemIds'] ?? []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'bannerUrl': bannerUrl,
      'campusId': campusId,
      'campusName': campusName,
      'category': category,
      'cuisineType': cuisineType,
      'rating': rating,
      'totalRatings': totalRatings,
      'totalOrders': totalOrders,
      'lat': lat,
      'lng': lng,
      'address': address,
      'buildingName': buildingName,
      'floorLevel': floorLevel,
      'operatingHours': operatingHours,
      'isOpen': isOpen,
      'isHalalCertified': isHalalCertified,
      'halalCertNumber': halalCertNumber,
      'phone': phone,
      'tags': tags,
      'prepTimeMinutes': prepTimeMinutes,
      'serviceFee': serviceFee,
      'popularItemIds': popularItemIds,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  Stall copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? bannerUrl,
    String? campusId,
    String? campusName,
    String? category,
    String? cuisineType,
    double? rating,
    int? totalRatings,
    int? totalOrders,
    double? lat,
    double? lng,
    String? address,
    String? buildingName,
    String? floorLevel,
    String? operatingHours,
    bool? isOpen,
    bool? isHalalCertified,
    String? halalCertNumber,
    String? phone,
    List<String>? tags,
    int? prepTimeMinutes,
    double? serviceFee,
    List<String>? popularItemIds,
    DateTime? createdAt,
  }) {
    return Stall(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      campusId: campusId ?? this.campusId,
      campusName: campusName ?? this.campusName,
      category: category ?? this.category,
      cuisineType: cuisineType ?? this.cuisineType,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      totalOrders: totalOrders ?? this.totalOrders,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      buildingName: buildingName ?? this.buildingName,
      floorLevel: floorLevel ?? this.floorLevel,
      operatingHours: operatingHours ?? this.operatingHours,
      isOpen: isOpen ?? this.isOpen,
      isHalalCertified: isHalalCertified ?? this.isHalalCertified,
      halalCertNumber: halalCertNumber ?? this.halalCertNumber,
      phone: phone ?? this.phone,
      tags: tags ?? this.tags,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      serviceFee: serviceFee ?? this.serviceFee,
      popularItemIds: popularItemIds ?? this.popularItemIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
