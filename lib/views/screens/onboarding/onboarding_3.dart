import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Onboarding3 extends StatelessWidget {
  const Onboarding3({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: screenSize.width,
        height: screenSize.height,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.71, -0.71),
            end: Alignment(-0.71, 0.71),
            colors: [Color(0xFFF8FAFB), Color(0xFFF2F4F6)],
          ),
        ),
        child: Center(
          child: Container(
            width: screenSize.width * 0.92,
            constraints: BoxConstraints(maxWidth: 400),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              shadows: [
                BoxShadow(
                  color: Color(0x3F000000),
                  blurRadius: 50,
                  offset: Offset(0, 25),
                  spreadRadius: -12,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 40),

                // Illustration area
                _buildIllustration(),

                SizedBox(height: 40),

                // Title
                Text(
                  'Join the Community',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF101727),
                    fontSize: 24,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    letterSpacing: 0.07,
                  ),
                ),

                SizedBox(height: 16),

                // Description
                Text(
                  'Share your discoveries and connect with fellow food lovers',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF697282),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    height: 1.5,
                    letterSpacing: -0.31,
                  ),
                ),

                SizedBox(height: 50),

                // Page indicators
                _buildPageIndicators(),

                SizedBox(height: 50),

                // Get Started button
                _buildGetStartedButton(context),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: 224,
      height: 224,
      decoration: ShapeDecoration(
        color: Color(0xFFFFF5F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main icon - people/community
          Icon(Icons.groups, size: 90, color: Color(0xFFFF6B35)),

          // Top-right person icon
          Positioned(
            right: 60,
            top: 40,
            child: Opacity(
              opacity: 0.80,
              child: Icon(Icons.person, size: 36, color: Color(0xFFFF6B35)),
            ),
          ),

          // Left person icon
          Positioned(
            left: 48,
            top: 136,
            child: Opacity(
              opacity: 0.70,
              child: Icon(Icons.person, size: 32, color: Color(0xFFFF6B35)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(isActive: false),
        SizedBox(width: 8),
        _buildDot(isActive: false),
        SizedBox(width: 8),
        _buildDot(isActive: true),
      ],
    );
  }

  Widget _buildDot({required bool isActive}) {
    return Container(
      width: 10,
      height: 10,
      decoration: ShapeDecoration(
        color: isActive ? Color(0xFFFF6B35) : Color(0xFFD1D5DC),
        shape: CircleBorder(),
      ),
    );
  }

  Widget _buildGetStartedButton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Mark onboarding as complete
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('hasSeenOnboarding', true);

        // Navigate to login
        if (context.mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: ShapeDecoration(
          color: Color(0xFFFF6B35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        child: Text(
          'Get Started',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            letterSpacing: -0.31,
          ),
        ),
      ),
    );
  }
}
