import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Restaurant {
  final String id;
  final String name;
  final String address;
  final double? rating;
  final String? photoUrl;
  final double? distance;
  final double latitude;
  final double longitude;
  final int reviewsCount;

  final String category;

  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    this.rating,
    this.photoUrl,
    this.distance,
    required this.latitude,
    required this.longitude,
    this.reviewsCount = 0,
    this.category = 'General',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'rating': rating,
      'photoUrl': photoUrl,
      'distance': distance,
      'latitude': latitude,
      'longitude': longitude,
      'reviewsCount': reviewsCount,
      'category': category,
    };
  }

  factory Restaurant.fromMap(Map<String, dynamic> map) {
    return Restaurant(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      rating: map['rating']?.toDouble(),
      photoUrl: map['photoUrl'],
      distance: map['distance']?.toDouble(),
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      reviewsCount: map['reviewsCount'] ?? 0,
      category: map['category'] ?? 'General',
    );
  }

  factory Restaurant.fromGooglePlacesJson(Map<String, dynamic> json) {
    String? photoUrl;
    try {
      final photos = json['photos'] as List?;
      if (photos != null && photos.isNotEmpty) {
        final photoName = photos[0]['name'];
        if (photoName is String) {
          photoUrl =
              'https://places.googleapis.com/v1/$photoName/media?maxHeightPx=400&maxWidthPx=400&key=${dotenv.env['GOOGLE_PLACES_API_KEY'] ?? ''}';
        }
      }
    } catch (e) {
      debugPrint('Error parsing photo: $e');
    }

    final location = json['location'] as Map<String, dynamic>?;

    // Defensive name parsing
    String name = 'Unknown Restaurant';
    final displayName = json['displayName'];
    if (displayName is Map) {
      name = displayName['text']?.toString() ?? name;
    }

    return Restaurant(
      id: json['id']?.toString() ?? '',
      name: name,
      address: json['formattedAddress']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble(),
      photoUrl: photoUrl,
      latitude: location?['latitude']?.toDouble() ?? 0.0,
      longitude: location?['longitude']?.toDouble() ?? 0.0,
    );
  }
}
