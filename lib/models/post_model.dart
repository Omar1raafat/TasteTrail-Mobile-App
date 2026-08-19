import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String userId;
  final String username;
  final String? userImageUrl;
  final String? imageUrl;
  final String content;
  final String? restaurantId;
  final String? restaurantName;
  final double? rating;
  final List<String> likes;
  final List<String> comments;
  final DateTime createdAt;

  int get commentCount => comments.length;
  int get likeCount => likes.length;

  Post({
    required this.id,
    required this.userId,
    required this.username,
    this.userImageUrl,
    this.imageUrl,
    required this.content,
    this.restaurantId,
    this.restaurantName,
    this.rating,
    this.likes = const [],
    this.comments = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'username': username,
      'userImageUrl': userImageUrl,
      'imageUrl': imageUrl,
      'content': content,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'rating': rating,
      'likes': likes,
      'comments': comments,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      username: map['username']?.toString() ?? '',
      userImageUrl: map['userImageUrl']?.toString(),
      imageUrl: map['imageUrl']?.toString(),
      content: map['caption']?.toString() ?? map['content']?.toString() ?? '',
      restaurantId: map['restaurantId']?.toString(),
      restaurantName: map['restaurantName'] is Map
          ? (map['restaurantName']['name']?.toString() ??
                map['restaurantName']['text']
                    ?.toString()) // Handle potential map value
          : map['restaurantName']?.toString(),
      rating: (map['rating'] as num?)?.toDouble(),
      likes: (map['likes'] as List?)?.map((e) => e.toString()).toList() ?? [],
      comments:
          (map['comments'] as List?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory Post.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document does not exist');
    }
    // Ensure the ID is set from the document ID
    data['id'] = doc.id;
    return Post.fromMap(data);
  }
}
