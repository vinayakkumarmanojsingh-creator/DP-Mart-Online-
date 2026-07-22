import 'package:flutter/material.dart';
import '../widgets/store_components.dart';

/// Home screen — generated from your App Builder design.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          SafeArea(bottom: false, child: StoreAppBar(backgroundColor: const Color(0xFFFFFFFF), iconColor: const Color(0xFF333333), logoType: 'text', logoText: 'My Store', logoImage: '', centerTitle: true, menuEnabled: true, menuIcon: Icons.menu, notifEnabled: true, notifIcon: Icons.notifications, cartEnabled: true, cartIcon: Icons.shopping_cart)),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    BannerCarousel(slideCount: 3, height: 170.0, borderRadius: 12.0, autoPlay: true, showTitle: true, showSubtitle: true, showDots: true, dotsPosition: 'below', marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    StoreSearchBar(placeholder: 'Search fashion...', height: 40.0, borderRadius: 12.0, fieldColor: const Color(0xFFF1F2F4), iconColor: const Color(0xFF888888), showLeftIcon: true, leftIcon: 0, showFilter: true, rightIcon: 0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    CategoryStrip(grid: false, shape: 'circle', radius: 12.0, leadPadding: 15.0, itemSpacing: 10.0, marginVH: [0.0, 0.0], padding: [12.0, 0.0, 12.0, 0.0], background: Colors.transparent),
                    FeaturedBanner(title: 'Summer Collection', subtitle: 'Fresh arrivals just in', cta: 'Shop Now', borderRadius: 12.0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                    ProductGrid(title: 'Gallery', section: 'trending', itemCount: 6, columns: 2, showHeart: true, showPrice: true, showAddButton: true, imageHeight: 170.0, textAlign: 'left', cardRadius: 12.0, buttonRadius: 12.0, bottomPadding: 0.0, headerSpacing: 8.0, crossSpacing: 10.0, mainSpacing: 10.0, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
  }
}
