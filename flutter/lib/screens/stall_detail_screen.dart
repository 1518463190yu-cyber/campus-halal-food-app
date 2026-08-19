/// stall_detail_screen.dart
/// Stall detail page showing banner, info, and food menu.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/stall.dart';
import '../models/food_item.dart';
import '../services/firestore_service.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';
import '../widgets/food_card.dart';
import 'food_detail_screen.dart';
import 'cart_screen.dart';

class StallDetailScreen extends StatefulWidget {
  final Stall stall;
  final String? initialFoodId;

  const StallDetailScreen({
    super.key,
    required this.stall,
    this.initialFoodId,
  });

  @override
  State<StallDetailScreen> createState() => _StallDetailScreenState();
}

class _StallDetailScreenState extends State<StallDetailScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _db = FirestoreService();
  List<FoodItem> _foodItems = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadFoodItems();
    _setStallInfo();
  }

  void _setStallInfo() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.setStallInfo(
      widget.stall.id,
      widget.stall.name,
      widget.stall.serviceFee,
    );
  }

  Future<void> _loadFoodItems() async {
    setState(() => _isLoading = true);
    try {
      final items = await _db.getFoodItems(widget.stall.id);
      setState(() {
        _foodItems = items;
        _isLoading = false;
      });

      // If initial food is specified, open its detail
      if (widget.initialFoodId != null) {
        final food = items.firstWhere((f) => f.id == widget.initialFoodId);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showFoodDetail(food);
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showFoodDetail(FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FoodDetailScreen(food: food),
    );
  }

  List<FoodItem> get _filteredItems {
    if (_selectedCategory == 'all') return _foodItems;
    return _foodItems.where((f) => f.category == _selectedCategory).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isFavorite =
        authProvider.isFavoriteStall(widget.stall.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Banner image
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.stall.bannerUrl.isNotEmpty
                        ? widget.stall.bannerUrl
                        : widget.stall.imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.primary,
                      child: const Icon(Icons.store, color: Colors.white, size: 48),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppColors.error : Colors.white,
                ),
                onPressed: () {
                  authProvider.toggleFavoriteStall(widget.stall.id);
                },
              ),
            ],
          ),

          // Stall info
          SliverToBoxAdapter(
            child: _buildStallInfo(),
          ),

          // Food category filter
          SliverToBoxAdapter(
            child: _buildCategoryFilter(),
          ),

          // Food menu
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingM),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: AppDimens.paddingS,
                  mainAxisSpacing: AppDimens.paddingS,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final food = _filteredItems[index];
                    return FoodCard(
                      food: food,
                      onTap: () => _showFoodDetail(food),
                      onAdd: () {
                        cartProvider.addItem(food);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${food.name} added to cart'),
                            duration: const Duration(seconds: 1),
                            action: SnackBarAction(
                              label: 'View Cart',
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const CartScreen()),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: _filteredItems.length,
                ),
              ),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      // Floating cart button
      floatingActionButton: cartProvider.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              icon: const Icon(Icons.shopping_cart),
              label: Text('View Cart (${cartProvider.itemCount})'),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // ---------------------------------------------------------------------------
  // Stall info section
  // ---------------------------------------------------------------------------
  Widget _buildStallInfo() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.stall.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.stall.isHalalCertified)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingS,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppDimens.radiusS),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, size: 12, color: Colors.white),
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
            ],
          ),
          const SizedBox(height: AppDimens.paddingS),
          Text(
            widget.stall.cuisineType,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          // Rating & info row
          Row(
            children: [
              RatingBarIndicator(
                rating: widget.stall.rating,
                itemBuilder: (context, index) =>
                    const Icon(Icons.star, color: AppColors.star),
                itemCount: 5,
                itemSize: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '${widget.stall.ratingDisplay} (${widget.stall.totalRatings} reviews)',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimens.paddingL),
          // Location & hours
          _buildInfoRow(
            Icons.location_on_outlined,
            widget.stall.fullAddress.isNotEmpty
                ? widget.stall.fullAddress
                : widget.stall.campusName,
          ),
          const SizedBox(height: AppDimens.paddingS),
          _buildInfoRow(
            Icons.access_time,
            '${widget.stall.operatingHours}  |  ${widget.stall.estimatedWaitTime}',
            iconColor: widget.stall.isOpen ? AppColors.success : AppColors.error,
            textColor: widget.stall.isOpen ? AppColors.success : AppColors.error,
          ),
          const SizedBox(height: AppDimens.paddingS),
          if (widget.stall.description.isNotEmpty) ...[
            const Divider(),
            const SizedBox(height: AppDimens.paddingS),
            Text(
              widget.stall.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text,
      {Color? iconColor, Color? textColor}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor ?? AppColors.textSecondary),
        const SizedBox(width: AppDimens.paddingS),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: textColor ?? AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Category filter
  // ---------------------------------------------------------------------------
  Widget _buildCategoryFilter() {
    final categories = [
      {'id': 'all', 'name': 'All', 'icon': '🍽️'},
      {'id': 'rice', 'name': 'Rice', 'icon': '🍚'},
      {'id': 'noodles', 'name': 'Noodles', 'icon': '🍜'},
      {'id': 'roti', 'name': 'Roti', 'icon': '🥖'},
      {'id': 'drinks', 'name': 'Drinks', 'icon': '🥤'},
      {'id': 'dessert', 'name': 'Dessert', 'icon': '🍰'},
    ];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat['id'];
          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = cat['id']!);
            },
            child: Container(
              margin: const EdgeInsets.only(right: AppDimens.paddingS),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingM,
                vertical: AppDimens.paddingS,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textHint.withOpacity(0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(cat['icon']!, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    cat['name']!,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
