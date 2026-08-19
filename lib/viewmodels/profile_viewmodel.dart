import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/restaurant_model.dart';

class ProfileViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? _currentUser;
  List<Post> _userPosts = [];
  List<Restaurant> _userFavorites = [];
  bool _isLoading = false;
  bool _isFollowing = false;

  UserModel? get currentUser => _currentUser;
  List<Post> get userPosts => _userPosts;
  List<Restaurant> get userFavorites => _userFavorites;
  bool get isLoading => _isLoading;
  bool get isFollowing => _isFollowing;

  Future<void> loadUserProfile([String? userId]) async {
    _isLoading = true;
    notifyListeners();

    try {
      final uid = userId ?? _auth.currentUser?.uid;
      if (uid == null) return;

      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        _currentUser = UserModel.fromFirestore(userDoc);
      }

      await loadUserPosts(uid);
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserPosts(String userId) async {
    try {
      final postsSnapshot = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _userPosts = postsSnapshot.docs
          .map((doc) => Post.fromFirestore(doc))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user posts: $e');
    }
  }

  Future<void> loadUserFavorites(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .get();

      _userFavorites = snapshot.docs
          .map((doc) => Restaurant.fromMap(doc.data()))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user favorites: $e');
    }
  }

  Future<void> checkIsFollowing(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('following')
          .doc(targetUserId)
          .get();

      _isFollowing = doc.exists;
      notifyListeners();
    } catch (e) {
      debugPrint('Error checking follow status: $e');
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      await _firestore.collection('users').doc(currentUser.uid).update(data);
      await loadUserProfile();
    } catch (e) {
      debugPrint('Error updating profile: $e');
      rethrow;
    }
  }

  Future<void> uploadProfileImage(Uint8List imageBytes) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_pictures')
          .child('${currentUser.uid}.jpg');

      await storageRef.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final downloadUrl = await storageRef.getDownloadURL();
      await updateProfile({'profileImageUrl': downloadUrl});
    } catch (e) {
      debugPrint('Error uploading profile image: $e');
      rethrow;
    }
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return;

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } catch (e) {
      debugPrint('Error changing password: $e');
      rethrow;
    }
  }

  Future<void> toggleFollow(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      if (_isFollowing) {
        // Unfollow
        await _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('following')
            .doc(targetUserId)
            .delete();

        await _firestore
            .collection('users')
            .doc(targetUserId)
            .collection('followers')
            .doc(currentUser.uid)
            .delete();

        await _firestore.collection('users').doc(currentUser.uid).update({
          'followingCount': FieldValue.increment(-1),
        });

        await _firestore.collection('users').doc(targetUserId).update({
          'followersCount': FieldValue.increment(-1),
        });

        _isFollowing = false;
      } else {
        // Follow
        final currentUserDoc = await _firestore
            .collection('users')
            .doc(currentUser.uid)
            .get();
        final userData = currentUserDoc.data();

        await _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('following')
            .doc(targetUserId)
            .set({'timestamp': FieldValue.serverTimestamp()});

        await _firestore
            .collection('users')
            .doc(targetUserId)
            .collection('followers')
            .doc(currentUser.uid)
            .set({'timestamp': FieldValue.serverTimestamp()});

        await _firestore.collection('users').doc(currentUser.uid).update({
          'followingCount': FieldValue.increment(1),
        });

        await _firestore.collection('users').doc(targetUserId).update({
          'followersCount': FieldValue.increment(1),
        });

        // Create notification
        await _firestore.collection('notifications').add({
          'userId': targetUserId,
          'type': 'follow',
          'fromUserId': currentUser.uid,
          'fromUsername': userData?['username'] ?? 'Someone',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        _isFollowing = true;
      }
      notifyListeners();
      await loadUserProfile(targetUserId);
    } catch (e) {
      debugPrint('Error toggling follow: $e');
    }
  }
}
