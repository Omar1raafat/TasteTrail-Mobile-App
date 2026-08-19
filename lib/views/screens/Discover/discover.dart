import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../Services/google_places_service.dart';
import '../../../models/restaurant_model.dart';
import '../../../Utils/mapbox_config.dart';
import '../../Widgets/app_bottom_nav_bar.dart';
import 'search_results.dart';
import 'map.dart';
import '../Restaurant/restaurant_details.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final GooglePlacesService _placesService = GooglePlacesService();
  List<Restaurant> _topRatedRestaurants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopRatedRestaurants();
  }

  Future<void> _loadTopRatedRestaurants() async {
    try {
      setState(() => _isLoading = true);

      final position = await _getCurrentLocation();

      final restaurants = await _placesService.getNearbyRestaurants(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 5000,
        limit: 20,
      );

      // Sort by rating (highest first)
      restaurants.sort((a, b) {
        final ratingA = a.rating ?? 0;
        final ratingB = b.rating ?? 0;
        return ratingB.compareTo(ratingA);
      });

      setState(() {
        _topRatedRestaurants = restaurants.take(5).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Position(
        latitude: MapboxConfig.defaultLatitude,
        longitude: MapboxConfig.defaultLongitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return Position(
        latitude: MapboxConfig.defaultLatitude,
        longitude: MapboxConfig.defaultLongitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _buildSearchBar(theme),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Near Me Button
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MapScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Near Me',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Discover restaurants around you',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildSection(
              context,
              'Recent Searches',
              _buildRecentSearchChips(context, theme),
              theme,
            ),
            _buildSection(
              context,
              'Trending Cuisines',
              _buildCuisineGrid(theme),
              theme,
            ),
            _buildSection(
              context,
              'Popular Dishes',
              _buildPopularDishes(theme),
              theme,
            ),
            _buildSection(
              context,
              'Top Rated Near You',
              _buildTopRatedList(theme),
              theme,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(selectedIndex: 1),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Builder(
      builder: (BuildContext context) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchResultsScreen(),
              ),
            );
          },
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color:
                  theme.inputDecorationTheme.fillColor ??
                  const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Icon(Icons.search, color: theme.iconTheme.color),
                const SizedBox(width: 12),
                Text(
                  'Search restaurants, dishes...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    Widget content,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: title == 'Recent Searches'
                  ? theme.disabledColor
                  : theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildRecentSearchChips(BuildContext context, ThemeData theme) {
    final searches = ['Burgers', 'Sushi', 'Italian', 'Pizza'];
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: searches.map((search) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SearchResultsScreen(initialQuery: search),
              ),
            );
          },
          child: Chip(
            label: Text(
              search,
              style: TextStyle(
                color: theme.brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
              ),
            ),
            backgroundColor: theme.cardColor,
            side: BorderSide.none,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCuisineGrid(ThemeData theme) {
    final cuisines = [
      {'name': 'Italian', 'icon': '🍝'},
      {'name': 'Japanese', 'icon': '🍣'},
      {'name': 'Mexican', 'icon': '🌮'},
      {'name': 'Chinese', 'icon': '🥡'},
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.5,
      ),
      itemCount: cuisines.length,
      itemBuilder: (context, index) {
        final cuisine = cuisines[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SearchResultsScreen(initialQuery: cuisine['name']!),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(cuisine['icon']!, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text(
                    cuisine['name']!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopularDishes(ThemeData theme) {
    final dishes = [
      {
        'name': 'Burger',
        'image':
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      },
      {
        'name': 'Pizza',
        'image':
            'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400',
      },
      {
        'name': 'Sushi',
        'image':
            'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
      },
    ];
    return SizedBox(
      height: 156,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dishes.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final dish = dishes[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SearchResultsScreen(initialQuery: dish['name']!),
                ),
              );
            },
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Image.network(
                    dish['image']!,
                    width: 128,
                    height: 128,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 128,
                        height: 128,
                        color: theme.disabledColor.withOpacity(0.2),
                        child: Icon(
                          Icons.restaurant,
                          size: 48,
                          color: theme.disabledColor,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(dish['name']!, style: theme.textTheme.bodyMedium),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopRatedList(ThemeData theme) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
        ),
      );
    }

    if (_topRatedRestaurants.isEmpty) {
      return Center(
        child: Text(
          'No restaurants found nearby',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _topRatedRestaurants.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final restaurant = _topRatedRestaurants[index];
        return _buildRestaurantCard(restaurant, theme);
      },
    );
  }

  Widget _buildRestaurantCard(Restaurant restaurant, ThemeData theme) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                RestaurantDetailsScreen(restaurant: restaurant),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: restaurant.photoUrl != null
                  ? Image.network(
                      restaurant.photoUrl!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.restaurant,
                            size: 40,
                            color: theme.iconTheme.color,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 100,
                      height: 100,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.restaurant,
                        size: 40,
                        color: theme.iconTheme.color,
                      ),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      restaurant.category,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white70
                            : const Color(0xFF697282),
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          restaurant.rating?.toStringAsFixed(1) ?? 'N/A',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
