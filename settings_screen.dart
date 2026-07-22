import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'notifications_screen.dart';
import 'account_screens.dart';

/// Settings tab — a fixed, non-editable screen styled from the app theme.
/// Gated by login: shows the login form until the user signs in (shared with
/// checkout), then the account/settings list like a typical e-commerce app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<CartModel>().isLoggedIn;
    if (!loggedIn) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: LoginForm(
            onSubmit: () {},
            onRegister: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RegisterScreen(onSuccess: () {}),
              ),
            ),
          ),
        ),
      );
    }
    return const _SettingsContent();
  }
}

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

class _SettingsContent extends StatelessWidget {
  const _SettingsContent();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Settings',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          // Profile header.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.primary,
                  child: const Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Demo User',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 2),
                    Text('demo@shop.app',
                        style: TextStyle(color: Colors.black54, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _tile(context, Icons.location_on_outlined, 'Shipping Addresses',
              onTap: () => _push(context, const ShippingAddressesScreen())),
          _tile(context, Icons.credit_card_outlined, 'Payment Methods',
              onTap: () => _push(context, const PaymentMethodsScreen())),
          _tile(context, Icons.favorite_border, 'Wishlist',
              onTap: () => _push(context, const WishlistScreen())),
          _tile(context, Icons.notifications_outlined, 'Notifications',
              onTap: () => _push(context, const NotificationsScreen())),
          _tile(context, Icons.help_outline, 'Help & Support',
              onTap: () => _push(context, const HelpSupportScreen())),
          _tile(context, Icons.info_outline, 'About'),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.read<CartModel>().logOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Log Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: BorderSide(color: AppTheme.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label,
      {VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, color: Colors.black38),
      onTap: onTap ??
          () => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('$label — demo')),
            ),
    );
  }
}
