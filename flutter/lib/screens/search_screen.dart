/// search_screen.dart
/// Search screen for finding stalls and food items.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/stall.dart';
import '../models/food_item.dart';
import '../utils/constants.dart';
import '../widgets/stall_card.dart';
import '../widgets/food_card.dart';
import 'stall_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FirestoreService _db = FirestoreService();
  late TabController _tabController;

  List<Stall> _stallResults = [];
  List<FoodItem> _foodResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  final List<String> _recentSearches = [
    'Nasi Lemak',
    'Roti Canai',
    'Teh Tarik',
    'Mee Goreng',
  ];

  final List<String> _popularSearches = [
    'Nasi Lemak',
    'Roti Canai',
    'Char Kway Teow',
    'Teh Tarik',
    'Mee Goreng',
    'Ayam Rice',
    'Biryani',
    'Laksa',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------
  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final stalls = await _db.searchStalls(query);
      final foods = await _db.searchFoodItems(query);

      setState(() {
        _stallResults = stalls;
        _foodResults = foods;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search food, stalls, cuisine...',
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppDimens.paddingM,
                vertical: AppDimens.paddingS,
              ),
            ),
            onSubmitted: _performSearch,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_searchController.text.isNotEmpty) {
                _performSearch(_searchController.text);
              }
            },
            child: const Text('Search'),
          ),
        ],
        bottom: _hasSearched
            ? TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'Food (${_foodResults.length})'),
                  Tab(text: 'Stalls (${_stallResults.length})'),
                ],
              )
            : null,
      ),
      body: _hasSearched
          ? _isLoading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFoodResults(),
                    _buildStallResults(),
                  ],
                )
          : _buildSearchSuggestions(),
    );
  }

  // ---------------------------------------------------------------------------
  // Search suggestions (before searching)
  // ---------------------------------------------------------------------------
  Widget _buildSearchSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent searches
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _recentSearches.clear());
                  },
                  child: const Text('Clear'),
                ),
              ],
            ),
            Wrap(
              spacing: AppDimens.paddingS,
              children: _recentSearches.map((search) {
                return ActionChip(
                  label: Text(search),
                  onPressed: () {
                    _searchController.text = search;
                    _performSearch(search);
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: AppDimens.paddingL),
          // Popular searches
          const Text(
            'Popular Searches',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          Wrap(
            spacing: AppDimens.paddingS,
            runSpacing: AppDimens.paddingS,
            children: _popularSearches.map((search) {
              return ActionChip(
                label: Text(search),
                avatar: const Icon(Icons.trending_up, size: 16),
                onPressed: () {
                  _searchController.text = search;
                  _performSearch(search);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppDimens.paddingL),
          // Categories
          const Text(
            'Browse by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1,
              crossAxisSpacing: AppDimens.paddingS,
              mainAxisSpacing: AppDimens.paddingS,
            ),
            itemCount: FoodCategories.categories.length,
            itemBuilder: (context, index) {
              final cat = FoodCategories.categories[index];
              return GestureDetector(
                onTap: () {
                  _searchController.text = cat['name'];
                  _performSearch(cat['name']);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(cat['icon'], style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(
                        cat['name'],
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Food results
  // ---------------------------------------------------------------------------
  Widget _buildFoodResults() {
    if (_foodResults.isEmpty) {
      return _buildNoResults('No food items found');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      itemCount: _foodResults.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.paddingS),
          child: FoodCard(
            food: _foodResults[index],
            isHorizontal: true,
            onTap: () async {
              final stall = await _db.getStall(_foodResults[index].stallId);
              if (stall != null && mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StallDetailScreen(
                      stall: stall,
                      initialFoodId: _foodResults[index].id,
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Stall results
  // ---------------------------------------------------------------------------
  Widget _buildStallResults() {
    if (_stallResults.isEmpty) {
      return _buildNoResults('No stalls found');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      itemCount: _stallResults.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.paddingS),
          child: StallCard(
            stall: _stallResults[index],
            isHorizontal: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StallDetailScreen(stall: _stallResults[index]),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // No results
  // ---------------------------------------------------------------------------
  Widget _buildNoResults(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: AppColors.textHint),
          const SizedBox(height: AppDimens.paddingM),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          const Text(
            'Try different keywords',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
