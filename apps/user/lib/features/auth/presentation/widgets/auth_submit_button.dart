import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class AuthSubmitButton extends StatefulWidget {
  final bool isLogin;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmController;
  final TextEditingController usernameController;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController referralCodeController;
  final DateTime? selectedDate;
  final String? selectedGender;
  final bool rememberMe;

  const AuthSubmitButton({
    super.key,
    required this.isLogin,
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmController,
    required this.usernameController,
    required this.firstNameController,
    required this.lastNameController,
    required this.referralCodeController,
    required this.rememberMe,
    this.selectedDate,
    this.selectedGender,
  });

  @override
  State<AuthSubmitButton> createState() => _AuthSubmitButtonState();
}

class _AuthSubmitButtonState extends State<AuthSubmitButton> {
  bool _isLoading = false;

  bool _isValidEmail(String email) {
    final emailLower = email.toLowerCase();
    // Basic email regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    
    if (!emailRegex.hasMatch(email)) return false;
    
    // Check for "test" or "fake" in the email
    if (emailLower.contains('test') || emailLower.contains('fake')) {
      return false;
    }
    
    return true;
  }

  bool _isStrongPassword(String password) {
    // Minimum 8 characters
    if (password.length < 8) return false;
    // Contains at least one uppercase letter
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    // Contains at least one lowercase letter
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    // Contains at least one digit
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    // Contains at least one special character
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;
    
    return true;
  }

  int _calculateAge(DateTime birthDate) {
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> _handleAuth() async {
    final email = widget.emailController.text.trim();
    final password = widget.passwordController.text.trim();
    final passwordConfirm = widget.passwordConfirmController.text.trim();

    if (email.isEmpty || password.isEmpty || (!widget.isLogin && (passwordConfirm.isEmpty || widget.selectedDate == null || widget.selectedGender == null))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    if (!_isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid, non-test email address')),
      );
      return;
    }

    if (!widget.isLogin) {
      if (!_isStrongPassword(password)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Password must be at least 8 characters long and include uppercase, lowercase, a number, and a special character.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
        return;
      }

      if (password != passwordConfirm) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match')),
        );
        return;
      }

      final age = _calculateAge(widget.selectedDate!);
      if (age < 18) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be at least 18 years old to register')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      if (widget.isLogin) {
        await context.read<UserProvider>().login(email, password);
      } else {
        await context.read<UserProvider>().signup(
              email: email,
              password: password,
              username: widget.usernameController.text.trim(),
              firstName: widget.firstNameController.text.trim(),
              lastName: widget.lastNameController.text.trim(),
              age: _calculateAge(widget.selectedDate!),
              gender: widget.selectedGender,
              referralCode: widget.referralCodeController.text.trim(),
            );
      }
      // Save credentials for autofill after successful auth
      // For Login: only save if rememberMe is checked
      // For Sign Up: always offer to save the new credentials
      if (!widget.isLogin || widget.rememberMe) {
        TextInput.finishAutofillContext(shouldSave: true);
      } else {
        TextInput.finishAutofillContext(shouldSave: false);
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'An error occurred. Please try again.';
        
        if (e is FirebaseAuthException) {
          switch (e.code) {
            case 'email-already-in-use':
              errorMessage = 'This email is already registered to another account.';
              break;
            case 'weak-password':
              errorMessage = 'The password provided is too weak.';
              break;
            case 'invalid-email':
              errorMessage = 'The email address is badly formatted.';
              break;
            case 'user-not-found':
            case 'wrong-password':
            case 'invalid-credential':
              errorMessage = 'Invalid email or password.';
              break;
            default:
              errorMessage = e.message ?? errorMessage;
          }
        } else if (e.toString().contains('Username')) {
          // Catch our custom username exception
          errorMessage = e.toString().replaceFirst('Exception: ', '');
        } else {
          errorMessage = e.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleAuth,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2,
                ),
              )
            : Text(
                widget.isLogin ? 'LOGIN' : 'SIGN UP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
      ),
    );
  }
}
