import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/catalog.dart';
import '../state/cart_model.dart';
import '../theme/app_theme.dart';
import '../screens/product_detail_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/login_screen.dart';
import '../screens/checkout_screens.dart';
import '../screens/order_success_screen.dart';

// ════════════════════════════════════════════════════════════════════════
// Reusable storefront widgets. Each screen composes these. Every visual knob
// the App Builder exposes (radii, alignment, sizes, colors, spacing, toggles)
// is a constructor argument here, so the exported app renders pixel-for-pixel
// the same as the builder preview.
// ════════════════════════════════════════════════════════════════════════

Color get _accent => AppTheme.primary;

/// Picks the products for a section by key ('trending', 'new', or 'all').
List<Product> productsForSection(String key, int count) {
  switch (key) {
    case 'trending':
      return [
        ...getProductsByTag('trending', count),
        ...getProductsByTag('bestseller', count),
      ].take(count).toList();
    case 'new':
      return getNewestProducts(count);
    default:
      return kProducts.take(count).toList();
  }
}

Widget _netImage(
  String url, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.network(
    url,
    height: height,
    width: width,
    fit: fit,
    loadingBuilder: (c, child, prog) => prog == null
        ? child
        : Container(height: height, width: width, color: const Color(0xFFEDEEF3)),
    errorBuilder: (c, e, s) => Container(
      height: height,
      width: width,
      color: const Color(0xFFEDEEF3),
      child: const Icon(Icons.image, color: Colors.black26),
    ),
  );
}

/// A Google Font [TextStyle] for the Text Block's per-block font, falling back
/// to [base] on any error (e.g. an unknown family).
TextStyle _gfont(String family, TextStyle base) {
  try {
    return GoogleFonts.getFont(family, textStyle: base);
  } catch (_) {
    return base;
  }
}

CrossAxisAlignment _crossFor(String align) => align == 'center'
    ? CrossAxisAlignment.center
    : align == 'right'
    ? CrossAxisAlignment.end
    : CrossAxisAlignment.start;

Widget _sectionHeader(String title) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Flexible(
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        overflow: TextOverflow.ellipsis,
      ),
    ),
    Text(
      'See all',
      style: TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  ],
);

void _openProduct(BuildContext context, Product p) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
  );
}

void _addToCart(BuildContext context, Product p, {String? size}) {
  context.read<CartModel>().add(p, size: size);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Added "${p.name}" to cart'),
        backgroundColor: _accent,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

// ─── BLOCK CHROME ───────────────────────────────────────────
/// The per-block outer spacing & background every component carries in the
/// builder. Applies the margin / padding / background a placed block declares so
/// it matches the design exactly.
///
/// * [marginVH] is `[vertical, horizontal]`.
/// * [padding] is `[top, right, bottom, left]` (CSS order).
class BlockChrome extends StatelessWidget {
  final List<double> marginVH;
  final List<double> padding;
  final Color background;
  final Widget child;
  const BlockChrome({
    super.key,
    this.marginVH = const [0, 0],
    this.padding = const [0, 0, 0, 0],
    this.background = Colors.transparent,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: marginVH[0],
        horizontal: marginVH[1],
      ),
      color: background,
      child: Padding(
        // [top, right, bottom, left] → LTRB
        padding: EdgeInsets.fromLTRB(
          padding[3],
          padding[0],
          padding[1],
          padding[2],
        ),
        child: child,
      ),
    );
  }
}

// ─── STORE BLOCK BASE ───────────────────────────────────────
/// Base class for every placed block. Each block declares its own layout —
/// [marginVH] (`[vertical, horizontal]`), [padding] (`[top, right, bottom,
/// left]`) and [background] — and implements [content]; the chrome is applied
/// automatically via [BlockChrome]. This keeps the generated screen code clean:
/// the layout lives inline on each component rather than in an outer wrapper.
abstract class StoreBlock extends StatelessWidget {
  final List<double> marginVH;
  final List<double> padding;
  final Color background;
  const StoreBlock({
    super.key,
    this.marginVH = const [0, 0],
    this.padding = const [0, 0, 0, 0],
    this.background = Colors.transparent,
  });

  /// The block's own widget, wrapped in [BlockChrome] by [build].
  Widget content(BuildContext context);

  @override
  Widget build(BuildContext context) => BlockChrome(
    marginVH: marginVH,
    padding: padding,
    background: background,
    child: content(context),
  );
}

// ─── APP BAR ────────────────────────────────────────────────
/// The designed top bar: menu / logo / notification + cart icons. Tapping it
/// pops when the screen was pushed (matches the builder's back affordance).
class StoreAppBar extends StatelessWidget {
  final Color backgroundColor;
  final Color iconColor;
  final String logoType;
  final String logoText;
  final String logoImage;
  final bool centerTitle;
  final bool menuEnabled;
  final bool notifEnabled;
  final bool cartEnabled;
  final IconData menuIcon;
  final IconData notifIcon;
  final IconData cartIcon;
  const StoreAppBar({
    super.key,
    this.backgroundColor = Colors.white,
    this.iconColor = const Color(0xFF333333),
    this.logoType = 'text',
    this.logoText = 'Brand Logo',
    this.logoImage = '',
    this.centerTitle = true,
    this.menuEnabled = true,
    this.notifEnabled = true,
    this.cartEnabled = true,
    this.menuIcon = Icons.menu,
    this.notifIcon = Icons.notifications,
    this.cartIcon = Icons.shopping_cart,
  });

