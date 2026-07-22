import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import '../widgets/auth_widgets.dart';
import 'product_detail_screen.dart';

/// Fixed, non-editable account sub-screens reached from Settings — Shipping
/// Addresses, Payment Methods, Wishlist and Help & Support. All styled from the
/// app theme ([AppTheme.primary] / [AppTheme.radius]).

PreferredSizeWidget _bar(String title) => AppBar(
  backgroundColor: Colors.white,
  foregroundColor: Colors.black87,
  elevation: 0.5,
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
);

void _demo(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));

Widget _badge(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
  decoration: BoxDecoration(
    color: AppTheme.primary.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text(text,
      style: TextStyle(
          color: AppTheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.w600)),
);

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(AppTheme.radius),
  border: Border.all(color: const Color(0xFFEDEEF3)),
);

// ─── Shipping Addresses ────────────────────────────────────
class ShippingAddressesScreen extends StatelessWidget {
  const ShippingAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const addresses = [
      ('Home', Icons.home_outlined,
          '221B Baker Street, London, NW1 6XE', true),
      ('Work', Icons.work_outline,
          '12 Tech Park, Suite 400, San Francisco, CA 94107', false),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _bar('Shipping Addresses'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (label, icon, addr, isDefault) in addresses)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(icon, color: AppTheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(label,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (isDefault) ...[
                      const SizedBox(width: 8),
                      _badge('Default'),
                    ],
                    const Spacer(),
                    const Icon(Icons.edit_outlined,
                        size: 18, color: Colors.black45),
                  ]),
                  const SizedBox(height: 8),
                  const Text('Demo User',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(addr,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 13)),
                ],
              ),
            ),
          const SizedBox(height: 4),
          AuthButton(
              label: 'Add New Address',
              onTap: () => _demo(context, 'Add address — demo')),
        ],
      ),
    );
  }
}

// ─── Payment Methods ───────────────────────────────────────
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const cards = [
      ('Visa', '4242', true),
      ('Mastercard', '5678', false),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _bar('Payment Methods'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (brand, last4, isDefault) in cards)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Row(children: [
                Icon(Icons.credit_card, color: AppTheme.primary),
                const SizedBox(width: 12),
                Text('$brand •••• $last4',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (isDefault) ...[const SizedBox(width: 8), _badge('Default')],
                const Spacer(),
                const Icon(Icons.more_vert, size: 18, color: Colors.black45),
              ]),
            ),
          const SizedBox(height: 4),
          AuthButton(
              label: 'Add Payment Method',
              onTap: () => _demo(context, 'Add card — demo')),
        ],
      ),
    );
  }
}

// ─── Wishlist ──────────────────────────────────────────────
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CartModel>();
    final products = model.wishlistProducts;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text('Wishlist',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (products.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear all',
              color: AppTheme.primary,
              onPressed: () => context.read<CartModel>().clearWishlist(),
            ),
        ],
      ),
      body: products.isEmpty
          ? const Center(
              child: Text('Your wishlist is empty',
                  style: TextStyle(color: Colors.black45)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final p in products)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p),
                      ),
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: _cardDecoration(),
                      child: Row(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                          child: Image.network(
                            p.img,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 56,
                              height: 56,
                              color: const Color(0xFFEDEEF3),
                              child:
                                  const Icon(Icons.image, color: Colors.black26),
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
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(p.price,
                                  style: TextStyle(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.favorite, color: AppTheme.primary),
                          onPressed: () =>
                              context.read<CartModel>().toggleWishlist(p),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
    );
  }
}

// ─── Help & Support ────────────────────────────────────────
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      ('How do I track my order?',
          'Open the Orders tab to see the status of every order in real time.'),
      ('What is the return policy?',
          'Items can be returned within 30 days of delivery for a full refund.'),
      ('How do I change my address?',
          'Go to Settings > Shipping Addresses to add or edit addresses.'),
    ];
    Widget contact(IconData icon, String title, String sub) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right, color: Colors.black38),
        onTap: () => _demo(context, '$title — demo'),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _bar('Help & Support'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          contact(Icons.mail_outline, 'Email Us', 'support@shop.app'),
          contact(Icons.chat_bubble_outline, 'Live Chat', 'Avg. reply in 2 min'),
          contact(Icons.call_outlined, 'Call Us', '+1 800 123 456'),
          const SizedBox(height: 16),
          const Text('FAQs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          for (final (q, a) in faqs)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: AppTheme.primary,
              collapsedIconColor: Colors.black45,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              title: Text(q,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(a,
                      style: const TextStyle(color: Colors.black54)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
