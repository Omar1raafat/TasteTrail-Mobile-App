import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/auth_viewmodel.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.71, -0.71),
            end: Alignment(-0.71, 0.71),
            colors: [Color(0xFFF8FAFB), Color(0xFFF2F4F6)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 40.0,
            ),
            child: Container(
              width: 355,
              padding: const EdgeInsets.all(24),
              clipBehavior: Clip.antiAlias,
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: Icon(
                            Icons.arrow_back,
                            color: Color(0xFF101727),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Forgot Password',
                        style: TextStyle(
                          color: Color(0xFF101727),
                          fontSize: 24,
                          letterSpacing: 0.07,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  if (authViewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        authViewModel.errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: ShapeDecoration(
                            color: Color(0xFFFFF7ED),
                            shape: CircleBorder(),
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              // Placeholder for an icon, e.g., a lock
                              child: Icon(
                                Icons.lock_outline,
                                color: Color(0xFFFF6B35),
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Reset Your Password',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0A0A0A),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: 256,
                          child: Text(
                            'Enter your email address and we\'ll send you instructions to reset your password',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF697282),
                              fontSize: 14,
                              letterSpacing: -0.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 0,
                        ),
                        decoration: ShapeDecoration(
                          color: Color(0xFFF9FAFB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Email Address',
                            hintStyle: TextStyle(
                              color: Color(0x7F0A0A0A),
                              fontSize: 16,
                              letterSpacing: -0.31,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () async {
                          final email = _emailController.text.trim();
                          if (email.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Please enter your email'),
                              ),
                            );
                            return;
                          }
                          try {
                            await authViewModel.resetPassword(email);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Password reset email sent'),
                              ),
                            );
                            Navigator.of(context).pop();
                          } catch (e) {
                            // Error is handled in ViewModel and shown in UI
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: ShapeDecoration(
                            color: Color(0xFFFF6B35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Send Reset Link',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.31,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Back to Log In',
                              style: TextStyle(
                                color: Color(0xFFFF6B35),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.31,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 25),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(width: 1, color: Color(0xFFE5E7EB)),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Need more help?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF697282),
                                fontSize: 14,
                                letterSpacing: -0.15,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: ShapeDecoration(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: Color(0xFFD0D5DB),
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Contact Support',
                                  style: TextStyle(
                                    color: Color(0xFF354152),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.31,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
