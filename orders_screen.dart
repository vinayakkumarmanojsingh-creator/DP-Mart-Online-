import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import '../data/catalog.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Orders tab — a fixed, non-editable screen styled from the app theme. Gated
/// by the same session login as checkout and Settings: shows the login form
/// until the user signs in, then a list of (demo) past orders.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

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
    return const _OrdersContent();
  }
}

class _OrdersContent extends StatelessWidget {
  const _OrdersContent();

  static const _statuses = ['Delivered', 'Shipped', 'Processing', 'Delivered'];
  static const _dates = ['Jun 18, 2026', 'Jun 22, 2026', 'Jun 24, 2026', 'Jun 10, 2026'];

  Color _statusColor(String s) => switch (s) {
    'Delivered' => const Color(0xFF2E9E5B),
    'Shipped' => AppTheme.primary,
    _ => const Color(0xFFE08A00),
  };

  @override
  Widget build(BuildContext context) {
    final products = kProducts.take(4).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('My Orders',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          for (int i = 0; i < products.length; i++)
            _orderCard(products[i], 10234 - i, _statuses[i], _dates[i]),
        ],
      ),
    );
  }

  Widget _orderCard(Product p, int number, String status, String date) {
    final statusColor = _statusColor(status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: const Color(0xFFEDEEF3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Order #$number',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: Image.network(
                  p.img,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 54,
                    height: 54,
                    color: const Color(0xFFEDEEF3),
                    child: const Icon(Icons.image, color: Colors.black26),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('$date · 1 item',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12.5)),
                  ],
                ),
              ),
              Text(p.price,
                  style: TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
