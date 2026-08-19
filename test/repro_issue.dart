import '../lib/models/restaurant_model.dart';

void main() {
  // Mock exact structure from Google Places API
  final Map<String, dynamic> mockGoogleResponse = {
    "id": "places/ChIJN1t_tDeuEmsRUsoyG83frY4",
    "displayName": {"text": "Spicy Kebabs", "languageCode": "en"},
    "formattedAddress": "123 Food St, Sydney",
    "location": {"latitude": -33.8698439, "longitude": 151.2082848},
    "rating": 4.5,
    "photos": [
      {
        "name": "places/ChIJN1t_tDeuEmsRUsoyG83frY4/photos/AUc5...image",
        "widthPx": 400,
        "heightPx": 400,
      },
    ],
  };

  try {
    print('Attempting to parse valid JSON...');
    final restaurant = Restaurant.fromGooglePlacesJson(mockGoogleResponse);
    print('Success! Name: ${restaurant.name}');
    print('Address: ${restaurant.address}');
    print('PhotoUrl: ${restaurant.photoUrl}');
  } catch (e) {
    print('Caught error: $e');
  }

  // Test case where displayName might be missing
  final Map<String, dynamic> mockMissingName = {
    "id": "123",
    "formattedAddress": "Address only",
  };

  try {
    print('\nAttempting to parse JSON with missing displayName...');
    final r2 = Restaurant.fromGooglePlacesJson(mockMissingName);
    print('Success! Name: ${r2.name}');
  } catch (e) {
    print('Caught error with missing name: $e');
  }
}
