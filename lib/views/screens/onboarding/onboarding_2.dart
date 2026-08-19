import 'package:flutter/material.dart';

class Onboarding2 extends StatelessWidget {
  const Onboarding2({super.key});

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
                  'Track Your Journey',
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
                  'Build your personal food trail and remember every delicious moment',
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

                // Next button
                _buildNextButton(context),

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
          // Main icon - book/journal representing tracking
          Icon(Icons.auto_stories, size: 90, color: Color(0xFFFF6B35)),

          // Circle outline decoration
          Opacity(
            opacity: 0.20,
            child: Container(
              width: 144,
              height: 144,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(width: 3.33, color: Color(0xFFFF6B35)),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),

          // Top-left dot
          Positioned(
            left: 56,
            top: 56,
            child: Container(
              width: 12,
              height: 12,
              decoration: ShapeDecoration(
                color: Color(0xFFFF6B35),
                shape: CircleBorder(),
              ),
            ),
          ),

          // Right dot
          Positioned(
            right: 64,
            top: 96,
            child: Container(
              width: 8,
              height: 8,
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

  Widget _buildPageIndicators() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(isActive: false),
        SizedBox(width: 8),
        _buildDot(isActive: true),
        SizedBox(width: 8),
        _buildDot(isActive: false),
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

  Widget _buildNextButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushReplacementNamed('/onboarding3');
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
          'Next',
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