  Widget _logo() {
    if (logoType == 'image' && logoImage.isNotEmpty) {
      return logoImage.startsWith('assets/')
          ? Image.asset(logoImage, height: 24, fit: BoxFit.contain)
          : _netImage(logoImage, height: 24, fit: BoxFit.contain);
    }
    return Text(
      logoText,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: iconColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;
    final bar = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor == Colors.transparent ? Colors.white : backgroundColor,
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      // Stack so the title is truly centred across the full width, not within
      // the leftover space between the leading / trailing icons.
      child: Stack(
        children: [
          Row(
            children: [
              // On a pushed route (product detail) the bar navigates back, so
              // the leading icon is always a back arrow — never the hamburger.
              if (menuEnabled || canPop)
                Icon(canPop ? Icons.arrow_back : menuIcon,
                    size: 22, color: iconColor),
              const Spacer(),
              if (notifEnabled)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                  child: Icon(notifIcon, size: 22, color: iconColor),
                ),
              if (notifEnabled && cartEnabled) const SizedBox(width: 12),
              if (cartEnabled)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // Open the Cart tab, popping any pushed route first so the
                  // tab shell (and cart) becomes visible — mirrors the bell.
                  onTap: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    appTab.value = 3;
                  },
                  child: Icon(cartIcon, size: 22, color: iconColor),
                ),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: centerTitle ? 0 : 30),
                  child: _logo(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // On a pushed route (product detail) the bar navigates back; on a tab
    // screen with a drawer, the menu icon opens the navigation drawer.
    if (canPop) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: bar,
      );
    }
    if (hasDrawer) {
      return Stack(
        children: [
          bar,
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 56,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
      );
    }
    return bar;
  }
}

// ─── SEARCH BAR ─────────────────────────────────────────────
class StoreSearchBar extends StoreBlock {
  final String placeholder;
  final double height;
  final double borderRadius;
  final Color fieldColor;
  final Color iconColor;
  final bool showLeftIcon;
  final int leftIcon;
  final bool showFilter;
  final int rightIcon;
  const StoreSearchBar({
    super.key,
    this.placeholder = 'Search products...',
    this.height = 40,
    this.borderRadius = 8,
    this.fieldColor = const Color(0xFFF1F2F4),
    this.iconColor = const Color(0xFF888888),
    this.showLeftIcon = true,
    this.leftIcon = 0,
    this.showFilter = true,
    this.rightIcon = 0,
    super.marginVH,
    super.padding,
    super.background,
  });

  static const _leftIcons = [
    Icons.search,
    Icons.search_outlined,
    Icons.manage_search,
  ];
  static const _rightIcons = [
    Icons.filter_list,
    Icons.tune,
    Icons.filter_alt,
    Icons.search,
    Icons.search_outlined,
    Icons.manage_search,
  ];

  @override
  Widget content(BuildContext context) {
    // Tapping anywhere on the bar opens the full search screen, wherever this
    // component is placed (home, categories, …).
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SearchScreen()),
      ),
      child: SizedBox(
        height: height,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: fieldColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Row(
            children: [
              if (showLeftIcon) ...[
                Icon(_leftIcons[leftIcon.clamp(0, 2)], size: 18, color: iconColor),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  placeholder,
                  style: TextStyle(color: iconColor, fontSize: 13),
                ),
              ),
              if (showFilter) ...[
                const SizedBox(width: 8),
                Icon(_rightIcons[rightIcon.clamp(0, 5)], size: 18, color: iconColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── SEARCH SCREEN ──────────────────────────────────────────
/// Full-screen search pushed when a [StoreSearchBar] is tapped. Lists every
/// product; filters live as the user types; a filter button opens an inline
/// panel to sort by price and filter by category. The search field and filter
/// button corners follow [AppTheme.radius] so they match the app's style
/// (sharp or rounded).
enum _SearchSort { none, priceLow, priceHigh }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  _SearchSort _sort = _SearchSort.none;
  String? _categoryFilter; // null = all categories
  bool _filtersOpen = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    var list = kProducts.toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q))
          .toList();
    }
    if (_categoryFilter != null) {
      list = list.where((p) => p.category == _categoryFilter).toList();
    }
    if (_sort == _SearchSort.priceLow) {
      list.sort((a, b) => a.priceValue.compareTo(b.priceValue));
    } else if (_sort == _SearchSort.priceHigh) {
      list.sort((a, b) => b.priceValue.compareTo(a.priceValue));
    }
    return list;
  }

  bool get _hasFilter => _sort != _SearchSort.none || _categoryFilter != null;

