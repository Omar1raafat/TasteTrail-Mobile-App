import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class PostViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  bool _isUploading = false;

  XFile? get selectedImage => _selectedImage;
  bool get isUploading => _isUploading;

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      rethrow;
    }
  }

  Future<String?> uploadImage(XFile image) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final String fileName =
          'posts/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference storageRef = _storage.ref().child(fileName);

      final File file = File(image.path);
      final UploadTask uploadTask = storageRef.putFile(file);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      rethrow;
    }
  }

  Future<void> createPost({
    required String caption,
    String? restaurantId,
    String? restaurantName,
    double? rating,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please sign in to create a post');
    }

    if (_selectedImage == null) {
      throw Exception('Please select an image');
    }

    _isUploading = true;
    notifyListeners();

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final username = userDoc.data()?['username'] ?? 'Anonymous';
      final userImageUrl = userDoc.data()?['profilePicture'] ?? '';

      final imageUrl = await uploadImage(_selectedImage!);

      await _firestore.collection('posts').add({
        'userId': user.uid,
        'username': username,
        'userImageUrl': userImageUrl,
        'caption': caption,
        'imageUrl': imageUrl,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'rating': rating,
        'likes': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      _selectedImage = null;
    } catch (e) {
      debugPrint('Error creating post: $e');
      rethrow;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  void clearSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }
}
