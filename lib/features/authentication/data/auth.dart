// Show failure message
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

// What happened after the first admin account was created.
enum SignUpResult {
  // The admin is already logged in (email confirmation is switched off).
  signedIn,

  // Supabase sent a confirmation email; the admin must confirm, then log in.
  needsEmailConfirmation,
}

const minPasswordLength = 8;

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Email is required';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

// Unable empty password
String? validateLoginPassword(String? value) {
  if ((value ?? '').isEmpty) return 'Password is required';
  return null;
}

// Sign up: the password rule for a new admin account.
String? validateNewPassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Password is required';
  if (password.length < minPasswordLength) {
    return 'Use at least $minPasswordLength characters';
  }
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if ((value ?? '').isEmpty) return 'Please confirm your password';
  if (value != password) return 'Passwords do not match';
  return null;
}