  Widget _filterPanel() {
    final cats = kProducts.map((p) => p.category).toSet().toList()..sort();

    Widget sortBtn(_SearchSort s, String label) => GestureDetector(
      onTap: () => setState(() => _sort = s),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _sort == s
              ? _accent.withValues(alpha: 0.12)
              : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _sort == s ? _accent : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: _sort == s ? _accent : Colors.black87,
            fontWeight: _sort == s ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );

    Widget catChip(String cat) => GestureDetector(
      onTap: () => setState(
          () => _categoryFilter = _categoryFilter == cat ? null : cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: _categoryFilter == cat
              ? _accent.withValues(alpha: 0.12)
              : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _categoryFilter == cat ? _accent : Colors.transparent,
          ),
        ),
        child: Text(
          cat,
          style: TextStyle(
            fontSize: 13,
            color: _categoryFilter == cat ? _accent : Colors.black87,
            fontWeight:
                _categoryFilter == cat ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      color: const Color(0xFFFAFAFB),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filter & Sort',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              if (_hasFilter)
                GestureDetector(
                  onTap: () => setState(() {
                    _sort = _SearchSort.none;
                    _categoryFilter = null;
                  }),
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 13,
                      color: _accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'SORT BY PRICE',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black45,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              sortBtn(_SearchSort.none, 'Default'),
              sortBtn(_SearchSort.priceLow, 'Price: Low → High'),
              sortBtn(_SearchSort.priceHigh, 'Price: High → Low'),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'CATEGORY',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black45,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: cats.map(catChip).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── App bar with search field ──────────────────────────────────
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 6,
              bottom: 10,
              left: 4,
              right: 12,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, size: 22),
                  color: Colors.black87,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F2F4),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textAlignVertical: TextAlignVertical.center,
                      style:
                          const TextStyle(fontSize: 14, color: Colors.black87),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search products…',
                        hintStyle:
                            TextStyle(color: Colors.black38, fontSize: 14),
                        prefixIcon:
                            Icon(Icons.search, size: 18, color: Colors.black38),
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _filtersOpen = !_filtersOpen),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (_hasFilter || _filtersOpen)
                              ? _accent.withValues(alpha: 0.1)
                              : const Color(0xFFF1F2F4),
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                          border: Border.all(
                            color: (_hasFilter || _filtersOpen)
                                ? _accent
                                : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          _filtersOpen ? Icons.close : Icons.tune,
                          size: 18,
                          color: (_hasFilter || _filtersOpen)
                              ? _accent
                              : Colors.black54,
                        ),
                      ),
                      if (_hasFilter && !_filtersOpen)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _filtersOpen
                ? _filterPanel()
                : const SizedBox(width: double.infinity),
          ),
          if (_hasFilter && !_filtersOpen)
            Container(
              color: _accent.withValues(alpha: 0.06),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.filter_list, size: 14, color: _accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        if (_sort == _SearchSort.priceLow) 'Price: Low → High',
                        if (_sort == _SearchSort.priceHigh) 'Price: High → Low',
                        if (_categoryFilter != null) _categoryFilter!,
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12,
                        color: _accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _sort = _SearchSort.none;
                      _categoryFilter = null;
                    }),
                    child: Icon(Icons.close, size: 16, color: _accent),
                  ),
                ],
              ),
            ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Text(
                  '${results.length} product${results.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off,
                            size: 44, color: Colors.black26),
                        const SizedBox(height: 12),
                        Text(
                          _query.isEmpty
                              ? 'No products match the filter'
                              : 'No results for "$_query"',
                          style: const TextStyle(
                            color: Colors.black45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView(
                    padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 130 +
                          _gridContentHeight(
                            showPrice: true,
                            showAdd: true,
                            bottomPadding: 0,
                          ),
                    ),
                    children: [
                      for (final p in results)
                        _ProductCard(
                          product: p,
                          showHeart: true,
                          showPrice: true,
                          showAddButton: true,
                          cross: CrossAxisAlignment.start,
                          cardRadius: AppTheme.radius,
                          buttonRadius: AppTheme.radius,
                          bottomPadding: 0,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── CATEGORY STRIP ─────────────────────────────────────────
class CategoryStrip extends StoreBlock {
  final bool grid;
  final String shape;
  final double radius;
  final double leadPadding;
  final double itemSpacing;
  const CategoryStrip({
    super.key,
    this.grid = false,
    this.shape = 'circle',
    this.radius = 7,
    this.leadPadding = 15,
    this.itemSpacing = 10,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final r = shape == 'circle' ? 100.0 : radius;
    Widget tile(Category c, double width, {double iconSize = 56}) => GestureDetector(
      onTap: () {
        // Doorway into the Categories screen: pre-select the category and jump
        // to the Categories tab (index 1), matching the builder preview.
        context.read<CartModel>().selectCategory(c);
        appTab.value = 1;
      },
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r),
                border: Border.all(color: _accent.withValues(alpha: 0.3)),
              ),
              clipBehavior: Clip.antiAlias,
              child: _netImage(c.img),
            ),
            const SizedBox(height: 4),
            Text(
              c.name,
              style: const TextStyle(fontSize: 11),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    if (grid) {
      // Stretch to fill the available width: derive the column count from a
      // target tile size + the set spacing, then size tiles (and icons) to fill
      // the row exactly. The available width already reflects the block's
      // horizontal padding, so zero fills the screen and a set padding aligns
      // the grid with other components.
      const targetTileW = 64.0;
      return LayoutBuilder(
        builder: (ctx, cons) {
          final w = cons.maxWidth;
          var cols = ((w + itemSpacing) / (targetTileW + itemSpacing)).floor();
          if (cols < 1) cols = 1;
          final itemW = (w - itemSpacing * (cols - 1)) / cols;
          return Wrap(
            spacing: itemSpacing,
            runSpacing: itemSpacing,
            children: [
              for (final c in kCategories) tile(c, itemW, iconSize: itemW),
            ],
          );
        },
      );
    }
    // Hug the content height so the block's vertical padding is the only
    // top/bottom spacing — symmetric, and truly zero when set to zero.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.only(left: leadPadding),
      child: Row(
        children: [
          for (final c in kCategories)
            Padding(
              padding: EdgeInsets.only(right: itemSpacing),
              child: tile(c, 64),
            ),
        ],
      ),
    );
  }
}

// ─── CATEGORY BAR (Categories screen tab strip) ─────────────
class CategoryBar extends StoreBlock {
  const CategoryBar({super.key, super.marginVH, super.padding, super.background});

  @override
  Widget content(BuildContext context) {
    final active = context.watch<CartModel>().selectedCategory;
    Widget tab(Category c) {
      final selected = c.id == active.id;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.read<CartModel>().selectCategory(c),
        child: Container(
          margin: const EdgeInsets.only(right: 22),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _accent : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            c.name,
            style: TextStyle(
              fontSize: 14,
              color: selected ? _accent : Colors.black54,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [for (final c in kCategories) tab(c)]),
    );
  }
}

// ─── CATEGORY GRID (active category's products) ─────────────
class CategoryGrid extends StoreBlock {
  final int columns;
  final double imageHeight;
  final double cardRadius;
  final double buttonRadius;
  final String textAlign;
  final bool showHeart;
  final bool showPrice;
  final bool showAddButton;
  const CategoryGrid({
    super.key,
    this.columns = 2,
    this.imageHeight = 130,
    this.cardRadius = 7,
    this.buttonRadius = 7,
    this.textAlign = 'left',
    this.showHeart = true,
    this.showPrice = true,
    this.showAddButton = true,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final cat = context.watch<CartModel>().selectedCategory;
    final products = getProductsByCategory(cat.name);
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text('No products yet', style: TextStyle(color: Colors.black45)),
        ),
      );
    }
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: imageHeight +
            _gridContentHeight(
                showPrice: showPrice, showAdd: showAddButton, bottomPadding: 0),
      ),
      children: [
        for (final p in products)
          _ProductCard(
            product: p,
            showHeart: showHeart,
            showPrice: showPrice,
            showAddButton: showAddButton,
            cross: _crossFor(textAlign),
            cardRadius: cardRadius,
            buttonRadius: buttonRadius,
            bottomPadding: 0,
          ),
      ],
    );
  }
}

