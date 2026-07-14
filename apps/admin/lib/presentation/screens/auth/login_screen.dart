import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:admin_app/core/theme/admin_theme.dart';
import 'package:admin_app/logic/providers/admin_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    setState(() => _isLoading = true);
    String? error;
    if (_isLogin) {
      error = await context.read<AdminProvider>().login(
            _emailController.text,
            _passwordController.text,
          );
    } else {
      error = await context.read<AdminProvider>().register(
            _emailController.text,
            _passwordController.text,
            _nameController.text,
          );
    }
    setState(() => _isLoading = false);

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  void _handleSocialLogin(Future<String?> Function() loginMethod) async {
    setState(() => _isLoading = true);
    final error = await loginMethod();
    setState(() => _isLoading = false);

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Row(
        children: [
          Expanded(
            child: Center(
              child: Card(
                child: Container(
                  width: 400,
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: AdminTheme.primaryBlue, size: 48),
                      const SizedBox(height: 16),
                      Text(_isLogin ? 'Sign In' : 'Create Admin', style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin ? 'Access the Lushy Sweet Admin Panel' : 'Register a new administrator account',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 32),
                      if (!_isLogin) ...[
                        _InputField(
                          label: 'Full Name',
                          hint: 'Enter Your Name',
                          controller: _nameController,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _InputField(
                        label: 'Email',
                        hint: 'Enter Your Email',
                        controller: _emailController,
                      ),
                      const SizedBox(height: 16),
                      _InputField(
                        label: 'Password',
                        hint: 'Enter password',
                        isPassword: true,
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                          child: _isLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text(_isLogin ? 'Sign In' : 'Register'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isLogin = !_isLogin;
                          });
                        },
                        child: Text(
                          _isLogin ? "Don't have an account? Register" : "Already have an account? Sign In",
                          style: const TextStyle(color: AdminTheme.primaryBlue),
                        ),
                      ),
                      if (_isLogin) ...[
                        TextButton(
                          onPressed: () {},
                          child: const Text('Forgot your password?', style: TextStyle(color: AdminTheme.primaryBlue)),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('OR', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleSocialLogin(
                                () => context.read<AdminProvider>().signInWithGoogle(),
                              ),
                              icon: const Icon(Icons.g_mobiledata),
                              label: const Text('Google'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFE0E0E0)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleSocialLogin(
                                () => context.read<AdminProvider>().signInWithApple(),
                              ),
                              icon: const Icon(Icons.apple),
                              label: const Text('Apple'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFE0E0E0)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Privacy', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
                          Text('Terms', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
                          Text('© 2024 Lushy Sweet', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.white.withValues(alpha: 0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_awesome, color: AdminTheme.primaryBlue, size: 48),
                        const SizedBox(width: 16),
                        Text(
                          'Lushy Sweet',
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AdminTheme.textMain,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Sign in to continue to Admin.', style: TextStyle(color: AdminTheme.textSecondary)),
                    const SizedBox(height: 8),
                    const Text('© 2024 Lushy Sweet. Admin Management System', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label, hint;
  final bool isPassword;
  final TextEditingController controller;
  const _InputField({required this.label, required this.hint, this.isPassword = false, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AdminTheme.textSecondary, fontSize: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}
