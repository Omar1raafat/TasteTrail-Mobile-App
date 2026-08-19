import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/restaurant_model.dart';

class RestaurantViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> _reviews = [];
  bool _isFavorite = false;
  bool _isLoadingReviews = true;
  bool _isLoadingFavorite = true;

  List<Map<String, dynamic>> get reviews => _reviews;
  bool get isFavorite => _isFavorite;
  bool get isLoadingReviews => _isLoadingReviews;
  bool get isLoadingFavorite => _isLoadingFavorite;

  Future<void> checkIfFavorite(String restaurantId) async {
    final user = _auth.currentUser;
    if (user == null) {
      _isLoadingFavorite = false;
      notifyListeners();
      return;
    }

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(restaurantId)
          .get();

      _isFavorite = doc.exists;
    } catch (e) {
      debugPrint('Error checking favorite: $e');
    } finally {
      _isLoadingFavorite = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Restaurant restaurant) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please sign in to add favorites');
    }

    try {
      final favRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(restaurant.id);

      if (_isFavorite) {
        await favRef.delete();
        _isFavorite = false;
      } else {
        await favRef.set({
          'id': restaurant.id,
          'name': restaurant.name,
          'address': restaurant.address,
          'rating': restaurant.rating,
          'photoUrl': restaurant.photoUrl,
          'category': restaurant.category,
          'latitude': restaurant.latitude,
          'longitude': restaurant.longitude,
          'addedAt': FieldValue.serverTimestamp(),
        });
        _isFavorite = true;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      rethrow;
    }
  }

  Future<void> loadReviews(String restaurantId) async {
    _isLoadingReviews = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('restaurantId', isEqualTo: restaurantId)
          .orderBy('createdAt', descending: true)
          .get();

      _reviews = snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('Error loading reviews: $e');
    } finally {
      _isLoadingReviews = false;
      notifyListeners();
    }
  }

  Future<void> submitReview({
    required String restaurantId,
    required String restaurantName,
    required double rating,
    required String comment,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please sign in to write a review');
    }

    if (rating == 0) {
      throw Exception('Please select a rating');
    }

    if (comment.trim().isEmpty) {
      throw Exception('Please write a review');
    }

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final username = userDoc.data()?['username'] ?? 'Anonymous';
      final userImageUrl = userDoc.data()?['profilePicture'] ?? '';

      await _firestore.collection('reviews').add({
        'userId': user.uid,
        'username': username,
        'userImageUrl': userImageUrl,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'rating': rating,
        'comment': comment.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await loadReviews(restaurantId);
    } catch (e) {
      debugPrint('Error submitting review: $e');
      rethrow;
    }
  }
}