// ─── BANNER CAROUSEL ────────────────────────────────────────
class BannerCarousel extends StoreBlock {
  final int slideCount;
  final double height;
  final double borderRadius;
  final bool autoPlay;
  final bool showTitle;
  final bool showSubtitle;
  final bool showDots;
  final String dotsPosition;
  const BannerCarousel({
    super.key,
    this.slideCount = 3,
    this.height = 130,
    this.borderRadius = 7,
    this.autoPlay = false,
    this.showTitle = true,
    this.showSubtitle = true,
    this.showDots = true,
    this.dotsPosition = 'below',
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) => _CarouselView(
    slideCount: slideCount,
    height: height,
    borderRadius: borderRadius,
    autoPlay: autoPlay,
    showTitle: showTitle,
    showSubtitle: showSubtitle,
    showDots: showDots,
    dotsPosition: dotsPosition,
  );
}

/// A live, swipeable banner carousel honoring every property: auto-play,
/// height, corner radius, title/subtitle, and the dots indicator (below or
/// overlaid). Tapping a slide opens a product.
class _CarouselView extends StatefulWidget {
  final int slideCount;
  final double height;
  final double borderRadius;
  final bool autoPlay;
  final bool showTitle;
  final bool showSubtitle;
  final bool showDots;
  final String dotsPosition;
  const _CarouselView({
    required this.slideCount,
    required this.height,
    required this.borderRadius,
    required this.autoPlay,
    required this.showTitle,
    required this.showSubtitle,
    required this.showDots,
    required this.dotsPosition,
  });

  @override
  State<_CarouselView> createState() => _CarouselViewState();
}

class _CarouselViewState extends State<_CarouselView> {
  late final PageController _ctrl = PageController();
  Timer? _timer;
  int _index = 0;

  int get _count => widget.slideCount.clamp(1, kBanners.length);

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay && _count > 1) {
      _timer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted) return;
        _ctrl.animateToPage(
          (_index + 1) % _count,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Widget _dots(int count, Color inactive) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(count, (i) {
      final on = i == _index;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: on ? 16 : 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: on ? _accent : inactive,
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }),
  );

  @override
  Widget build(BuildContext context) {
    final count = _count;
    final slides = kBanners.take(count).toList();
    final overlay = widget.dotsPosition == 'overlay';

    final strip = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            PageView.builder(
              controller: _ctrl,
              itemCount: count,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) {
                final banner = slides[i];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _openProduct(context, getNewestProducts(1).first),
                  child: Stack(
                    children: [
                      Positioned.fill(child: _netImage(banner.img)),
                      if (widget.showTitle || widget.showSubtitle)
                        Positioned.fill(
                          child: Container(
                            alignment: Alignment.bottomLeft,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  _accent.withValues(alpha: 0.78),
                                ],
                                stops: const [0.35, 1.0],
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.showTitle)
                                  Text(
                                    banner.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                if (widget.showSubtitle)
                                  Text(
                                    banner.sub,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white70,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            if (widget.showDots && overlay)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: _dots(count, Colors.white),
              ),
          ],
        ),
      ),
    );

    return Column(
      children: [
        strip,
        if (widget.showDots && !overlay)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _dots(count, const Color(0xFFCCCCCC)),
          ),
      ],
    );
  }
}

