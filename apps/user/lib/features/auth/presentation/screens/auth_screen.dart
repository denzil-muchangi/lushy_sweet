import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/auth_branding_section.dart';
import '../widgets/auth_form_fields.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/social_auth_options.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _rememberMe = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  final _usernameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _referralCodeController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedGender;

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _usernameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _referralCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= AppBreakpoints.desktop;

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop)
            const Expanded(
              flex: 3,
              child: AuthBrandingSection(),
            ),
          Expanded(
            flex: 2,
            child: Container(
              color: AppTheme.backgroundDark,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(40.0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isDesktop) ...[
                          Center(
                            child: Text(
                              'LUSHY SWEET',
                              style: GoogleFonts.cinzel(
                                color: AppTheme.primaryGold,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                        Text(
                          _isLogin ? 'Welcome Back' : 'Create Account',
                          style: GoogleFonts.cinzel(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isLogin
                              ? 'Enter your details to access your account'
                              : 'Join our exclusive community today',
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 32),
                        AutofillGroup(
                          child: Column(
                            children: [
                              AuthFormFields(
                                isLogin: _isLogin,
                                emailController: _emailController,
                                passwordController: _passwordController,
                                passwordConfirmController: _passwordConfirmController,
                                usernameController: _usernameController,
                                firstNameController: _firstNameController,
                                lastNameController: _lastNameController,
                                referralCodeController: _referralCodeController,
                                rememberMe: _rememberMe,
                                onRememberMeChanged: (value) =>
                                    setState(() => _rememberMe = value ?? false),
                                selectedDate: _selectedDate,
                                onDateSelected: (date) => setState(() => _selectedDate = date),
                                selectedGender: _selectedGender,
                                onGenderSelected: (gender) =>
                                    setState(() => _selectedGender = gender),
                              ),
                              const SizedBox(height: 24),
                              AuthSubmitButton(
                                isLogin: _isLogin,
                                emailController: _emailController,
                                passwordController: _passwordController,
                                passwordConfirmController: _passwordConfirmController,
                                usernameController: _usernameController,
                                firstNameController: _firstNameController,
                                lastNameController: _lastNameController,
                                referralCodeController: _referralCodeController,
                                rememberMe: _rememberMe,
                                selectedDate: _selectedDate,
                                selectedGender: _selectedGender,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SocialAuthOptions(),
                        const SizedBox(height: 32),
                        Center(
                          child: TextButton(
                            onPressed: _toggleAuthMode,
                            child: RichText(
                              text: TextSpan(
                                text: _isLogin
                                    ? "Don't have an account? "
                                    : "Already have an account? ",
                                style: const TextStyle(color: Colors.grey),
                                children: [
                                  TextSpan(
                                    text: _isLogin ? 'Sign Up' : 'Login',
                                    style: const TextStyle(
                                      color: AppTheme.primaryGold,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
