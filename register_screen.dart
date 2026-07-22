import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import '../widgets/auth_widgets.dart';

/// Sign-up screen reached from the login screen — a fixed, non-editable screen
/// styled from [AppTheme.primary]. Fields come pre-filled (demo); creating the
/// account completes the order via [onSuccess]. A floating close button
/// dismisses it back to login.
class RegisterScreen extends StatefulWidget {
  /// Called after sign-up to finish placing the order.
  final VoidCallback onSuccess;
  const RegisterScreen({super.key, required this.onSuccess});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController(text: 'Demo User');
  final _email = TextEditingController(text: 'demo@shop.app');
  final _password = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _register() {
    // Mark logged in, dismiss the whole auth flow, and complete the order.
    context.read<CartModel>().logIn();
    Navigator.of(context).popUntil((r) => r.isFirst);
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Icon(Icons.person_add_alt, size: 56, color: AppTheme.primary),
                  const SizedBox(height: 16),
                  const Text(
                    'Create account',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign up to complete your order',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 28),
                  AuthField(
                    controller: _name,
                    label: 'Full name',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 14),
                  AuthField(
                    controller: _email,
                    label: 'Email',
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthField(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscure: true,
                  ),
                  const SizedBox(height: 24),
                  AuthButton(label: 'Create Account', onTap: _register),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(color: Colors.black54),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Log In',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AuthCloseButton(onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
