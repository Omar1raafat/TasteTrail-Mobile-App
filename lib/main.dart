import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'Services/auth_service.dart';

import 'Utils/mapbox_config.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/social_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/restaurant_viewmodel.dart';
import 'viewmodels/post_viewmodel.dart';
import 'viewmodels/notification_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/screens/Auth/forgetpass.dart';
import 'views/screens/Discover/discover.dart';
import 'views/screens/Discover/map.dart';
import 'views/screens/Discover/near_me.dart';
import 'views/screens/Home/home.dart';
import 'views/screens/Posting/post.dart';
import 'views/screens/Profile/profile.dart';
import 'views/screens/Profile/settings.dart';
import 'views/screens/Profile/edit_profile.dart';
import 'views/screens/Social/social.dart';
import 'views/screens/Auth/login.dart';
import 'views/screens/Auth/signup.dart';
import 'views/screens/onboarding/onboarding_1.dart';
import 'views/screens/onboarding/onboarding_2.dart';
import 'views/screens/onboarding/onboarding_3.dart';
import 'views/screens/splash_screen.dart';
import 'views/auth_wrapper.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Mapbox
  MapboxOptions.setAccessToken(MapboxConfig.accessToken);

  runApp(TasteTrailApp());
}

class TasteTrailApp extends StatelessWidget {
  const TasteTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),

        ChangeNotifierProxyProvider<AuthService, AuthViewModel>(
          create: (context) =>
              AuthViewModel(authService: context.read<AuthService>()),
          update: (context, auth, previous) =>
              previous ?? AuthViewModel(authService: auth),
        ),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => SocialViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => RestaurantViewModel()),
        ChangeNotifierProvider(create: (_) => PostViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeViewModel, child) {
          return MaterialApp(
            title: 'TasteTrail',
            debugShowCheckedModeBanner: false,
            theme: ThemeViewModel.lightTheme,
            darkTheme: ThemeViewModel.darkTheme,
            themeMode: themeViewModel.themeMode,

            home: Builder(
              builder: (context) =>
                  AuthWrapper(authService: context.read<AuthService>()),
            ),
            routes: {
              '/splash': (context) => SplashScreen(),
              '/onboarding1': (context) => Onboarding1(),
              '/onboarding2': (context) => Onboarding2(),
              '/onboarding3': (context) => Onboarding3(),
              '/login': (context) => LoginScreen(),
              '/signup': (context) => SignupScreen(),
              '/forgot-password': (context) => ForgotPasswordScreen(),
              '/home': (context) => HomeScreen(),
              '/discover': (context) => DiscoverScreen(),
              '/map': (context) => MapScreen(),
              '/near_me': (context) => NearMeScreen(),
              '/post': (context) => PostScreen(),
              '/social': (context) => SocialScreen(),
              '/profile': (context) => ProfileScreen(),
              '/settings': (context) => SettingsScreen(),
              '/edit_profile': (context) => EditProfileScreen(),
            },
          );
        },
      ),
    );
  }
}
