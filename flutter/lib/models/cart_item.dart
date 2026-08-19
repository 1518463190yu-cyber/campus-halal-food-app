/// cart_item.dart
/// Data model representing an item in the user's shopping cart.

class CartItem {
  final String foodId;
  final String stallId;
  final String stallName;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String? notes;
  final List<String> selectedAddons;
  final double addonPrice;

  CartItem({
    required this.foodId,
    required this.stallId,
    required this.stallName,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.quantity = 1,
    this.notes,
    this.selectedAddons = const [],
    this.addonPrice = 0,
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  double get unitPrice => price + addonPrice;

  double get totalPrice => unitPrice * quantity;

  String get formattedPrice => 'RM ${unitPrice.toStringAsFixed(2)}';

  String get formattedTotalPrice => 'RM ${totalPrice.toStringAsFixed(2)}';

  // ---------------------------------------------------------------------------
  // JSON Serialization
  // ---------------------------------------------------------------------------
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      foodId: map['foodId'] ?? '',
      stallId: map['stallId'] ?? '',
      stallName: map['stallName'] ?? '',
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      notes: map['notes'],
      selectedAddons: List<String>.from(map['selectedAddons'] ?? []),
      addonPrice: (map['addonPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'stallId': stallId,
      'stallName': stallName,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'notes': notes,
      'selectedAddons': selectedAddons,
      'addonPrice': addonPrice,
    };
  }

  CartItem copyWith({
    String? foodId,
    String? stallId,
    String? stallName,
    String? name,
    String? imageUrl,
    double? price,
    int? quantity,
    String? notes,
    List<String>? selectedAddons,
    double? addonPrice,
  }) {
    return CartItem(
      foodId: foodId ?? this.foodId,
      stallId: stallId ?? this.stallId,
      stallName: stallName ?? this.stallName,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      addonPrice: addonPrice ?? this.addonPrice,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.foodId == foodId &&
        other.stallId == stallId &&
        other.notes == notes;
  }

  @override
  int get hashCode => foodId.hashCode ^ stallId.hashCode ^ (notes?.hashCode ?? 0);
}
