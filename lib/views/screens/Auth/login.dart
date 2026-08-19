import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final authViewModel = Provider.of<AuthViewModel>(context);

    // Navigate to home if authenticated
    if (authViewModel.status == AuthStatus.authenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/home');
      });
    }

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
          child: SingleChildScrollView(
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
                  // Logo/App Name
                  _buildLogo(),

                  SizedBox(height: 40),

                  if (authViewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        authViewModel.errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  // Email field
                  _buildEmailField(),

                  SizedBox(height: 16),

                  // Password field
                  _buildPasswordField(),

                  SizedBox(height: 12),

                  // Forgot Password
                  _buildForgotPassword(context),

                  SizedBox(height: 24),

                  // Login Button
                  authViewModel.status == AuthStatus.authenticating
                      ? CircularProgressIndicator()
                      : _buildLoginButton(context, authViewModel),

                  SizedBox(height: 32),

                  // Divider with "or continue with"
                  _buildDivider(),

                  SizedBox(height: 24),

                  // Social Login Buttons
                  _buildSocialButtons(),

                  SizedBox(height: 24),

                  // Sign Up Link
                  _buildSignUpLink(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Image.asset(
      'Assets/logo.png',
      height: 40, // Adjust height as needed
    );
  }

  Widget _buildEmailField() {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: Color(0xFFF9FAFB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        style: TextStyle(
          color: Color(0xFF0A0A0A),
          fontSize: 16,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: 'Email',
          hintStyle: TextStyle(
            color: Color(0x7F0A0A0A),
            fontSize: 16,
            fontFamily: 'Inter',
            letterSpacing: -0.31,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: Color(0xFFF9FAFB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: TextStyle(
          color: Color(0xFF0A0A0A),
          fontSize: 16,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: 'Password',
          hintStyle: TextStyle(
            color: Color(0x7F0A0A0A),
            fontSize: 16,
            fontFamily: 'Inter',
            letterSpacing: -0.31,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Color(0xFF697282),
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildForgotPassword(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed('/forgot-password');
        },
        child: Text(
          'Forgot Password?',
          style: TextStyle(
            color: Color(0xFFFF6B35),
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            letterSpacing: -0.15,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, AuthViewModel authViewModel) {
    return GestureDetector(
      onTap: () async {
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();

        if (email.isEmpty || password.isEmpty) {
          // Show error
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Please fill all fields')));
          return;
        }

        await authViewModel.signIn(email, password);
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
          'Log In',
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

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(color: Color(0xFFD1D5DC)),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or continue with',
            style: TextStyle(
              color: Color(0xFF697282),
              fontSize: 14,
              fontFamily: 'Inter',
              letterSpacing: -0.15,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(color: Color(0xFFD1D5DC)),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButtons() {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);

    return Row(
      children: [
        Expanded(
          child: _buildSocialButton(
            icon: Icons.g_mobiledata,
            label: 'Google',
            color: Color(0xFFFB2C36),
            onTap: () async {
              await authViewModel.signInWithGoogle();
            },
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildSocialButton(
            icon: Icons.apple,
            label: 'Apple',
            color: Colors.black,
            onTap: () async {
              await authViewModel.signInWithApple();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 1.11, color: Color(0xFFD0D5DB)),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Color(0xFF0A0A0A),
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                letterSpacing: -0.31,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: TextStyle(
            color: Color(0xFF697282),
            fontSize: 16,
            fontFamily: 'Inter',
            letterSpacing: -0.31,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).pushNamed('/signup');
          },
          child: Text(
            'Sign Up',
            style: TextStyle(
              color: Color(0xFFFF6B35),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              letterSpacing: -0.31,
            ),
          ),
        ),
      ],
    );
  }
}
