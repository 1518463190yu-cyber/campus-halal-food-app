/// home_screen.dart
/// Main home screen with carousel banners, categories, and popular stalls.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/firestore_service.dart';
import '../models/stall.dart';
import '../models/food_item.dart';
import '../utils/constants.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/category_chip.dart';
import '../widgets/stall_card.dart';
import '../widgets/food_card.dart';
import 'stall_list_screen.dart';
import 'stall_detail_screen.dart';
import 'search_screen.dart';
import 'cart_screen.dart';
import 'rewards_screen.dart';
import 'profile_screen.dart';
import 'coupons_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final FirestoreService _db = FirestoreService();

  String _selectedCategory = 'all';
  List<Stall> _stalls = [];
  List<FoodItem> _popularFoods = [];
  List<Map<String, dynamic>> _banners = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final campusId = authProvider.user?.campusId;

      final stalls = await _db.getStalls(campusId: campusId);
      final foods = await _db.getPopularFood();
      final banners = await _db.getBanners();

      setState(() {
        _stalls = stalls;
        _popularFoods = foods;
        _banners = banners;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Navigation handler
  // ---------------------------------------------------------------------------
  void _onNavTap(int index) {
    setState(() => _currentIndex = index);

    switch (index) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ).then((_) => setState(() => _currentIndex = 0));
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ).then((_) => setState(() => _currentIndex = 0));
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RewardsScreen()),
        ).then((_) => setState(() => _currentIndex = 0));
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ).then((_) => setState(() => _currentIndex = 0));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      body: _buildBody(user),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        cartItemCount: cartProvider.itemCount,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Body
  // ---------------------------------------------------------------------------
  Widget _buildBody(user) {
    return CustomScrollView(
      slivers: [
        // App bar
        SliverAppBar(
          pinned: false,
          floating: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Campus info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Deliver to',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on,
                                        color: Colors.white, size: 16),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        user?.campusName ?? 'Select Campus',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Loyalty points badge
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RewardsScreen()),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingM,
                                vertical: AppDimens.paddingS,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(
                                    AppDimens.radiusRound),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.stars,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${user?.loyaltyPoints ?? 0}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Content
        if (_isLoading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingM,
                    vertical: AppDimens.paddingM,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.textHint),
                      SizedBox(width: AppDimens.paddingS),
                      Text(
                        'Search for food or stalls...',
                        style: TextStyle(color: AppColors.textHint),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Banner carousel
          if (_banners.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildBannerCarousel(),
            ),

          // Categories
          SliverToBoxAdapter(
            child: _buildCategories(),
          ),

          // Popular stalls
          if (_stalls.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Popular Stalls',
                'See all',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StallListScreen()),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingM),
                  itemCount: _stalls.take(10).length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 280,
                      margin: const EdgeInsets.only(right: AppDimens.paddingM),
                      child: StallCard(
                        stall: _stalls[index],
                        isHorizontal: true,
                        onTap: () => _navigateToStall(_stalls[index]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // Popular foods
          if (_popularFoods.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Popular Now',
                'See all',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StallListScreen()),
                ),
              ),
            ),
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
                    return FoodCard(
                      food: _popularFoods[index],
                      onTap: () => _navigateToFood(_popularFoods[index]),
                    );
                  },
                  childCount: _popularFoods.length,
                ),
              ),
            ),
          ],

          // Coupons banner
          SliverToBoxAdapter(
            child: _buildCouponBanner(),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Banner carousel
  // ---------------------------------------------------------------------------
  Widget _buildBannerCarousel() {
    return CarouselSlider(
      options: CarouselOptions(
        height: 160,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.92,
        autoPlayInterval: const Duration(seconds: 4),
      ),
      items: _banners.map((banner) {
        return GestureDetector(
          onTap: () {
            // Navigate based on banner type
            if (banner['type'] == 'coupon') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CouponsScreen()),
              );
            } else if (banner['stallId'] != null) {
              _navigateToStallById(banner['stallId']);
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusL),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusL),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: banner['imageUrl'] ?? '',
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.primary,
                      child: const Icon(Icons.image, color: Colors.white),
                    ),
                  ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Text
                  Positioned(
                    bottom: AppDimens.paddingM,
                    left: AppDimens.paddingM,
                    right: AppDimens.paddingM,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          banner['title'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (banner['subtitle'] != null)
                          Text(
                            banner['subtitle'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------
  Widget _buildCategories() {
    return SizedBox(
      height: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimens.paddingM,
              vertical: AppDimens.paddingS,
            ),
            child: Text(
              'Categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingM),
              itemCount: FoodCategories.categories.length,
              itemBuilder: (context, index) {
                final cat = FoodCategories.categories[index];
                final isSelected = _selectedCategory == cat['id'];
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = cat['id']);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StallListScreen(
                          category: cat['id'],
                          categoryName: cat['name'],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: AppDimens.paddingS),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(AppDimens.radiusM),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textHint.withOpacity(0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              cat['icon'],
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat['name'],
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section header
  // ---------------------------------------------------------------------------
  Widget _buildSectionHeader(String title, String actionText, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: AppDimens.paddingS,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionText,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Coupon banner
  // ---------------------------------------------------------------------------
  Widget _buildCouponBanner() {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CouponsScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.accentDark],
            ),
            borderRadius: BorderRadius.circular(AppDimens.radiusL),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_offer, color: Colors.white, size: 40),
              const SizedBox(width: AppDimens.paddingM),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Claim Your Coupons',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Save up to 50% on your next order!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Navigation helpers
  // ---------------------------------------------------------------------------
  void _navigateToStall(Stall stall) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StallDetailScreen(stall: stall),
      ),
    );
  }

  void _navigateToStallById(String stallId) async {
    final stall = await _db.getStall(stallId);
    if (stall != null && mounted) {
      _navigateToStall(stall);
    }
  }

  void _navigateToFood(FoodItem food) async {
    final stall = await _db.getStall(food.stallId);
    if (stall != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StallDetailScreen(
            stall: stall,
            initialFoodId: food.id,
          ),
        ),
      );
    }
  }
}