// ─── FEATURED BANNER ────────────────────────────────────────
class FeaturedBanner extends StoreBlock {
  final String title;
  final String subtitle;
  final String cta;
  final double borderRadius;
  const FeaturedBanner({
    super.key,
    this.title = 'New Collection',
    this.subtitle = 'Spring / Summer 2026',
    this.cta = 'Shop Now',
    this.borderRadius = 12,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final banner = kBanners[1];
    return GestureDetector(
      onTap: () => _openProduct(context, getNewestProducts(1).first),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          height: 160,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(child: _netImage(banner.img)),
              Positioned.fill(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  alignment: Alignment.bottomLeft,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        _accent.withValues(alpha: 0.88),
                      ],
                      stops: const [0.30, 1.0],
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cta,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── PRODUCT GRID (e.g. Trending) ───────────────────────────
/// Height a grid card reserves for its text block, so the cell can be sized as
/// `imageHeight + this` and the image (Expanded) gets exactly the rest. Kept in
/// sync with the builder's `gridCardContentHeight`.
double _gridContentHeight({
  required bool showPrice,
  required bool showAdd,
  required double bottomPadding,
}) =>
    12 + 18 + (showPrice ? 18 : 0) + (showAdd ? 34 : 0) + 8 + bottomPadding;

class ProductGrid extends StoreBlock {
  final String title;
  final String section;
  final int itemCount;
  final int columns;
  final bool showHeart;
  final bool showPrice;
  final bool showAddButton;
  final double imageHeight;
  final String textAlign;
  final double cardRadius;
  final double buttonRadius;
  final double bottomPadding;
  final double headerSpacing;
  final double crossSpacing;
  final double mainSpacing;
  const ProductGrid({
    super.key,
    this.title = 'Trending',
    this.section = 'trending',
    this.itemCount = 4,
    this.columns = 2,
    this.showHeart = true,
    this.showPrice = true,
    this.showAddButton = true,
    this.imageHeight = 130,
    this.textAlign = 'left',
    this.cardRadius = 7,
    this.buttonRadius = 2,
    this.bottomPadding = 0,
    this.headerSpacing = 8,
    this.crossSpacing = 10,
    this.mainSpacing = 10,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final products = productsForSection(section, itemCount);
    final cross = _crossFor(textAlign);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(title),
        SizedBox(height: headerSpacing),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(0),
          // The cell is the image height plus the text block, so the image
          // (Expanded inside the card) fills the rest with no gap or overflow.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: mainSpacing,
            crossAxisSpacing: crossSpacing,
            mainAxisExtent: imageHeight +
                _gridContentHeight(
                  showPrice: showPrice,
                  showAdd: showAddButton,
                  bottomPadding: bottomPadding,
                ),
          ),
          children: [
            for (final p in products)
              _ProductCard(
                product: p,
                showHeart: showHeart,
                showPrice: showPrice,
                showAddButton: showAddButton,
                cross: cross,
                cardRadius: cardRadius,
                buttonRadius: buttonRadius,
                bottomPadding: bottomPadding,
              ),
          ],
        ),
      ],
    );
  }
}

// A grid product card with a full-width "Add" button. The image fills the
// height left above the title / price / button.
/// The wishlist heart overlaid on product cards: tap to add/remove, filled and
/// tinted when the product is wishlisted.
class _HeartButton extends StatelessWidget {
  final Product product;
  const _HeartButton({required this.product});

