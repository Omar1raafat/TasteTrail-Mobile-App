import 'dart:async';

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to onboarding after 3 seconds
    Timer(Duration(seconds: 3), () {
      Navigator.of(context).pushReplacementNamed('/onboarding1');
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: screenSize.width,
        height: screenSize.height,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                SizedBox(height: 80),

                // Decorative circles at top
                _buildTopDecorations(),

                SizedBox(height: 60),

                // Logo with decorative circles
                _buildLogo(),

                SizedBox(height: 40),

                // App name image (replace with actual logo/text)
                _buildAppName(),

                SizedBox(height: 50),

                // Tagline
                Text(
                  'Discover Your Food Journey',
                  style: TextStyle(
                    color: Color(0xFF697282),
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.44,
                  ),
                ),

                SizedBox(height: 40),

                // Page indicators
                _buildPageIndicators(),

                SizedBox(height: 80),

                // Bottom decorative circles
                _buildBottomDecorations(),

                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopDecorations() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Opacity(
            opacity: 0.10,
            child: Container(
              width: 60,
              height: 60,
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
            ),
          ),
          Opacity(
            opacity: 0.10,
            child: Container(
              width: 50,
              height: 50,
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        children: [
          // Main logo circle
          Center(
            child: Container(
              width: 128,
              height: 128,
              padding: EdgeInsets.all(20),
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
              child: Center(child: Image.asset('Assets/tt.png')),
            ),
          ),
          // Small decorative circle (bottom right)
          Positioned(
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.60,
              child: Container(
                width: 32,
                height: 32,
                decoration: ShapeDecoration(
                  color: Color(0xFFFF6B35),
                  shape: CircleBorder(),
                ),
              ),
            ),
          ),
          // Small decorative circle (top left)
          Positioned(
            left: 0,
            top: 0,
            child: Opacity(
              opacity: 0.40,
              child: Container(
                width: 24,
                height: 24,
                decoration: ShapeDecoration(
                  color: Color(0xFFFF6B35),
                  shape: CircleBorder(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppName() {
    return Image.asset(
      'Assets/logo.png',
      height: 50, // Adjust height as needed
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIndicatorDot(0.98),
        SizedBox(width: 8),
        _buildIndicatorDot(0.59),
        SizedBox(width: 8),
        _buildIndicatorDot(0.35),
      ],
    );
  }

  Widget _buildIndicatorDot(double opacity) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 8,
        height: 8,
        decoration: ShapeDecoration(
          color: Color(0xFFFF6B35),
          shape: CircleBorder(),
        ),
      ),
    );
  }

  Widget _buildBottomDecorations() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Opacity(
            opacity: 0.10,
            child: Container(
              width: 55,
              height: 55,
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
            ),
          ),
          Opacity(
            opacity: 0.10,
            child: Container(
              width: 45,
              height: 45,
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
