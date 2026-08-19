import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;
import '../../../Utils/mapbox_config.dart';
import '../../../Services/google_places_service.dart';
import '../../../models/restaurant_model.dart';
import '../Restaurant/restaurant_details.dart';

class MapScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const MapScreen({super.key, this.initialLatitude, this.initialLongitude});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MapboxMap? mapboxMap;
  final GooglePlacesService _placesService = GooglePlacesService();
  List<Restaurant> _restaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  bool _isLoading = true;
  Restaurant? _selectedRestaurant;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
    _searchController.addListener(_filterRestaurants);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterRestaurants() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredRestaurants = _restaurants;
      } else {
        _filteredRestaurants = _restaurants
            .where((r) => r.name.toLowerCase().contains(query))
            .toList();
      }
      _selectedRestaurant = _filteredRestaurants.isNotEmpty
          ? _filteredRestaurants.first
          : null;
    });

    // Update markers
    if (mapboxMap != null) {
      _addRestaurantMarkers();
    }
  }

  Future<void> _loadRestaurants() async {
    try {
      setState(() => _isLoading = true);

      // Use initial coordinates if provided, otherwise get current location
      final geo.Position position;
      if (widget.initialLatitude != null && widget.initialLongitude != null) {
        position = geo.Position(
          latitude: widget.initialLatitude!,
          longitude: widget.initialLongitude!,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      } else {
        position = await _getCurrentLocation();
      }

      // Fetch nearby restaurants
      final restaurants = await _placesService.getNearbyRestaurants(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 5000,
        limit: 20,
      );

      // Set camera to center on location
      mapboxMap?.setCamera(
        CameraOptions(
          center: Point(
            coordinates: Position(position.longitude, position.latitude),
          ),
          zoom: 14.0,
        ),
      );

      setState(() {
        _restaurants = restaurants;
        _filteredRestaurants = restaurants;
        _selectedRestaurant = restaurants.isNotEmpty ? restaurants.first : null;
        _isLoading = false;
      });

      // Add markers after loading
      if (mapboxMap != null) {
        _addRestaurantMarkers();
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<geo.Position> _getCurrentLocation() async {
    bool serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Use default location (San Francisco)
      return geo.Position(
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

    geo.LocationPermission permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
    }

    if (permission == geo.LocationPermission.denied ||
        permission == geo.LocationPermission.deniedForever) {
      // Use default location
      return geo.Position(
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

    return await geo.Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          // Mapbox Map
          MapWidget(
            key: const ValueKey("mapWidget"),
            styleUri: MapboxStyles.STANDARD,
            cameraOptions: CameraOptions(
              center: Point(
                coordinates: Position(
                  MapboxConfig.defaultLongitude,
                  MapboxConfig.defaultLatitude,
                ),
              ),
              zoom: MapboxConfig.defaultZoom,
            ),
            onMapCreated: _onMapCreated,
          ),
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
              ),
            ),
          // UI Elements
          if (!_isLoading) ...[
            _buildTopUI(context, theme),
            if (_selectedRestaurant != null) _buildBottomCard(context, theme),
          ],
        ],
      ),
    );
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    this.mapboxMap = mapboxMap;
    if (_restaurants.isNotEmpty) {
      _addRestaurantMarkers();
    }
  }

  Future<void> _addRestaurantMarkers() async {
    if (mapboxMap == null || _filteredRestaurants.isEmpty) return;

    try {
      final pointAnnotationManager = await mapboxMap!.annotations
          .createPointAnnotationManager();

      final annotations = _filteredRestaurants.map((restaurant) {
        return PointAnnotationOptions(
          geometry: Point(
            coordinates: Position(restaurant.longitude, restaurant.latitude),
          ),
          iconImage: 'restaurant-15',
          iconSize: 1.5,
          iconColor: 0xFFFF6B35,
        );
      }).toList();

      await pointAnnotationManager.createMulti(annotations);
    } catch (e) {}
  }

  Widget _buildTopUI(BuildContext context, ThemeData theme) {
    return Positioned(
      top: 40,
      left: 16,
      right: 16,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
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
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Search restaurants...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.hintColor,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: theme.iconTheme.color),
                  onPressed: _loadRestaurants,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.location_on, color: Colors.white, size: 16),
            label: const Text(
              'Near Me',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
            onPressed: () {
              Navigator.pushNamed(context, '/near_me');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
              shape: const StadiumBorder(),
              elevation: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCard(BuildContext context, ThemeData theme) {
    if (_selectedRestaurant == null) return const SizedBox.shrink();

    final restaurant = _selectedRestaurant!;

    return Positioned(
      left: 16,
      right: 16,
      bottom: 32,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Image
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: restaurant.photoUrl != null
                  ? Image.network(
                      restaurant.photoUrl!,
                      height: 144,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderImage(theme);
                      },
                    )
                  : _buildPlaceholderImage(theme),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (restaurant.rating != null) ...[
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              restaurant.rating!.toStringAsFixed(1),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              ' • ',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.disabledColor,
                              ),
                            ),
                          ],
                          Flexible(
                            child: Text(
                              restaurant.category,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.brightness == Brightness.dark
                                    ? Colors.white70
                                    : Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (restaurant.distance != null) ...[
                            Text(
                              ' • ',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.disabledColor,
                              ),
                            ),
                            Text(
                              '${restaurant.distance!.toStringAsFixed(1)} mi',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.brightness == Brightness.dark
                                    ? Colors.white70
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RestaurantDetailsScreen(restaurant: restaurant),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage(ThemeData theme) {
    return Container(
      height: 144,
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(Icons.restaurant, size: 64, color: theme.iconTheme.color),
    );
  }
}
