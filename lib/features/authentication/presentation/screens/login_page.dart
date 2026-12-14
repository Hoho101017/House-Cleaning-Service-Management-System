import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../home/presentation/home_page.dart';
import 'signup_page.dart';
import 'authentication_ui.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ------LOGIN FUNCTIONALITY BY SUPABASE-------------------

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;

      _showMessage('Login successful!');
      _openHome();
    } on AuthException catch (e) {
      _showMessage('Login failed: ${e.message}', isError: true);
    } catch (_) {
      _showMessage('Something went wrong. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage()),
    );
  }

  void _openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignUpPage()),
    );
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

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    return null;
  }

  // -----------LOGIN BUILDER-------------------

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Login',
      header: const AuthHeader(
        icon: Icons.login,
        title: 'Welcome Back!',
        subtitle: 'Please login to continue',
      ),
      card: AuthCard(
        formKey: _formKey,
        title: 'Login Details',
        children: [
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
            label: 'LOGIN',
            isLoading: _isLoading,
            onPressed: _login,
          ),
          const SizedBox(height: 20),
          AuthSwitchLink(
            prompt: "Don't have an account?",
            actionLabel: 'Sign Up',
            onPressed: _openSignUp,
          ),
        ],
      ),
    );
  }
}
