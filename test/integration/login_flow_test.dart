import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/views/screens/Auth/login.dart';
import 'package:flutter_application_1/viewmodels/auth_viewmodel.dart';
import 'package:flutter_application_1/Services/auth_service.dart'; // Import AuthService

// Manual Mock
class MockAuthService extends AuthService {
  // Mock methods if needed, mostly for AuthViewModel constructor
}

class MockAuthViewModel extends ChangeNotifier implements AuthViewModel {
  // No override needed for simple mock if not enforcing abstract
  bool get isLoading => false;

  @override
  Future<void> signIn(String email, String password) async {
    // Navigate logic is usually in UI, VM just updates state.
    // We simulate a successful sign-in call.
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Login Flow - Form Validation', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>(
            create: (_) => MockAuthViewModel(),
          ),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // 1. Initial State: Fields empty
    // Check for button text "Log In"
    expect(find.text('Log In'), findsAtLeastNWidgets(1));

    // 2. Enter Data
    await tester.enterText(
      find.byType(TextField).first,
      'test@example.com',
    ); // Email
    await tester.enterText(
      find.byType(TextField).last,
      'password123',
    ); // Password

    await tester.pump();

    // 3. Tap Login
    // Button text is "Log In"
    await tester.tap(find.text('Log In').last);
    await tester.pump();
  });
}
