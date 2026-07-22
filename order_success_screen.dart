import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/cart_model.dart';
import '../widgets/auth_widgets.dart';

/// Order-placed success screen — a fixed, non-editable screen styled from the
/// app theme. Shown after checkout with an animated check, then offers Go to
/// Home / See Orders.
class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(int tab) {
    appTab.value = tab;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _SuccessCheck(controller: _c, color: AppTheme.primary)),
              const SizedBox(height: 28),
              const Text(
                'Order Placed!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thank you for your purchase. Your order is confirmed and on its way.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 36),
              AuthButton(label: 'Go to Home', onTap: () => _go(0)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _go(2),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                  ),
                ),
                child: const Text('See Orders',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated success badge: an elastic-popping filled circle with a check, a
/// soft halo, and an expanding fading ring.
class _SuccessCheck extends StatelessWidget {
  final Animation<double> controller;
  final Color color;
  const _SuccessCheck({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pop = Curves.elasticOut.transform(controller.value.clamp(0.0, 1.0));
        final ring = Curves.easeOut.transform(controller.value);
        return SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1 - ring).clamp(0.0, 1.0),
                child: Container(
                  width: 70 + ring * 80,
                  height: 70 + ring * 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: color.withValues(alpha: 0.4), width: 2),
                  ),
                ),
              ),
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
              ),
              Transform.scale(
                scale: pop,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.white, size: 54),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
