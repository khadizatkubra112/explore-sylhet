import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_colors.dart';
import '../widget/home_components.dart';

import 'place_details_page.dart';
import 'budget_calculator_page.dart';
import 'favorites_page.dart';
import 'profile_page.dart';
import 'reviews_page.dart';
import 'trip_planner_page.dart';
import 'my_trips_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;

  String selectedCategory = 'All';
  String searchText = '';

  bool isLoading = true;
  String? loadError;

  final Set<int> favorites = {};
  List<Map<String, dynamic>> places = [];

  final List<String> categories = [
    'All',
    'Nature',
    'Forest',
    'River',
    'Waterfall',
    'Tea Garden',
  ];

  @override
  void initState() {
    super.initState();
    fetchPlaces();
  }

  // LOAD PLACES
  Future<void> fetchPlaces() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final data = await supabase.from('places').select();

      if (!mounted) return;

      setState(() {
        places = data
            .where(
              (item) => !item['name'].toString().toLowerCase().contains(
                'madhabkunda',
              ),
            )
            .map<Map<String, dynamic>>((item) {
              final isTanguar = item['name'].toString().toLowerCase().contains(
                'tanguar',
              );

              return {
                ...item,
                'image': isTanguar
                    ? 'assets/images/tanguar.jpg'
                    : item['image_path'],
                'bestTime': item['best_time'],
                'rating': item['rating'] ?? 0,
                'icon': Icons.place,
                'color': const Color(0xFFE4D9F5),
              };
            })
            .toList();

        isLoading = false;
      });

      await loadFavorites();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString();
      });
    }
  }

  // LOAD FAVORITES
  Future<void> loadFavorites() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('favorites')
          .select('place_id')
          .eq('user_id', user.id);

      if (!mounted) return;

      setState(() {
        favorites.clear();

        for (final item in data) {
          favorites.add((item['place_id'] as num).toInt());
        }
      });
    } catch (e) {
      debugPrint('Favorites error: $e');
    }
  }

  // ADD / REMOVE FAVORITE
  Future<void> toggleFavorite(Map<String, dynamic> place) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    final placeId = (place['id'] as num).toInt();
    final isFavorite = favorites.contains(placeId);

    try {
      if (isFavorite) {
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('place_id', placeId);

        if (!mounted) return;

        setState(() => favorites.remove(placeId));
        showMessage('Removed from favorites.');
      } else {
        await supabase.from('favorites').insert({
          'user_id': user.id,
          'place_id': placeId,
        });

        if (!mounted) return;

        setState(() => favorites.add(placeId));
        showMessage('Added to favorites!');
      }
    } catch (e) {
      showMessage('Favorite error: $e');
    }
  }

  // SEARCH AND CATEGORY FILTER
  List<Map<String, dynamic>> get filteredPlaces {
    return places.where((place) {
      final categoryMatch =
          selectedCategory == 'All' || place['category'] == selectedCategory;

      final searchMatch = place['name'].toString().toLowerCase().contains(
        searchText.toLowerCase(),
      );

      return categoryMatch && searchMatch;
    }).toList();
  }

  String get userName {
    return supabase.auth.currentUser?.userMetadata?['full_name']?.toString() ??
        'Traveler';
  }

  // SHOW MESSAGE
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // NAVIGATION
  void openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void showPlaceDetails(Map<String, dynamic> place) {
    openPage(PlaceDetailsPage(place: place));
  }

  // LOGOUT
  Future<void> logout() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // QUICK ACTIONS
  Widget buildQuickAction(IconData icon, String title, Color color) {
    return HomeQuickAction(
      icon: icon,
      title: title,
      color: color,
      onTap: () {
        switch (title) {
          case 'Map':
            showMessage('Map feature coming soon!');
            break;
          case 'Budget':
            openPage(const BudgetCalculatorPage());
            break;
          case 'Favorites':
            openPage(const FavoritesPage());
            break;
          case 'Reviews':
            openPage(const ReviewsPage());
            break;
          case 'Trip Planner':
            openPage(const TripPlannerPage());
            break;
          case 'My Trips':
            openPage(const MyTripsPage());
            break;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.explore, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text(
              'Explore Sylhet',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => showMessage('No notifications yet.'),
            icon: const Icon(Icons.notifications_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                openPage(const ProfilePage());
              } else if (value == 'logout') {
                logout();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('My Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GREETING
              Text(
                'Hello, $userName 👋',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ready to explore the beauty of Sylhet?',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 20),

              // SEARCH
              TextField(
                onChanged: (value) {
                  setState(() => searchText = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search destinations...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const DiscoverBanner(),
              const SizedBox(height: 25),

              const Text(
                'Plan Your Trip',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),

              // QUICK ACTIONS - ROW 1
              Row(
                children: [
                  buildQuickAction(
                    Icons.map_outlined,
                    'Map',
                    const Color(0xFFE8DDF3),
                  ),
                  const SizedBox(width: 10),
                  buildQuickAction(
                    Icons.calculate_outlined,
                    'Budget',
                    const Color(0xFFF5E5D9),
                  ),
                  const SizedBox(width: 10),
                  buildQuickAction(
                    Icons.favorite_outline,
                    'Favorites',
                    const Color(0xFFF7DFE8),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // QUICK ACTIONS - ROW 2
              Row(
                children: [
                  buildQuickAction(
                    Icons.rate_review_outlined,
                    'Reviews',
                    const Color(0xFFE8DDF3),
                  ),
                  const SizedBox(width: 10),
                  buildQuickAction(
                    Icons.luggage_outlined,
                    'Trip Planner',
                    const Color(0xFFF5E5D9),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // MY TRIPS
              Row(
                children: [
                  buildQuickAction(
                    Icons.card_travel,
                    'My Trips',
                    const Color(0xFFE2EEDC),
                  ),
                  const Spacer(),
                  const Expanded(child: SizedBox()),
                ],
              ),
              const SizedBox(height: 28),

              // POPULAR DESTINATIONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Destinations',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${filteredPlaces.length} places',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (loadError != null)
                Center(
                  child: Column(
                    children: [
                      const Text('Could not load destinations.'),
                      const SizedBox(height: 8),
                      SelectableText(
                        loadError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                      ElevatedButton(
                        onPressed: fetchPlaces,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              else ...[
                // CATEGORY FILTER
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((category) {
                      final selected = selectedCategory == category;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          selectedColor: AppColors.primary.withValues(
                            alpha: 0.2,
                          ),
                          onSelected: (_) {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                if (filteredPlaces.isEmpty)
                  const Center(child: Text('No destinations found.'))
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth > 650 ? 3 : 2;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredPlaces.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (_, index) {
                          final place = filteredPlaces[index];
                          final placeId = (place['id'] as num).toInt();

                          return DestinationCard(
                            place: place,
                            isFavorite: favorites.contains(placeId),
                            onTap: () => showPlaceDetails(place),
                            onFavorite: () => toggleFavorite(place),
                          );
                        },
                      );
                    },
                  ),
              ],

              const SizedBox(height: 25),
              const JourneyBanner(),
            ],
          ),
        ),
      ),
    );
  }
}
