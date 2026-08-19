import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeViewModel extends ChangeNotifier {
  List<Post> _posts = [];
  HomeStatus _status = HomeStatus.initial;
  String? _errorMessage;

  List<Post> get posts => _posts;
  HomeStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> loadPosts() async {
    _status = HomeStatus.loading;
    notifyListeners();

    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        _posts = [];
        _status = HomeStatus.loaded;
        notifyListeners();
        return;
      }

      // Get list of followed users
      final followingSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('following')
          .get();

      final followingIds = followingSnapshot.docs.map((doc) => doc.id).toList();

      // Add own user ID to see own posts
      followingIds.add(currentUserId);

      if (followingIds.isEmpty) {
        _posts = [];
        _status = HomeStatus.loaded;
        notifyListeners();
        return;
      }

      // Firestore whereIn has a limit of 10, so we need to batch if > 10
      List<Post> allPosts = [];

      if (followingIds.length <= 10) {
        final postsSnapshot = await FirebaseFirestore.instance
            .collection('posts')
            .where('userId', whereIn: followingIds)
            .orderBy('createdAt', descending: true)
            .limit(20)
            .get();

        allPosts = postsSnapshot.docs
            .map((doc) => Post.fromMap(doc.data()))
            .toList();
      } else {
        // Batch queries for more than 10 users
        for (int i = 0; i < followingIds.length; i += 10) {
          final batch = followingIds.skip(i).take(10).toList();
          final postsSnapshot = await FirebaseFirestore.instance
              .collection('posts')
              .where('userId', whereIn: batch)
              .orderBy('createdAt', descending: true)
              .get();

          allPosts.addAll(
            postsSnapshot.docs.map((doc) => Post.fromMap(doc.data())).toList(),
          );
        }

        // Sort all posts by date
        allPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // Limit to 20 most recent
        if (allPosts.length > 20) {
          allPosts = allPosts.sublist(0, 20);
        }
      }

      _posts = allPosts;
      _status = HomeStatus.loaded;
    } catch (e) {
      _status = HomeStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> likePost(String postId, String userId) async {
    try {
      await FirebaseFirestore.instance.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayUnion([userId]),
      });
      // Reload posts to update UI
      await loadPosts();
    } catch (e) {
      debugPrint('Error liking post: $e');
    }
  }
}
