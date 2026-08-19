import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../viewmodels/home_viewmodel.dart';
import '../../../models/post_model.dart';
import '../../../models/restaurant_model.dart';
import '../../../Services/google_places_service.dart';
import '../../../Utils/mapbox_config.dart';
import '../../Widgets/app_bottom_nav_bar.dart';
import '../Restaurant/restaurant_details.dart';
import '../Discover/search_results.dart';
import '../Notifications/notifications.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GooglePlacesService _placesService = GooglePlacesService();
  List<Restaurant> _trendingRestaurants = [];
  bool _isLoadingRestaurants = true;

  @override
  void initState() {
    super.initState();
    // Load posts when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeViewModel>(context, listen: false).loadPosts();
      _loadTrendingRestaurants();
    });
  }

  Future<void> _loadTrendingRestaurants() async {
    try {
      setState(() => _isLoadingRestaurants = true);

      final position = await _getCurrentLocation();

      final restaurants = await _placesService.getNearbyRestaurants(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 3000,
        limit: 20,
      );

      // Sort by rating to get "trending" (highest rated)
      restaurants.sort((a, b) {
        final ratingA = a.rating ?? 0;
        final ratingB = b.rating ?? 0;
        return ratingB.compareTo(ratingA);
      });

      setState(() {
        _trendingRestaurants = restaurants.take(4).toList();
        _isLoadingRestaurants = false;
      });
    } catch (e) {
      setState(() => _isLoadingRestaurants = false);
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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: _buildAppBar(theme),
      ),
      body: _buildBody(context, theme),
      bottomNavigationBar: const AppBottomNavBar(selectedIndex: 0),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Image.asset('Assets/logo.png', height: 30),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.search, color: theme.iconTheme.color, size: 28),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchResultsScreen(),
              ),
            );
          },
        ),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notifications')
              .where(
                'userId',
                isEqualTo: FirebaseAuth.instance.currentUser?.uid ?? '',
              )
              .where('isRead', isEqualTo: false)
              .snapshots(),
          builder: (context, snapshot) {
            final unreadCount = snapshot.hasData
                ? snapshot.data!.docs.length
                : 0;

            return Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_none,
                    color: theme.iconTheme.color,
                    size: 28,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(width: 8),
      ],
      backgroundColor: theme.appBarTheme.backgroundColor,
      elevation: 1,
      shadowColor: theme.shadowColor,
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.status == HomeStatus.loading) {
          return Center(child: CircularProgressIndicator());
        }

        if (viewModel.status == HomeStatus.error) {
          return Center(child: Text('Error: ${viewModel.errorMessage}'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Community Posts',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.44,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 20),

              if (viewModel.posts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'No posts yet! Be the first to share.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: viewModel.posts.map((post) {
                    return _buildPostCard(context, post, theme);
                  }).toList(),
                ),

              const SizedBox(height: 32),

              Text(
                'Trending Restaurants',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.44,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 20),

              _isLoadingRestaurants
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFFFF6B35),
                        ),
                      ),
                    )
                  : _trendingRestaurants.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'No restaurants found nearby',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  : Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: _trendingRestaurants.map((restaurant) {
                        return _buildRestaurantCard(
                          context: context,
                          imageUrl: restaurant.photoUrl ?? '',
                          name: restaurant.name,
                          rating:
                              restaurant.rating?.toStringAsFixed(1) ?? 'N/A',
                          distance: restaurant.distance != null
                              ? '${restaurant.distance!.toStringAsFixed(1)} mi'
                              : '',
                          restaurant: restaurant,
                          theme: theme,
                        );
                      }).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPostCard(BuildContext context, Post post, ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.brightness == Brightness.dark
                  ? Colors.grey[800]
                  : Colors.grey[200],
              backgroundImage: post.userImageUrl != null
                  ? NetworkImage(post.userImageUrl!)
                  : null,
              child: post.userImageUrl == null
                  ? Icon(
                      Icons.person,
                      color: theme.iconTheme.color?.withOpacity(0.5),
                    )
                  : null,
            ),
            title: Text(
              post.username,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              post.restaurantName ?? 'General Post',
              style: theme.textTheme.bodyMedium,
            ),
            trailing: post.rating != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(
                        ' ${post.rating}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  )
                : null,
          ),
          if (post.imageUrl != null)
            Image.network(
              post.imageUrl!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 200,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.broken_image),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(post.content, style: theme.textTheme.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 20,
                  color: theme.iconTheme.color,
                ),
                const SizedBox(width: 4),
                Text('${post.likes.length}', style: theme.textTheme.bodySmall),
                const SizedBox(width: 16),
                Icon(Icons.comment, size: 20, color: theme.iconTheme.color),
                const SizedBox(width: 4),
                Text(
                  '${post.comments.length}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantCard({
    required BuildContext context,
    required String imageUrl,
    required String name,
    required String rating,
    required String distance,
    required ThemeData theme,
    Restaurant? restaurant,
  }) {
    return GestureDetector(
      onTap: () {
        if (restaurant != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  RestaurantDetailsScreen(restaurant: restaurant),
            ),
          );
        }
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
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
                      height: 120,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.restaurant,
                        size: 40,
                        color: theme.iconTheme.color,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(rating, style: theme.textTheme.bodySmall),
                      if (distance.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: theme.iconTheme.color?.withOpacity(0.7),
                        ),
                        const SizedBox(width: 2),
                        Text(distance, style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
