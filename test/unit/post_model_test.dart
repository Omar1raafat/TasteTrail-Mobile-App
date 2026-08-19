import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/post_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('Post Model Tests', () {
    test('Post.fromMap creates a valid Post object', () {
      final data = {
        'id': 'post_123',
        'userId': 'user_456',
        'username': 'TestUser',
        'userImageUrl': 'http://example.com/user.jpg',
        'caption': 'Delicious food!',
        'imageUrl': 'http://example.com/food.jpg',
        'createdAt': Timestamp.now(),
        'likes': ['user_789'],
        'comments': ['comment_1'],
        'restaurantName': 'Burger King',
        'rating': 4.5,
      };

      final post = Post.fromMap(data);

      expect(post.id, 'post_123');
      expect(post.username, 'TestUser');
      expect(post.likes.length, 1);
      expect(post.rating, 4.5);
    });

    test('Post.fromMap handles missing optional fields', () {
      final data = {
        'id': 'post_123',
        'userId': 'user_456',
        'username': 'TestUser',
        'caption': 'No image',
        'createdAt': Timestamp.now(),
        'likes': [],
      };

      final post = Post.fromMap(data);

      expect(post.userImageUrl, isNull);
      expect(post.imageUrl, isNull);
      expect(post.restaurantName, isNull);
      expect(post.likes, isEmpty);
    });
  });
}