  @override
  Widget build(BuildContext context) {
    final wished = context.watch<CartModel>().isWishlisted(product);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.read<CartModel>().toggleWishlist(product),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Color(0x66000000),
          shape: BoxShape.circle,
        ),
        child: Icon(
          wished ? Icons.favorite : Icons.favorite_border,
          size: 16,
          color: wished ? _accent : Colors.white,
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool showHeart;
  final bool showPrice;
  final bool showAddButton;
  final CrossAxisAlignment cross;
  final double cardRadius;
  final double buttonRadius;
  final double bottomPadding;
  const _ProductCard({
    required this.product,
    required this.showHeart,
    required this.showPrice,
    required this.showAddButton,
    required this.cross,
    required this.cardRadius,
    required this.buttonRadius,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openProduct(context, product),
      child: Container(
        padding: EdgeInsets.only(bottom: bottomPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(cardRadius),
          boxShadow: const [
            BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: cross,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _netImage(product.img, fit: BoxFit.cover),
                  if (showHeart)
                    Positioned(
                        top: 6, right: 6, child: _HeartButton(product: product)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: cross,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showPrice)
                    Text(
                      product.price,
                      style: TextStyle(
                        color: _accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  if (showAddButton)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: GestureDetector(
                        onTap: () => _addToCart(context, product),
                        child: SizedBox(
                          width: double.infinity,
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: _accent,
                              borderRadius: BorderRadius.circular(buttonRadius),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── PRODUCT RAIL (e.g. New Arrivals) ───────────────────────
class ProductRail extends StoreBlock {
  final String title;
  final String section;
  final int itemCount;
  final double cardWidth;
  final double imageHeight;
  final bool showHeart;
  final bool showPrice;
  final bool showAddIcon;
  final String textAlign;
  final double cardRadius;
  final double bottomPadding;
  final double leadPadding;
  final double itemSpacing;
  const ProductRail({
    super.key,
    this.title = 'New Arrivals',
    this.section = 'new',
    this.itemCount = 4,
    this.cardWidth = 130,
    this.imageHeight = 150,
    this.showHeart = true,
    this.showPrice = true,
    this.showAddIcon = true,
    this.textAlign = 'left',
    this.cardRadius = 4,
    this.bottomPadding = 0,
    this.leadPadding = 15,
    this.itemSpacing = 10,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final products = productsForSection(section, itemCount);
    // The chrome's horizontal padding is dropped for this rail; re-apply spacing
    // internally: header indent + [leadPadding] left-inset on the first card and
    // each card's right [itemSpacing] — so cards scroll edge-to-edge uncut.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: leadPadding),
          child: _sectionHeader(title),
        ),
        const SizedBox(height: 8),
        SizedBox(
          // Reserve room for the name + optional price/add row; the image
          // (Expanded) fills exactly the space above the text.
          height: imageHeight +
              12 +
              18 +
              ((showPrice || showAddIcon) ? 22 : 0),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: leadPadding),
            children: [
              for (final p in products)
                _RailCard(
                  product: p,
                  width: cardWidth,
                  showHeart: showHeart,
                  showPrice: showPrice,
                  showAddIcon: showAddIcon,
                  textAlign: textAlign,
                  cardRadius: cardRadius,
                  bottomPadding: bottomPadding,
                  rightGap: itemSpacing,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// A horizontal-rail card with an inline "+" add icon. The image fills the
// height left above the title / price row.
class _RailCard extends StatelessWidget {
  final Product product;
  final double width;
  final bool showHeart;
  final bool showPrice;
  final bool showAddIcon;
  final String textAlign;
  final double cardRadius;
  final double bottomPadding;
  final double rightGap;
  const _RailCard({
    required this.product,
    required this.width,
    required this.showHeart,
    required this.showPrice,
    required this.showAddIcon,
    required this.textAlign,
    required this.cardRadius,
    required this.bottomPadding,
    this.rightGap = 10,
  });

  @override
  Widget build(BuildContext context) {
    final cross = _crossFor(textAlign);
    return GestureDetector(
      onTap: () => _openProduct(context, product),
      child: Container(
        width: width,
        // Inter-card spacing; the last card's gap also forms the rail's trailing
        // edge inset, mirroring the left lead-in.
        margin: EdgeInsets.only(right: rightGap),
        padding: EdgeInsets.only(bottom: bottomPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(cardRadius),
          boxShadow: const [
            BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: cross,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _netImage(product.img, fit: BoxFit.cover),
                  if (showHeart)
                    Positioned(
                        top: 6, right: 6, child: _HeartButton(product: product)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: cross,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showPrice || showAddIcon)
                    Row(
                      mainAxisAlignment: textAlign == 'left'
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
                        if (showPrice)
                          Text(
                            product.price,
                            style: TextStyle(
                              color: _accent,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        // Centered layouts sit the price + add button together,
                        // so add a small gap between them.
                        if (textAlign != 'left' && showPrice && showAddIcon)
                          const SizedBox(width: 10),
                        if (showAddIcon)
                          GestureDetector(
                            onTap: () => _addToCart(context, product),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: _accent,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: const Text(
                                '+',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── SECTION TEXT ───────────────────────────────────────────
class SectionText extends StoreBlock {
  final String title;
  final String body;
  final String align;
  final double titleSize;
  final double bodySize;
  final bool isBold;
  final bool isItalic;
  final String fontFamily;
  final String dividerStyle;
  final double dividerThickness;
  final Color textColor;
  final Color dividerColor;
  const SectionText({
    super.key,
    this.title = '',
    this.body = '',
    this.align = 'center',
    this.titleSize = 20,
    this.bodySize = 14,
    this.isBold = true,
    this.isItalic = false,
    this.fontFamily = 'Inter',
    this.dividerStyle = 'none',
    this.dividerThickness = 2,
    this.textColor = const Color(0xFF333333),
    this.dividerColor = const Color(0xFFCCCCCC),
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final textAlign = align == 'left'
        ? TextAlign.left
        : align == 'right'
        ? TextAlign.right
        : TextAlign.center;
    final cross = _crossFor(align);
    return Column(
      crossAxisAlignment: cross,
      children: [
        if (title.isNotEmpty) ...[
          Text(
            title,
            textAlign: textAlign,
            style: _gfont(
              fontFamily,
              TextStyle(
                fontSize: titleSize,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
                color: textColor,
              ),
            ),
          ),
          if (dividerStyle != 'none')
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: dividerThickness,
              width: 120,
              color: dividerColor,
            ),
          const SizedBox(height: 8),
        ],
        if (body.isNotEmpty)
          Text(
            body,
            textAlign: textAlign,
            style: _gfont(
              fontFamily,
              TextStyle(
                fontSize: bodySize,
                color: textColor,
                height: 1.5,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── DIVIDER ────────────────────────────────────────────────
class DividerBlock extends StoreBlock {
  final double thickness;
  final Color lineColor;
  const DividerBlock({
    super.key,
    this.thickness = 2,
    this.lineColor = const Color(0xFFE0E0E0),
    super.marginVH,
    super.padding,
    super.background,
  });
  @override
  Widget content(BuildContext context) =>
      Container(height: thickness, width: double.infinity, color: lineColor);
}

// ─── PRODUCT GALLERY ────────────────────────────────────────
class ProductGallery extends StatefulWidget {
  final Product product;
  final double imageHeight;
  final double cardRadius;
  final bool showThumbnails;
  final String thumbnailPosition;
  final List<double> marginVH;
  final List<double> padding;
  final Color background;
  const ProductGallery({
    super.key,
    required this.product,
    this.imageHeight = 320,
    this.cardRadius = 0,
    this.showThumbnails = true,
    this.thumbnailPosition = 'below',
    this.marginVH = const [0, 0],
    this.padding = const [0, 0, 0, 0],
    this.background = Colors.transparent,
  });

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _active = 0;

  @override
  void didUpdateWidget(ProductGallery old) {
    super.didUpdateWidget(old);
    if (old.product.id != widget.product.id) _active = 0;
  }

  Widget _thumb(String url, bool selected, double size, bool overlay) {
    final radius = widget.cardRadius;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(overlay ? 6 : (radius == 0 ? 0 : 8)),
        border: Border.all(
          color: selected
              ? _accent
              : overlay
                  ? Colors.white.withValues(alpha: 0.8)
                  : const Color(0xFFE0E0E0),
          width: selected ? 2 : (overlay ? 1.5 : 1),
        ),
        boxShadow: overlay
            ? const [
                BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 2)),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: _netImage(url),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.cardRadius;
    final overlay = widget.thumbnailPosition == 'overlay';
    final bleed = radius == 0;
    final images = widget.product.images;
    final active = _active.clamp(0, images.length - 1);
    final hasThumbs = widget.showThumbnails && images.length > 1;

    final mainImage = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          _netImage(images[active], height: widget.imageHeight, width: double.infinity),
          Positioned(
            top: 10,
            right: 10,
            child: GestureDetector(
              onTap: () =>
                  context.read<CartModel>().toggleWishlist(widget.product),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: Icon(
                  context.watch<CartModel>().isWishlisted(widget.product)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  size: 16,
                  color: context.watch<CartModel>().isWishlisted(widget.product)
                      ? _accent
                      : Colors.black54,
                ),
              ),
            ),
          ),
          if (hasThumbs && overlay)
            Positioned(
              left: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < images.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _active = i),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _thumb(images[i], i == active, 44, true),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );

    final Widget body = (overlay || !hasThumbs)
        ? mainImage
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              mainImage,
              Padding(
                padding: EdgeInsets.only(
                  top: 10,
                  left: bleed ? 15 : 0,
                  right: bleed ? 15 : 0,
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < images.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _active = i),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _thumb(images[i], i == active, 56, false),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );

    return BlockChrome(
      marginVH: widget.marginVH,
      padding: widget.padding,
      background: widget.background,
      child: body,
    );
  }
}

// ─── PRODUCT INFO ───────────────────────────────────────────
class ProductInfo extends StoreBlock {
  final Product product;
  final bool showRating;
  final String rating;
  const ProductInfo({
    super.key,
    required this.product,
    this.showRating = true,
    this.rating = '4.8',
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final original = product.originalPrice ?? '';
    final desc =
        '${product.name} — a ${product.category.toLowerCase()} essential. '
        'Crafted from premium breathable fabric with a relaxed fit. '
        'Easy to style and machine washable.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              product.price,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _accent),
            ),
            if (original.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                original,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black38,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
        if (showRating)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Text('⭐⭐⭐⭐⭐', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 6),
                Text('$rating · 128 reviews',
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Text(desc,
            style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.5)),
      ],
    );
  }
}

// ─── SIZE SELECTOR ──────────────────────────────────────────
class SizeSelector extends StatefulWidget {
  final List<String> sizes;
  final bool showColors;
  final double cardRadius;
  final List<double> marginVH;
  final List<double> padding;
  final Color background;
  const SizeSelector({
    super.key,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.showColors = true,
    this.cardRadius = 8,
    this.marginVH = const [0, 0],
    this.padding = const [0, 0, 0, 0],
    this.background = Colors.transparent,
  });

  @override
  State<SizeSelector> createState() => _SizeSelectorState();
}

class _SizeSelectorState extends State<SizeSelector> {
  int _size = 1;
  int _color = 0;

  @override
  Widget build(BuildContext context) {
    final radius = widget.cardRadius;
    final colors = [
      _accent,
      const Color(0xFF222222),
      const Color(0xFFE53935),
      const Color(0xFF43A047),
    ];
    return BlockChrome(
      marginVH: widget.marginVH,
      padding: widget.padding,
      background: widget.background,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Size', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < widget.sizes.length; i++)
              GestureDetector(
                onTap: () => setState(() => _size = i),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == _size ? _accent : Colors.white,
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: i == _size ? _accent : const Color(0xFFD0D5DD),
                      ),
                    ),
                    child: Text(
                      widget.sizes[i],
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: i == _size ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.showColors) ...[
          const SizedBox(height: 14),
          const Text('Color', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < colors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: colors[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _color ? Colors.black : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
      ),
    );
  }
}

// ─── PRODUCT ACTIONS ────────────────────────────────────────
class ProductActions extends StoreBlock {
  final Product product;
  final String addLabel;
  final String buyLabel;
  final bool showBuyNow;
  final double buttonRadius;
  const ProductActions({
    super.key,
    required this.product,
    this.addLabel = 'Add to Cart',
    this.buyLabel = 'Buy Now',
    this.showBuyNow = true,
    this.buttonRadius = 10,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    Widget btn(String label, VoidCallback onTap, {required bool filled}) => Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: filled ? _accent : Colors.white,
            borderRadius: BorderRadius.circular(buttonRadius),
            border: Border.all(color: _accent, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? Colors.white : _accent,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        if (showBuyNow) ...[
          btn(addLabel, () => _addToCart(context, product), filled: false),
          const SizedBox(width: 10),
          btn(buyLabel, () => _addToCart(context, product), filled: true),
        ] else
          btn(addLabel, () => _addToCart(context, product), filled: true),
      ],
    );
  }
}

// ─── CART ITEM LIST ─────────────────────────────────────────
class CartItemList extends StoreBlock {
  final double cardRadius;
  final bool showQty;
  final String stepperLayout;
  final bool showDelete;
  final String deletePosition;
  const CartItemList({
    super.key,
    this.cardRadius = 12,
    this.showQty = true,
    this.stepperLayout = 'row',
    this.showDelete = false,
    this.deletePosition = 'top',
    super.marginVH,
    super.padding,
    super.background,
  });

  Widget _stepper(BuildContext context, CartLine line) {
    final column = stepperLayout == 'column';
    final minus = _QtyButton(
        icon: '−', onTap: () => context.read<CartModel>().decrement(line));
    final plus = _QtyButton(
        icon: '+', onTap: () => context.read<CartModel>().increment(line));
    final qty = Padding(
      padding: column
          ? const EdgeInsets.symmetric(vertical: 6)
          : const EdgeInsets.symmetric(horizontal: 8),
      child: Text('${line.qty}',
          style: const TextStyle(fontWeight: FontWeight.w600)),
    );
    return column
        ? Column(mainAxisSize: MainAxisSize.min, children: [plus, qty, minus])
        : Row(mainAxisSize: MainAxisSize.min, children: [minus, qty, plus]);
  }

  // [onImage] wraps the icon in a white circle so it stays legible over dark
  // product images (used by the top-left overlay position).
  Widget _deleteBtn(BuildContext context, CartLine line, {bool onImage = false}) =>
      GestureDetector(
        onTap: () => context.read<CartModel>().remove(line),
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: EdgeInsets.all(onImage ? 4 : 0),
          decoration: onImage
              ? const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                )
              : null,
          child: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
        ),
      );

  @override
  Widget content(BuildContext context) {
    final cart = context.watch<CartModel>();
    if (cart.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 48),
        alignment: Alignment.center,
        child: const Column(
          children: [
            Text('🛒', style: TextStyle(fontSize: 40)),
            SizedBox(height: 10),
            Text('Your cart is empty',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
            SizedBox(height: 4),
            Text('Browse products and tap Add to fill it.',
                style: TextStyle(fontSize: 12, color: Colors.black38)),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final line in cart.lines)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(cardRadius),
              boxShadow: const [
                BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(cardRadius * 0.6),
                        child: _netImage(line.product.img, width: 60, height: 60),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.product.name,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (line.size != null)
                              Text('Size ${line.size}',
                                  style: const TextStyle(fontSize: 11, color: Colors.black45)),
                            const SizedBox(height: 4),
                            Text(money(line.lineTotal),
                                style: TextStyle(color: _accent, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      if (showQty) _stepper(context, line),
                      if (showDelete && deletePosition == 'side') ...[
                        const SizedBox(width: 4),
                        _deleteBtn(context, line),
                      ],
                    ],
                  ),
                ),
                if (showDelete && deletePosition == 'top')
                  Positioned(
                      top: 2,
                      left: 2,
                      child: _deleteBtn(context, line, onImage: true)),
              ],
            ),
          ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F2F4),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(icon, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ─── ORDER SUMMARY ──────────────────────────────────────────
class OrderSummary extends StoreBlock {
  final String checkoutLabel;
  final double cardRadius;
  final double buttonRadius;
  const OrderSummary({
    super.key,
    this.checkoutLabel = 'Checkout',
    this.cardRadius = 12,
    this.buttonRadius = 10,
    super.marginVH,
    super.padding,
    super.background,
  });

  @override
  Widget content(BuildContext context) {
    final cart = context.watch<CartModel>();
    final empty = cart.isEmpty;
    Widget line(String l, String v, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                color: bold ? Colors.black87 : Colors.black54,
                fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              )),
          Text(v,
              style: TextStyle(
                fontSize: bold ? 16 : 13,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: bold ? _accent : Colors.black87,
              )),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Column(
        children: [
          line('Subtotal', money(cart.subtotal)),
          line('Shipping', money(cart.shipping)),
          const Divider(height: 18),
          line('Total', money(cart.total), bold: true),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: empty
                ? null
                : () {
                    // Checkout flow: (sign-in if needed) → Shipping Address →
                    // Payment → Order Placed. Login is shared with the Settings
                    // tab, so it's skipped when already signed in.
                    final cartModel = context.read<CartModel>();
                    final navigator = Navigator.of(context);
                    void placeOrder() {
                      cartModel.clear();
                      navigator.push(MaterialPageRoute(
                          builder: (_) => const OrderSuccessScreen()));
                    }

                    void startCheckout() {
                      navigator.push(MaterialPageRoute(
                          builder: (_) =>
                              CheckoutAddressScreen(onPlaceOrder: placeOrder)));
                    }

                    if (cartModel.isLoggedIn) {
                      startCheckout();
                    } else {
                      navigator.push(MaterialPageRoute(
                          builder: (_) =>
                              LoginScreen(onSuccess: startCheckout)));
                    }
                  },
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: empty ? Colors.black26 : _accent,
                borderRadius: BorderRadius.circular(buttonRadius),
              ),
              child: Text(
                empty ? 'Cart is empty' : '$checkoutLabel · ${money(cart.total)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
