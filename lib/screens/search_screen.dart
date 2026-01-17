import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase.dart';
import '../widgets/listing_card.dart';
import 'item_detail_screen.dart';
import '../utils/constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String? _selectedCategory;
  late RealtimeChannel _listingsChannel;

  @override
  void initState() {
    super.initState();
    _setupRealtimeSubscription();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh search results when app comes back to foreground
      if (_searchController.text.isNotEmpty) {
        _performSearch(_searchController.text);
      }
    }
  }

  void _setupRealtimeSubscription() {
    _listingsChannel = supabaseConfig.client
        .channel('search_listings_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'listings',
          callback: (payload) {
            print('Search listings changed: ${payload.eventType}');
            // Only refresh if there's an active search
            if (_searchController.text.isNotEmpty) {
              _performSearch(_searchController.text);
            }
          },
        )
        .subscribe();
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty && _selectedCategory == null) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      // Build query with proper chaining
      dynamic queryBuilder = supabaseConfig.client
          .from('listings')
          .select('*, profiles(name, email, phone_number), looking_for');

      // Apply category filter if selected
      if (_selectedCategory != null) {
        queryBuilder = queryBuilder.eq('category', _selectedCategory!);
      }

      // Apply search filter if query is not empty
      if (query.isNotEmpty) {
        queryBuilder = queryBuilder.or('title.ilike.%$query%,description.ilike.%$query%');
      }

      // Apply ordering
      queryBuilder = queryBuilder.order('created_at', ascending: false);

      final data = await queryBuilder;
      setState(() {
        _searchResults = List<Map<String, dynamic>>.from(data);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search error: $error')),
        );
      }
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _onCategoryChanged(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _performSearch(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    _performSearch('');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _listingsChannel.unsubscribe();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blueAccent, Colors.lightBlueAccent],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white.withOpacity(0.1),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Search Listings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by title or description...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[400]),
                              onPressed: _clearSearch,
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      _performSearch(value);
                    },
                  ),
                ),
              ),

              // Category Filter Chips
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => _onCategoryChanged(null),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedCategory == null ? Colors.lightBlueAccent : Colors.lightBlueAccent.withOpacity(0.6),
                        foregroundColor: _selectedCategory == null ? Colors.white : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: _selectedCategory == null ? 4 : 2,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('All'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (_selectedCategory == AppConstants.categoryGift) {
                          _onCategoryChanged(null);
                        } else {
                          _onCategoryChanged(AppConstants.categoryGift);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedCategory == AppConstants.categoryGift ? Colors.lightGreenAccent : Colors.lightGreenAccent.withOpacity(0.6),
                        foregroundColor: _selectedCategory == AppConstants.categoryGift ? Colors.white : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: _selectedCategory == AppConstants.categoryGift ? 4 : 2,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('Gift'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (_selectedCategory == AppConstants.categorySwap) {
                          _onCategoryChanged(null);
                        } else {
                          _onCategoryChanged(AppConstants.categorySwap);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedCategory == AppConstants.categorySwap ? Colors.orangeAccent : Colors.orangeAccent.withOpacity(0.6),
                        foregroundColor: _selectedCategory == AppConstants.categorySwap ? Colors.white : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: _selectedCategory == AppConstants.categorySwap ? 4 : 2,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('Swap'),
                    ),
                  ],
                ),
              ),

              // Results Count
              if (_searchController.text.isNotEmpty || _selectedCategory != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_searchResults.length} result${_searchResults.length != 1 ? 's' : ''} found',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: _clearSearch,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Clear all',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

              // Results Grid or Loading/Empty State
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _isSearching
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('Searching...'),
                              ],
                            ),
                          )
                        : _searchResults.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 80,
                                      color: Colors.grey[300],
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      _searchController.text.isEmpty && _selectedCategory == null
                                          ? 'Start typing to search listings'
                                          : 'No results found',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 10),
                                    if (_searchController.text.isNotEmpty || _selectedCategory != null)
                                      Text(
                                        'Try different keywords or remove filters',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[500],
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () => _performSearch(_searchController.text),
                                child: GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.75,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemCount: _searchResults.length,
                                  itemBuilder: (context, index) {
                                    final listing = _searchResults[index];
                                    return ListingCard(
                                      listing: listing,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ItemDetailScreen(listing: listing),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}