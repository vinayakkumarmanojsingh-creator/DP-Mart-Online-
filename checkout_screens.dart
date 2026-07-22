import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_widgets.dart';

/// Checkout flow steps — Shipping Address then Payment — fixed, non-editable
/// screens styled from the app theme. Payment's "Place Order" runs the supplied
/// [onPlaceOrder] (which clears the cart and shows the success screen).

PreferredSizeWidget _bar(String title) => AppBar(
  backgroundColor: Colors.white,
  foregroundColor: Colors.black87,
  elevation: 0.5,
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
);

Widget _bottomBar(Widget child) => Container(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
  decoration: const BoxDecoration(
    color: Colors.white,
    boxShadow: [
      BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, -2)),
    ],
  ),
  child: SafeArea(top: false, child: child),
);

class _SelectCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _SelectCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primary.withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(
            color: selected ? AppTheme.primary : const Color(0xFFEDEEF3),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 13)),
                ],
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: selected ? AppTheme.primary : Colors.black38,
          ),
        ]),
      ),
    );
  }
}

class CheckoutAddressScreen extends StatefulWidget {
  final VoidCallback onPlaceOrder;
  const CheckoutAddressScreen({super.key, required this.onPlaceOrder});

  @override
  State<CheckoutAddressScreen> createState() => _CheckoutAddressScreenState();
}

class _CheckoutAddressScreenState extends State<CheckoutAddressScreen> {
  int _sel = 0;
  static const _addresses = [
    ('Home', Icons.home_outlined, '221B Baker Street, London, NW1 6XE'),
    ('Work', Icons.work_outline,
        '12 Tech Park, Suite 400, San Francisco, CA 94107'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _bar('Shipping Address'),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Deliver to',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              for (int i = 0; i < _addresses.length; i++)
                _SelectCard(
                  selected: _sel == i,
                  icon: _addresses[i].$2,
                  title: _addresses[i].$1,
                  subtitle: _addresses[i].$3,
                  onTap: () => setState(() => _sel = i),
                ),
            ],
          ),
        ),
        _bottomBar(
          AuthButton(
            label: 'Continue to Payment',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    CheckoutPaymentScreen(onPlaceOrder: widget.onPlaceOrder),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class CheckoutPaymentScreen extends StatefulWidget {
  final VoidCallback onPlaceOrder;
  const CheckoutPaymentScreen({super.key, required this.onPlaceOrder});

  @override
  State<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends State<CheckoutPaymentScreen> {
  int _sel = 0;
  static const _methods = [
    ('Visa •••• 4242', Icons.credit_card, ''),
    ('Mastercard •••• 5678', Icons.credit_card, ''),
    ('Cash on Delivery', Icons.payments_outlined, 'Pay when you receive'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _bar('Payment'),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Pay with',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              for (int i = 0; i < _methods.length; i++)
                _SelectCard(
                  selected: _sel == i,
                  icon: _methods[i].$2,
                  title: _methods[i].$1,
                  subtitle: _methods[i].$3,
                  onTap: () => setState(() => _sel = i),
                ),
            ],
          ),
        ),
        _bottomBar(
          AuthButton(label: 'Place Order', onTap: widget.onPlaceOrder),
        ),
      ]),
    );
  }
}
