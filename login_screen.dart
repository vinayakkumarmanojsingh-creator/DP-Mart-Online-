import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import '../widgets/auth_widgets.dart';
import 'register_screen.dart';

/// Reusable login form — used full-screen at checkout and embedded in the
/// Settings tab. Fields are demo-filled; submitting marks the session logged in
/// (so checkout and Settings share one login) and then runs [onSubmit].
class LoginForm extends StatefulWidget {
  final VoidCallback onSubmit;
  final VoidCallback onRegister;
  const LoginForm({super.key, required this.onSubmit, required this.onRegister});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _email = TextEditingController(text: 'demo@shop.app');
  final _password = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<CartModel>().logIn();
    widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Icon(Icons.lock_outline, size: 56, color: AppTheme.primary),
        const SizedBox(height: 16),
        const Text(
          'Welcome back',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sign in to continue',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 28),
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
        AuthButton(label: 'Log In', onTap: _submit),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account? ",
              style: TextStyle(color: Colors.black54),
            ),
            GestureDetector(
              onTap: widget.onRegister,
              child: Text(
                'Register',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Full-screen login shown at checkout. Logging in completes the order via
/// [onSuccess]; a Register link and a floating close button are provided.
class LoginScreen extends StatelessWidget {
  final VoidCallback onSuccess;
  const LoginScreen({super.key, required this.onSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LoginForm(
                onSubmit: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  onSuccess();
                },
                onRegister: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RegisterScreen(onSuccess: onSuccess),
                  ),
                ),
              ),
            ),
          ),
          AuthCloseButton(onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
