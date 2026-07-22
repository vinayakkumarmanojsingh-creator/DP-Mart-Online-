import 'package:flutter/foundation.dart' hide Category;
import '../data/catalog.dart';

/// The selected bottom-tab index, shared app-wide so a home-screen category
/// tap can jump to the Categories tab (mirrors the builder preview).
final ValueNotifier<int> appTab = ValueNotifier<int>(0);

/// One line in the cart: a product, an optional size, and a quantity.
class CartLine {
  final Product product;
  final String? size;
  int qty;
  CartLine(this.product, {this.size, this.qty = 1});

  double get lineTotal => product.priceValue * qty;
}

/// The shopping cart. Exposed app-wide through Provider.
class CartModel extends ChangeNotifier {
  final List<CartLine> _lines = [];
  List<CartLine> get lines => List.unmodifiable(_lines);

  bool get isEmpty => _lines.isEmpty;
  int get itemCount => _lines.fold(0, (s, l) => s + l.qty);
  double get subtotal => _lines.fold(0.0, (s, l) => s + l.lineTotal);
  double get shipping => _lines.isEmpty ? 0 : 4.99;
  double get total => subtotal + shipping;

  // The active category for the Categories screen; a home category tap sets it.
  Category _selectedCategory = kCategories.first;
  Category get selectedCategory => _selectedCategory;
  void selectCategory(Category c) {
    if (c.id == _selectedCategory.id) return;
    _selectedCategory = c;
    notifyListeners();
  }

  // Wishlist (seeded with a few products by default).
  final Set<String> _wishlist = {for (final p in kProducts.take(3)) p.id};
  bool isWishlisted(Product p) => _wishlist.contains(p.id);
  void toggleWishlist(Product p) {
    if (!_wishlist.add(p.id)) _wishlist.remove(p.id);
    notifyListeners();
  }

  void clearWishlist() {
    if (_wishlist.isEmpty) return;
    _wishlist.clear();
    notifyListeners();
  }

  List<Product> get wishlistProducts =>
      kProducts.where((p) => _wishlist.contains(p.id)).toList();

  // Session login state, shared by checkout and the Settings tab.
  bool _loggedIn = false;
  bool get isLoggedIn => _loggedIn;
  void logIn() {
    if (_loggedIn) return;
    _loggedIn = true;
    notifyListeners();
  }

  void logOut() {
    if (!_loggedIn) return;
    _loggedIn = false;
    notifyListeners();
  }

  void add(Product p, {String? size, int qty = 1}) {
    final existing =
        _lines.where((l) => l.product.id == p.id && l.size == size).toList();
    if (existing.isNotEmpty) {
      existing.first.qty += qty;
    } else {
      _lines.add(CartLine(p, size: size, qty: qty));
    }
    notifyListeners();
  }

  void increment(CartLine line) {
    line.qty++;
    notifyListeners();
  }

  /// Decrements quantity; removes the line entirely when it would hit zero.
  void decrement(CartLine line) {
    if (line.qty > 1) {
      line.qty--;
    } else {
      _lines.remove(line);
    }
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
