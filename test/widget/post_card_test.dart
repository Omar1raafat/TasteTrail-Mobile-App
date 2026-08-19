import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/views/widgets/post_card.dart';
import 'package:flutter_application_1/models/post_model.dart';
import 'package:flutter_application_1/viewmodels/social_viewmodel.dart';

// Manual Mock for SocialViewModel
class MockSocialViewModel extends ChangeNotifier implements SocialViewModel {
  @override
  Future<void> toggleLike(String postId) async {
    // Mock implementation
  }

  @override
  Future<List<Map<String, dynamic>>> getComments(String postId) async {
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Mock Http Client
class MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = MockHttpOverrides();
  });

  testWidgets('PostCard displays basic post information', (
    WidgetTester tester,
  ) async {
    // Note: In a real environment, we'd mock the HttpClient deeper to return status 200
    // But since Image.network is async, we can just let it fail gracefully or use image_test_utils.
    // However, simplest fix for basic text verification is to just let it be,
    // BUT if it throws unhandled exception it fails test.
    // The "errorBuilder" in PostCard SHOULD handle it!

    // Let's rely on errorBuilder.

    // 1. Create a dummy post
    final post = Post(
      id: 'test_post_1',
      userId: 'user_1',
      username: 'FoodieMaster',
      userImageUrl: null,
      content: 'Best pizza in town!',
      imageUrl: 'http://example.com/pizza.jpg',
      createdAt: DateTime.now(),
      likes: ['user_2', 'user_3'],
      comments: ['1', '2', '3', '4', '5'],
      restaurantName: 'Pizza Hut',
      rating: 4.8,
    );

    // 2. Pump the widget with the mock provider
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SocialViewModel>(
            create: (_) => MockSocialViewModel(),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(body: PostCard(post: post)),
        ),
      ),
    );

    // 3. Find and Verify Integers/Text
    expect(find.text('FoodieMaster'), findsOneWidget); // Username
    expect(find.text('Pizza Hut'), findsOneWidget); // Restaurant
    expect(find.text('4.8'), findsOneWidget); // Rating

    // Check rich text content - Split by parts or find substring
    // The RichText splits username and caption. We can find the caption text.
    expect(find.textContaining('Best pizza in town!'), findsOneWidget);

    // Check counts
    expect(find.text('2'), findsOneWidget); // Likes count
    expect(find.text('5'), findsOneWidget); // Comments count

    // Check Icons
    expect(
      find.byIcon(Icons.favorite_border),
      findsOneWidget,
    ); // Not liked by current user (null)
    expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
  });
}
