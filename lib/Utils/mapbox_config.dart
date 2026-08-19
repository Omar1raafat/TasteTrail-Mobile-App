import 'package:flutter_dotenv/flutter_dotenv.dart';

class MapboxConfig {
  // Mapbox Access Token
  // Get your free token at: https://account.mapbox.com/access-tokens/
  // Free tier: 50,000 map loads per month
  static String get accessToken => dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';


  // Default map style
  static const String mapStyle = 'mapbox://styles/mapbox/streets-v12';

  // Alternative styles you can use:
  // - 'mapbox://styles/mapbox/light-v11' (Light theme)
  // - 'mapbox://styles/mapbox/dark-v11' (Dark theme)
  // - 'mapbox://styles/mapbox/satellite-v9' (Satellite)
  // - 'mapbox://styles/mapbox/outdoors-v12' (Outdoors)

  // Default camera position (San Francisco)
  static const double defaultLatitude = 37.7749;
  static const double defaultLongitude = -122.4194;
  static const double defaultZoom = 13.0;
}
