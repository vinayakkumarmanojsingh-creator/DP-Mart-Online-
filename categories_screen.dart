import 'package:flutter/material.dart';
import '../widgets/store_components.dart';

/// Categories screen — generated from your App Builder design.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          CategoryBar(marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
          Expanded(
            child: SafeArea(
              top: true,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CategoryGrid(columns: 2, imageHeight: 130.0, cardRadius: 12.0, buttonRadius: 12.0, textAlign: 'left', showHeart: true, showPrice: true, showAddButton: true, marginVH: [0.0, 0.0], padding: [12.0, 15.0, 12.0, 15.0], background: Colors.transparent),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
  }
}
