// Central store data — clothing products, categories, banners.
// Ported from the React reference (src/store.js).

class Category {
  final String id;
  final String name;
  final String emoji;
  final String img;
  const Category(this.id, this.name, this.emoji, this.img);
}

class Product {
  final String id;
  final String name;
  final String price;
  final String? originalPrice;
  final String category;
  final String tag;
  final String img;
  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.category,
    required this.tag,
    required this.img,
  });

  /// Numeric value of [price] (e.g. '\$54.99' → 54.99) for cart math.
  double get priceValue => _parseMoney(price);

  /// Numeric value of [originalPrice], or null when there's no markdown.
  double? get originalPriceValue =>
      originalPrice == null ? null : _parseMoney(originalPrice!);

  /// Image gallery for the detail screen: the product's own photo first, then a
  /// couple of same-category photos as alternate views. (The dataset has one
  /// photo per product, so category-mates stand in as extra angles.)
  List<String> get images => [
    img,
    ...getRelatedProducts(this, 2).map((p) => p.img),
  ];
}

/// Strips currency symbols/commas from a price string and parses the number.
double _parseMoney(String s) =>
    double.tryParse(s.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

/// Formats a number as a price string matching the store's convention.
String money(double v) => '\$${v.toStringAsFixed(2)}';

class Banner {
  final String img;
  final String label;
  final String sub;
  const Banner(this.img, this.label, this.sub);
}

const List<Category> kCategories = [
  Category(
    'cat-1',
    'Women',
    '👗',
    'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=200&q=80',
  ),
  Category(
    'cat-2',
    'Men',
    '👔',
    'https://images.unsplash.com/photo-1487222477894-8943e31ef7b2?w=200&q=80',
  ),
  Category(
    'cat-3',
    'Kids',
    '🧒',
    'https://images.unsplash.com/photo-1503944583220-79d8926ad5e2?w=200&q=80',
  ),
  Category(
    'cat-4',
    'Sports',
    '🏃',
    'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=200&q=80',
  ),
  Category(
    'cat-5',
    'Accessories',
    '👜',
    'https://images.unsplash.com/photo-1523170335258-f5ed11844a49?w=200&q=80',
  ),
  Category(
    'cat-6',
    'Shoes',
    '👟',
    'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=200&q=80',
  ),
  Category(
    'cat-7',
    'Sale',
    '🏷️',
    'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=200&q=80',
  ),
  Category(
    'cat-8',
    'New In',
    '✨',
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=200&q=80',
  ),
];

const List<Product> kProducts = [
  Product(
    id: 'p-1',
    name: 'Linen Relaxed Tee',
    price: '\$29.99',
    category: 'Women',
    tag: 'bestseller',
    img:
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=300&q=80',
  ),
  Product(
    id: 'p-2',
    name: 'Floral Midi Dress',
    price: '\$54.99',
    originalPrice: '\$74.99',
    category: 'Women',
    tag: 'sale',
    img:
        'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=300&q=80',
  ),
  Product(
    id: 'p-3',
    name: 'Air Mesh Sneakers',
    price: '\$89.99',
    category: 'Shoes',
    tag: 'new',
    img: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300&q=80',
  ),
  Product(
    id: 'p-4',
    name: 'Denim Oversized Jacket',
    price: '\$79.99',
    originalPrice: '\$99.99',
    category: 'Women',
    tag: 'sale',
    img: 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=300&q=80',
  ),
  Product(
    id: 'p-5',
    name: 'Leather Tote Bag',
    price: '\$64.99',
    category: 'Accessories',
    tag: 'trending',
    img: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=300&q=80',
  ),
  Product(
    id: 'p-6',
    name: 'Slim Fit Chinos',
    price: '\$49.99',
    category: 'Men',
    tag: 'bestseller',
    img:
        'https://images.unsplash.com/photo-1542272454315-4c01d7abdf4a?w=300&q=80',
  ),
  Product(
    id: 'p-7',
    name: 'Cozy Pullover Hoodie',
    price: '\$44.99',
    originalPrice: '\$59.99',
    category: 'Men',
    tag: 'sale',
    img: 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=300&q=80',
  ),
  Product(
    id: 'p-8',
    name: 'Ribbed Knit Sweater',
    price: '\$59.99',
    category: 'Women',
    tag: 'new',
    img:
        'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=300&q=80',
  ),
  Product(
    id: 'p-9',
    name: 'Performance Track Pants',
    price: '\$39.99',
    category: 'Sports',
    tag: 'trending',
    img:
        'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=300&q=80',
  ),
  Product(
    id: 'p-10',
    name: 'Silk Button-Up Shirt',
    price: '\$69.99',
    category: 'Women',
    tag: 'new',
    img:
        'https://images.unsplash.com/photo-1590330297626-d7aff25a0431?w=300&q=80',
  ),
  Product(
    id: 'p-11',
    name: 'Kids Graphic Tee',
    price: '\$24.99',
    category: 'Kids',
    tag: 'bestseller',
    img:
        'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=300&q=80',
  ),
  Product(
    id: 'p-12',
    name: 'High-Rise Skinny Jeans',
    price: '\$64.99',
    originalPrice: '\$84.99',
    category: 'Women',
    tag: 'sale',
    img:
        'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=300&q=80',
  ),
  Product(
    id: 'p-13',
    name: 'Structured Blazer',
    price: '\$129.99',
    category: 'Men',
    tag: 'trending',
    img:
        'https://images.unsplash.com/photo-1593030761757-71fae45fa0e7?w=300&q=80',
  ),
  Product(
    id: 'p-14',
    name: 'Chelsea Ankle Boots',
    price: '\$99.99',
    originalPrice: '\$129.99',
    category: 'Shoes',
    tag: 'sale',
    img:
        'https://images.unsplash.com/photo-1608256246200-53e635b5b65f?w=300&q=80',
  ),
  Product(
    id: 'p-15',
    name: 'Sporty Zip-Up Jacket',
    price: '\$55.99',
    category: 'Sports',
    tag: 'new',
    img:
        'https://images.unsplash.com/photo-1605518216938-7c31b7b14ad0?w=300&q=80',
  ),
  Product(
    id: 'p-16',
    name: 'Wrap Maxi Skirt',
    price: '\$44.99',
    category: 'Women',
    tag: 'new',
    img:
        'https://images.unsplash.com/photo-1583496661160-fb5218afa9a7?w=300&q=80',
  ),
  Product(
    id: 'p-17',
    name: 'Classic Oxford Shirt',
    price: '\$54.99',
    category: 'Men',
    tag: 'bestseller',
    img:
        'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?w=300&q=80',
  ),
  Product(
    id: 'p-18',
    name: 'Crossbody Mini Bag',
    price: '\$34.99',
    originalPrice: '\$49.99',
    category: 'Accessories',
    tag: 'sale',
    img:
        'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=300&q=80',
  ),
  Product(
    id: 'p-19',
    name: 'Kids Denim Overalls',
    price: '\$34.99',
    category: 'Kids',
    tag: 'trending',
    img:
        'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=300&q=80',
  ),
  Product(
    id: 'p-20',
    name: 'Running Shorts Pro',
    price: '\$32.99',
    category: 'Sports',
    tag: 'new',
    img:
        'https://images.unsplash.com/photo-1539185441755-769473a23570?w=300&q=80',
  ),
];

const List<Banner> kBanners = [
  Banner(
    'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=600&q=80',
    'Summer Sale',
    'Up to 50% off',
  ),
  Banner(
    'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=600&q=80',
    'New Collection',
    'Spring / Summer 2026',
  ),
  Banner(
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=600&q=80',
    'Trending Now',
    'Discover top picks',
  ),
];

List<Product> getProductsByTag(String tag, [int limit = 10]) =>
    kProducts.where((p) => p.tag == tag).take(limit).toList();

List<Product> getNewestProducts([int limit = 10]) =>
    kProducts.where((p) => p.tag == 'new').take(limit).toList();

/// Products in [category] (by display name), for category browsing & related
/// items on the product screen.
List<Product> getProductsByCategory(String category, [int limit = 10]) =>
    kProducts.where((p) => p.category == category).take(limit).toList();

/// Products in the same category as [p] (excluding itself) — used as "related"
/// items and gallery thumbnails on the product detail screen.
List<Product> getRelatedProducts(Product p, [int limit = 6]) =>
    kProducts
        .where((o) => o.category == p.category && o.id != p.id)
        .take(limit)
        .toList();
