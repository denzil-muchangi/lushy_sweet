import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class AuthFormFields extends StatelessWidget {
  final bool isLogin;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmController;
  final TextEditingController usernameController;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController referralCodeController;
  final DateTime? selectedDate;
  final Function(DateTime)? onDateSelected;
  final String? selectedGender;
  final Function(String)? onGenderSelected;
  final bool rememberMe;
  final Function(bool?) onRememberMeChanged;

  const AuthFormFields({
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
    required this.onRememberMeChanged,
    this.selectedDate,
    this.onDateSelected,
    this.selectedGender,
    this.onGenderSelected,
  });

  void _showForgotPasswordDialog(BuildContext context) {
    final resetEmailController = TextEditingController(text: emailController.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Reset Password', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your email address and we will send you a link to reset your password.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Email Address',
              hint: 'john@example.com',
              icon: Icons.email_outlined,
              controller: resetEmailController,
              autofillHints: const [AutofillHints.email],
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<UserProvider>().sendPasswordResetEmail(
                      resetEmailController.text.trim(),
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password reset email sent!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  String errorMessage = 'An error occurred. Please try again.';
                  if (e is FirebaseAuthException) {
                    errorMessage = e.message ?? errorMessage;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(errorMessage)),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGold),
            child: const Text('SEND RESET LINK', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(DateTime.now().year - 18, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGold,
              onPrimary: Colors.black,
              surface: AppTheme.surfaceDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      onDateSelected?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!isLogin) ...[
          CustomTextField(
            label: 'Username',
            hint: 'john_doe',
            icon: Icons.person_outline,
            controller: usernameController,
            autofillHints: const [AutofillHints.username],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'First Name',
                  hint: 'John',
                  icon: Icons.badge_outlined,
                  controller: firstNameController,
                  autofillHints: const [AutofillHints.givenName],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Last Name',
                  hint: 'Doe',
                  icon: Icons.badge_outlined,
                  controller: lastNameController,
                  autofillHints: const [AutofillHints.familyName],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _selectDate(context),
                  child: AbsorbPointer(
                    child: CustomTextField(
                      label: 'Date of Birth',
                      hint: selectedDate == null
                          ? 'Birth Date'
                          : DateFormat('yyyy-MM-dd').format(selectedDate!),
                      icon: Icons.cake_outlined,
                      controller: TextEditingController(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomDropdownField(
                  label: 'Gender',
                  value: selectedGender,
                  items: const ['Male', 'Female', 'Non-binary', 'Other'],
                  onChanged: (value) => onGenderSelected?.call(value!),
                  icon: Icons.wc_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        CustomTextField(
          label: 'Email Address',
          hint: 'john@example.com',
          icon: Icons.email_outlined,
          controller: emailController,
          autofillHints: isLogin
              ? const [AutofillHints.email, AutofillHints.username]
              : const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Password',
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
          controller: passwordController,
          autofillHints:
              isLogin ? const [AutofillHints.password] : const [AutofillHints.newPassword],
        ),
        if (!isLogin) ...[
          const SizedBox(height: 20),
          CustomTextField(
            label: 'Repeat Password',
            hint: '••••••••',
            icon: Icons.lock_reset_outlined,
            isPassword: true,
            controller: passwordConfirmController,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: 20),
          CustomTextField(
            label: 'Referral Code (Optional)',
            hint: 'LUSHY123',
            icon: Icons.card_giftcard,
            controller: referralCodeController,
          ),
        ],
        if (isLogin)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              children: [
                SizedBox(
                  height: 24,
                  width: 24,
                  child: Checkbox(
                    value: rememberMe,
                    onChanged: onRememberMeChanged,
                    activeColor: AppTheme.primaryGold,
                    checkColor: Colors.black,
                    side: const BorderSide(color: Colors.white24),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Remember Me',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _showForgotPasswordDialog(context),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class CustomTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextEditingController controller;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.autofillHints,
    this.keyboardType,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          obscureText: widget.isPassword ? _obscureText : false,
          autofillHints: widget.autofillHints,
          keyboardType: widget.keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
            prefixIcon: Icon(widget.icon, color: AppTheme.primaryGold, size: 20),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  )
                : null,
            filled: true,
            fillColor: AppTheme.surfaceDark,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryGold, width: 1),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}

class CustomDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final Function(String?) onChanged;
  final IconData icon;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          dropdownColor: AppTheme.surfaceDark,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppTheme.primaryGold, size: 20),
            filled: true,
            fillColor: AppTheme.surfaceDark,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryGold, width: 1),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          hint: const Text(
            'Select',
            style: TextStyle(color: Colors.white24, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
