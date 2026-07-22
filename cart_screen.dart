import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/cart_model.dart';
import '../widgets/store_components.dart';

/// Cart screen — generated from your App Builder design.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          Expanded(
            child: SafeArea(
              top: true,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CartItemList(cardRadius: 12.0, showQty: true, stepperLayout: 'row', showDelete: false, deletePosition: 'top', marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    Consumer<CartModel>(builder: (_, cart, __) => cart.isEmpty ? const SizedBox.shrink() : OrderSummary(checkoutLabel: 'Checkout', cardRadius: 12.0, buttonRadius: 12.0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent)),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
  }
}
