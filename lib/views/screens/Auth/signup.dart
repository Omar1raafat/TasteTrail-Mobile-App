import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/auth_viewmodel.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
                  // Back button and title
                  _buildHeader(context),

                  SizedBox(height: 32),

                  if (authViewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        authViewModel.errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  // Full Name field
                  _buildTextField(
                    controller: _fullNameController,
                    hint: 'Full Name',
                    keyboardType: TextInputType.name,
                  ),

                  SizedBox(height: 16),

                  // Username field
                  _buildTextField(
                    controller: _usernameController,
                    hint: 'Username',
                    keyboardType: TextInputType.text,
                  ),

                  SizedBox(height: 16),

                  // Email field
                  _buildTextField(
                    controller: _emailController,
                    hint: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),

                  SizedBox(height: 16),

                  // Password field
                  _buildPasswordField(
                    controller: _passwordController,
                    hint: 'Password',
                    obscureText: _obscurePassword,
                    onToggle: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),

                  SizedBox(height: 16),

                  // Confirm Password field
                  _buildPasswordField(
                    controller: _confirmPasswordController,
                    hint: 'Confirm Password',
                    obscureText: _obscureConfirmPassword,
                    onToggle: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),

                  SizedBox(height: 24),

                  // Create Account Button
                  authViewModel.status == AuthStatus.authenticating
                      ? CircularProgressIndicator()
                      : _buildCreateAccountButton(context, authViewModel),

                  SizedBox(height: 24),

                  // Divider with "or sign up with"
                  _buildDivider(),

                  SizedBox(height: 24),

                  // Social Sign Up Buttons
                  _buildSocialButtons(),

                  SizedBox(height: 24),

                  // Log In Link
                  _buildLoginLink(context),

                  SizedBox(height: 16),

                  // Terms and Privacy
                  _buildTermsAndPrivacy(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: Container(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.arrow_back, size: 24, color: Color(0xFF101727)),
          ),
        ),
        SizedBox(width: 12),
        Text(
          'Create Account',
          style: TextStyle(
            color: Color(0xFF101727),
            fontSize: 24,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            letterSpacing: 0.07,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required TextInputType keyboardType,
  }) {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: Color(0xFFF9FAFB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(
          color: Color(0xFF0A0A0A),
          fontSize: 16,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: hint,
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: Color(0xFFF9FAFB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: TextStyle(
          color: Color(0xFF0A0A0A),
          fontSize: 16,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: hint,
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
              obscureText ? Icons.visibility_off : Icons.visibility,
              color: Color(0xFF697282),
            ),
            onPressed: onToggle,
          ),
        ),
      ),
    );
  }

  Widget _buildCreateAccountButton(
    BuildContext context,
    AuthViewModel authViewModel,
  ) {
    return GestureDetector(
      onTap: () async {
        String fullName = _fullNameController.text.trim();
        String username = _usernameController.text.trim();
        String email = _emailController.text.trim();
        String password = _passwordController.text.trim();
        String confirmPassword = _confirmPasswordController.text.trim();

        // Basic validation
        if (fullName.isEmpty ||
            username.isEmpty ||
            email.isEmpty ||
            password.isEmpty ||
            confirmPassword.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Please fill all fields')));
          return;
        }

        if (password != confirmPassword) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Passwords do not match')));
          return;
        }

        // TODO: Save fullName and username to database after signup
        await authViewModel.signUp(email, password);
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
          'Create Account',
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
            'or sign up with',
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
    return Row(
      children: [
        Expanded(
          child: _buildSocialButton(
            icon: Icons.g_mobiledata,
            label: 'Google',
            color: Color(0xFFFB2C36),
            onTap: () {
              // TODO: Add Google signup logic
            },
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildSocialButton(
            icon: Icons.apple,
            label: 'Apple',
            color: Colors.black,
            onTap: () {
              // TODO: Add Apple signup logic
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

  Widget _buildLoginLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: TextStyle(
            color: Color(0xFF697282),
            fontSize: 16,
            fontFamily: 'Inter',
            letterSpacing: -0.31,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).pop(); // Go back to login
          },
          child: Text(
            'Log In',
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

  Widget _buildTermsAndPrivacy() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Text(
            'By signing up, you agree to our',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF697282),
              fontSize: 12,
              fontFamily: 'Inter',
              height: 1.5,
            ),
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  // TODO: Open Terms of Service
                },
                child: Text(
                  'Terms of Service',
                  style: TextStyle(
                    color: Color(0xFF697282),
                    fontSize: 12,
                    fontFamily: 'Inter',
                    decoration: TextDecoration.underline,
                    height: 1.5,
                  ),
                ),
              ),
              Text(
                ' and ',
                style: TextStyle(
                  color: Color(0xFF697282),
                  fontSize: 12,
                  fontFamily: 'Inter',
                  height: 1.5,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // TODO: Open Privacy Policy
                },
                child: Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color: Color(0xFF697282),
                    fontSize: 12,
                    fontFamily: 'Inter',
                    decoration: TextDecoration.underline,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
