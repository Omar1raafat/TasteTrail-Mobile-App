import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Services/auth_service.dart';
import '../models/user_model.dart';

enum AuthStatus {
  uninitialized,
  authenticated,
  authenticating,
  unauthenticated,
}

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  User? _user;
  AuthStatus _status = AuthStatus.uninitialized;
  String? _errorMessage;

  AuthViewModel({required AuthService authService})
    : _authService = authService {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;

  Future<void> signIn(String email, String password) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();
      await _authService.signInWithEmail(email, password);
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      // Create Firebase Auth account
      final userCredential = await _authService.signUpWithEmail(
        email,
        password,
      );

      if (userCredential != null) {
        // Create user profile in Firestore
        final username = email.split(
          '@',
        )[0]; // Use email prefix as default username
        final newUser = UserModel(
          id: userCredential.uid,
          username: username,
          email: email,
          bio: 'Living for good food and great vibes 🍔✨',
          createdAt: DateTime.now(),
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.uid)
            .set(newUser.toMap());
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      await GoogleSignIn().signOut();
    } catch (e) {
      _errorMessage = 'Error signing out: ${e.toString()}';
    } finally {
      // Always reset local state
      _status = AuthStatus.unauthenticated;
      _user = null;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      // Create user profile if first time
      await _createUserProfileIfNeeded(userCredential.user!);
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = 'Failed to sign in with Google: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> signInWithApple() async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      // Request Apple Sign-In
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Create OAuth credential
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      // Sign in to Firebase
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        oauthCredential,
      );

      // Create user profile if first time
      await _createUserProfileIfNeeded(
        userCredential.user!,
        appleDisplayName:
            appleCredential.givenName != null &&
                appleCredential.familyName != null
            ? '${appleCredential.givenName} ${appleCredential.familyName}'
            : null,
      );
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = 'Failed to sign in with Apple: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> _createUserProfileIfNeeded(
    User firebaseUser, {
    String? appleDisplayName,
  }) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        // Create new user profile
        String username = '';

        if (appleDisplayName != null && appleDisplayName.isNotEmpty) {
          username = appleDisplayName.toLowerCase().replaceAll(' ', '_');
        } else if (firebaseUser.displayName != null &&
            firebaseUser.displayName!.isNotEmpty) {
          username = firebaseUser.displayName!.toLowerCase().replaceAll(
            ' ',
            '_',
          );
        } else if (firebaseUser.email != null) {
          username = firebaseUser.email!.split('@')[0];
        } else {
          username = 'user_${firebaseUser.uid.substring(0, 8)}';
        }

        final newUser = UserModel(
          id: firebaseUser.uid,
          username: username,
          email: firebaseUser.email ?? '',
          profileImageUrl: firebaseUser.photoURL ?? '',
          bio: '',
          followersCount: 0,
          followingCount: 0,
          createdAt: DateTime.now(),
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser.uid)
            .set(newUser.toMap());
      }
    } catch (e) {}
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void _onAuthStateChanged(User? firebaseUser) {
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
    } else {
      _user = firebaseUser;
      _status = AuthStatus.authenticated;
    }
    notifyListeners();
  }
}
