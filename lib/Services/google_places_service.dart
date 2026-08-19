import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/restaurant_model.dart';

class GooglePlacesService {
  static const String _baseUrl = 'https://places.googleapis.com/v1/places';
  late final String _apiKey;

  GooglePlacesService() {
    _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';
    debugPrint(
      'Google Places API Key loaded: ${_apiKey.substring(0, _apiKey.length > 10 ? 10 : _apiKey.length)}...',
    );

    if (_apiKey.isEmpty) {
      debugPrint('Warning: Google Places API key not found in .env file');
    }
  }

  /// Get nearby restaurants
  Future<List<Restaurant>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    int radius = 5000,
    int limit = 50,
  }) async {
    if (_apiKey.isEmpty) return [];

    try {
      final url = Uri.parse('$_baseUrl:searchNearby');

      final body = json.encode({
        'includedTypes': ['restaurant'],
        'maxResultCount': limit > 20 ? 20 : limit, // Google max is 20
        'locationRestriction': {
          'circle': {
            'center': {'latitude': latitude, 'longitude': longitude},
            'radius': radius.toDouble(),
          },
        },
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.location,places.rating,places.photos,places.types',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final places = data['places'] as List? ?? [];

        return places
            .map((json) => Restaurant.fromGooglePlacesJson(json))
            .toList();
      } else {
        debugPrint(
          'Google Places API error: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to load restaurants: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching nearby restaurants: $e');
      return [];
    }
  }

  /// Search restaurants by query
  Future<List<Restaurant>> searchRestaurants({
    required String query,
    required double latitude,
    required double longitude,
    int radius = 10000,
    int limit = 30,
  }) async {
    if (_apiKey.isEmpty) return [];

    try {
      final url = Uri.parse('$_baseUrl:searchText');

      final body = json.encode({
        'textQuery': '$query restaurant',
        'maxResultCount': limit > 20 ? 20 : limit,
        'locationBias': {
          'circle': {
            'center': {'latitude': latitude, 'longitude': longitude},
            'radius': radius.toDouble(),
          },
        },
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.location,places.rating,places.photos,places.types',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final places = data['places'] as List? ?? [];

        return places
            .map((json) => Restaurant.fromGooglePlacesJson(json))
            .toList();
      } else {
        debugPrint(
          'Google Places search error: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to search restaurants: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error searching restaurants: $e');
      return [];
    }
  }

  /// Get restaurant details by ID
  Future<Restaurant?> getRestaurantDetails(String placeId) async {
    if (_apiKey.isEmpty) return null;

    try {
      final url = Uri.parse('$_baseUrl/$placeId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask':
              'id,displayName,formattedAddress,location,rating,photos,types,internationalPhoneNumber,websiteUri',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Restaurant.fromGooglePlacesJson(data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
