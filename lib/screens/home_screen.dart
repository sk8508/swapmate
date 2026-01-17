import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase.dart';
import '../widgets/listing_card.dart';
import 'add_listing_screen.dart';
import 'item_detail_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> _listings = [];
  bool _isLoading = true;
  String? _selectedCategory;
  late RealtimeChannel _listingsChannel;

  @override
  void initState() {
    super.initState();
    _fetchListings();
    _setupRealtimeSubscription();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _listingsChannel.unsubscribe();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes back to foreground
      _fetchListings();
    }
  }

  void _setupRealtimeSubscription() {
    _listingsChannel = supabaseConfig.client
        .channel('listings_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'listings',
          callback: (payload) {
            print('Listings changed: ${payload.eventType}');
            _fetchListings(); // Refresh data when listings table changes
          },
        )
        .subscribe();
  }

// In the _fetchListings() method, update the query to include phone_number:
Future<void> _fetchListings() async {
  setState(() => _isLoading = true);
  
  try {
    // Build query with proper chaining
    dynamic query = supabaseConfig.client
        .from('listings')
        .select('*, profiles(name, email, phone_number), looking_for');
    
    // Apply category filter if selected
    if (_selectedCategory != null) {
      query = query.eq('category', _selectedCategory!);
    }

    // Apply ordering
    query = query.order('created_at', ascending: false);

    final data = await query;
    setState(() {
      _listings = List<Map<String, dynamic>>.from(data);
    });
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching listings: $error')),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

  void _onCategorySelected(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _fetchListings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Row(
          children: [
            const Icon(Icons.swap_horiz, color: Colors.blue),
            const SizedBox(width: 8),
            const Text(
              'Swapmate',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.grey.shade50],
          ),
        ),
        child: Column(
          children: [
            // Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to Swapmate!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Discover amazing items to gift or swap',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Category Filter with better styling
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () => _onCategorySelected(null),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedCategory == null ? Colors.lightBlueAccent : Colors.lightBlueAccent.withOpacity(0.6),
                            foregroundColor: _selectedCategory == null ? Colors.white : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: _selectedCategory == null ? 4 : 2,
                          ),
                          child: const Text('All'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_selectedCategory == AppConstants.categoryGift) {
                              _onCategorySelected(null);
                            } else {
                              _onCategorySelected(AppConstants.categoryGift);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedCategory == AppConstants.categoryGift ? Colors.lightGreenAccent : Colors.lightGreenAccent.withOpacity(0.6),
                            foregroundColor: _selectedCategory == AppConstants.categoryGift ? Colors.white : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: _selectedCategory == AppConstants.categoryGift ? 4 : 2,
                          ),
                          child: const Text('Gift'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_selectedCategory == AppConstants.categorySwap) {
                              _onCategorySelected(null);
                            } else {
                              _onCategorySelected(AppConstants.categorySwap);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedCategory == AppConstants.categorySwap ? Colors.orangeAccent : Colors.orangeAccent.withOpacity(0.6),
                            foregroundColor: _selectedCategory == AppConstants.categorySwap ? Colors.white : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: _selectedCategory == AppConstants.categorySwap ? 4 : 0,
                          ),
                          child: const Text('Swap'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Listings Grid
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Loading listings...'),
                        ],
                      ),
                    )
                  : _listings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No listings available',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Be the first to add an item!',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchListings,
                          child: GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.75,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: _listings.length,
                            itemBuilder: (context, index) {
                              final listing = _listings[index];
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
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.lightBlue],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddListingScreen()),
            ).then((_) => _fetchListings());
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}