import 'package:flutter/material.dart';
import '../data/catalog.dart';
import '../widgets/store_components.dart';

/// Product detail screen — generated from your App Builder design.
/// Receives the [product] the user tapped.
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SafeArea(bottom: false, child: StoreAppBar(backgroundColor: const Color(0xFFFFFFFF), iconColor: const Color(0xFF333333), logoType: 'text', logoText: 'Product', logoImage: '', centerTitle: true, menuEnabled: true, menuIcon: Icons.menu, notifEnabled: true, notifIcon: Icons.notifications, cartEnabled: true, cartIcon: Icons.shopping_cart)),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ProductGallery(product: product, imageHeight: 320.0, cardRadius: 12.0, showThumbnails: true, thumbnailPosition: 'below', marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    ProductInfo(product: product, showRating: true, rating: '4.8', marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    SizeSelector(sizes: ['S', 'M', 'L', 'XL'], showColors: true, cardRadius: 12.0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    ProductActions(product: product, addLabel: 'Add to Cart', buyLabel: 'Buy Now', showBuyNow: true, buttonRadius: 12.0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
