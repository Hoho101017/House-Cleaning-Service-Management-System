import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:housekeeping_management_system/core/named_routes/app_routes.dart';

import 'authentication_ui.dart';

const _minPasswordLength = 6;

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  //----------User Sign Up with Supabase Authentication--------------

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {'full_name': _nameController.text.trim()},
      );
      if (!mounted) return;

      if (response.user == null) {
        _showMessage('Registration could not be completed.', isError: true);
        return;
      }

      _showMessage('Account created successfully!');
      _goToLogin();
    } on AuthException catch (e) {
      _showMessage('Sign up failed: ${e.message}', isError: true);
    } catch (_) {
      _showMessage('Something went wrong. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : authNavyBlue,
      ),
    );
  }

  //---------------------------- Validation Functions ----------------------------

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    if (value.length < _minPasswordLength) {
      return 'Password must be at least $_minPasswordLength characters';
    }
    return null;
  }

  //---------------------------- Build Method ----------------------------

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Your Account',
      header: const AuthHeader(
        icon: Icons.person_add_alt_1,
        title: 'Create Account',
        subtitle: 'Register to get started',
      ),
      card: AuthCard(
        formKey: _formKey,
        title: 'Personal Information',
        children: [
          AuthTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
            validator: _validateName,
          ),
          const SizedBox(height: 20),
          AuthTextField(
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
          ),
          const SizedBox(height: 20),
          AuthPasswordField(
            controller: _passwordController,
            validator: _validatePassword,
          ),
          const SizedBox(height: 28),
          AuthSubmitButton(
            label: 'CREATE ACCOUNT',
            isLoading: _isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: 20),
          AuthSwitchLink(
            prompt: 'Already have an account?',
            actionLabel: 'Login',
            onPressed: _goToLogin,
          ),
        ],
      ),
    );
  }
}
