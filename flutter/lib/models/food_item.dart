/// food_item.dart
/// Data model representing a food item sold at a campus halal food stall.

import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  final String id;
  final String stallId;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String category;
  final String imageUrl;
  final List<String> tags;
  final bool isAvailable;
  final bool isPopular;
  final bool isHalalCertified;
  final double rating;
  final int totalOrders;
  final int prepTimeMinutes;
  final List<String> ingredients;
  final List<String> allergens;
  final int calories;
  final DateTime? createdAt;

  FoodItem({
    required this.id,
    required this.stallId,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.category,
    required this.imageUrl,
    this.tags = const [],
    this.isAvailable = true,
    this.isPopular = false,
    this.isHalalCertified = true,
    this.rating = 0.0,
    this.totalOrders = 0,
    this.prepTimeMinutes = 10,
    this.ingredients = const [],
    this.allergens = const [],
    this.calories = 0,
    this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).roundToDouble();
  }

  String get formattedPrice => 'RM ${price.toStringAsFixed(2)}';

  String get formattedOriginalPrice =>
      originalPrice != null ? 'RM ${originalPrice!.toStringAsFixed(2)}' : '';

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory FoodItem.fromMap(String id, Map<String, dynamic> map) {
    return FoodItem(
      id: id,
      stallId: map['stallId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: map['originalPrice'] != null
          ? (map['originalPrice']).toDouble()
          : null,
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      isAvailable: map['isAvailable'] ?? true,
      isPopular: map['isPopular'] ?? false,
      isHalalCertified: map['isHalalCertified'] ?? true,
      rating: (map['rating'] ?? 0).toDouble(),
      totalOrders: map['totalOrders'] ?? 0,
      prepTimeMinutes: map['prepTimeMinutes'] ?? 10,
      ingredients: List<String>.from(map['ingredients'] ?? []),
      allergens: List<String>.from(map['allergens'] ?? []),
      calories: map['calories'] ?? 0,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'stallId': stallId,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'category': category,
      'imageUrl': imageUrl,
      'tags': tags,
      'isAvailable': isAvailable,
      'isPopular': isPopular,
      'isHalalCertified': isHalalCertified,
      'rating': rating,
      'totalOrders': totalOrders,
      'prepTimeMinutes': prepTimeMinutes,
      'ingredients': ingredients,
      'allergens': allergens,
      'calories': calories,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  // ---------------------------------------------------------------------------
  // Copy with
  // ---------------------------------------------------------------------------
  FoodItem copyWith({
    String? id,
    String? stallId,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    String? category,
    String? imageUrl,
    List<String>? tags,
    bool? isAvailable,
    bool? isPopular,
    bool? isHalalCertified,
    double? rating,
    int? totalOrders,
    int? prepTimeMinutes,
    List<String>? ingredients,
    List<String>? allergens,
    int? calories,
    DateTime? createdAt,
  }) {
    return FoodItem(
      id: id ?? this.id,
      stallId: stallId ?? this.stallId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      isAvailable: isAvailable ?? this.isAvailable,
      isPopular: isPopular ?? this.isPopular,
      isHalalCertified: isHalalCertified ?? this.isHalalCertified,
      rating: rating ?? this.rating,
      totalOrders: totalOrders ?? this.totalOrders,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      calories: calories ?? this.calories,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
