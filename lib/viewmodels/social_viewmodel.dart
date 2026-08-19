import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post_model.dart';

class SocialViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Post> _posts = [];
  bool _isLoading = false;
  String _currentFilter = 'all';

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String get currentFilter => _currentFilter;

  Future<void> loadPosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      Query query = _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true);

      if (_currentFilter == 'following') {
        final currentUser = _auth.currentUser;
        if (currentUser != null) {
          final followingSnapshot = await _firestore
              .collection('users')
              .doc(currentUser.uid)
              .collection('following')
              .get();

          final following = followingSnapshot.docs
              .map((doc) => doc.id)
              .toList();

          if (following.isNotEmpty) {
            // Firestore 'in' query supports up to 10 values, or 30?
            // Actually usually 10 for 'in' and 30 for 'whereIn' depending on SDK version.
            // Safest to batch or client-side filter if list is small,
            // but for scalable app we need a better solution (e.g. redundancy).
            // For now, let's just take top 10 to avoid crash if list is huge.
            final limitedFollowing = following.take(10).toList();
            query = query.where('userId', whereIn: limitedFollowing);
          } else {
            _posts = [];
            _isLoading = false;
            notifyListeners();
            return;
          }
        }
      }

      final snapshot = await query.get();
      _posts = snapshot.docs.map((doc) => Post.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error loading posts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    _currentFilter = filter;
    loadPosts();
  }

  Future<void> toggleLike(String postId) async {
    if (postId.isEmpty) return; // Guard against invalid IDs
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final postDoc = await postRef.get();
      if (!postDoc.exists) return;

      final likes = List<String>.from(postDoc.data()?['likes'] ?? []);

      if (likes.contains(currentUser.uid)) {
        await postRef.update({
          'likes': FieldValue.arrayRemove([currentUser.uid]),
        });
      } else {
        await postRef.update({
          'likes': FieldValue.arrayUnion([currentUser.uid]),
        });

        // Create notification
        final postData = postDoc.data();
        if (postData?['userId'] != currentUser.uid) {
          await _firestore.collection('notifications').add({
            'userId': postData?['userId'],
            'type': 'like',
            'fromUserId': currentUser.uid,
            'fromUsername': await _getActorUsername(currentUser.uid),
            'postId': postId,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await loadPosts();
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  Future<void> addComment(String postId, String comment) async {
    if (postId.isEmpty || comment.isEmpty) return;
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      final username = userDoc.data()?['username'] ?? 'Anonymous';
      final userImageUrl = userDoc.data()?['profilePicture'] ?? '';

      // Add to subcollection
      final commentRef = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .add({
            'userId': currentUser.uid,
            'username': username,
            'userImageUrl': userImageUrl,
            'comment': comment,
            'createdAt': FieldValue.serverTimestamp(),
          });

      // Update main post document's comments array (for count), storing comment ID
      await _firestore.collection('posts').doc(postId).update({
        'comments': FieldValue.arrayUnion([commentRef.id]),
      });

      // Create notification
      final postDoc = await _firestore.collection('posts').doc(postId).get();
      final postData = postDoc.data();
      if (postData?['userId'] != currentUser.uid) {
        await _firestore.collection('notifications').add({
          'userId': postData?['userId'],
          'type': 'comment',
          'fromUserId': currentUser.uid,
          'fromUsername': await _getActorUsername(currentUser.uid),
          'postId': postId,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await loadPosts();
    } catch (e) {
      debugPrint('Error adding comment: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getComments(String postId) async {
    if (postId.isEmpty) return [];
    try {
      final snapshot = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('Error getting comments: $e');
      return [];
    }
  }

  Future<String> _getActorUsername(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (data == null) return 'Someone';

      return data['username'] ??
          data['displayName'] ??
          data['email']?.split('@')[0] ??
          'Someone';
    } catch (e) {
      return 'Someone';
    }
  }
}
