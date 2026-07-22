import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/cart_model.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'orders_screen.dart';
import 'cart_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'account_screens.dart';

/// The app's bottom-tab shell: Home, Categories, Orders, Cart and Settings in
/// an [IndexedStack] so each tab keeps its state. The active tab is held by the
/// shared [appTab] notifier; product detail is pushed over this shell.
class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: _AppDrawer(appName: 'DP Mart Online'),
      body: ValueListenableBuilder<int>(
        valueListenable: appTab,
        builder: (context, index, _) => IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            CategoriesScreen(),
            OrdersScreen(),
            CartScreen(),
            SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: appTab,
        builder: (context, index, _) {
          final count = context.watch<CartModel>().itemCount;
          Widget cartIcon(IconData icon) => count > 0
              ? Badge(label: Text('$count'), child: Icon(icon))
              : Icon(icon);
          return BottomNavigationBar(
            currentIndex: index,
            onTap: (i) => appTab.value = i,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: Colors.black45,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_outlined),
                activeIcon: Icon(Icons.grid_view_rounded),
                label: 'Categories',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: cartIcon(Icons.shopping_cart_outlined),
                activeIcon: cartIcon(Icons.shopping_cart),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          );
        },
      ),
    );
  }
}
class _AppDrawer extends StatelessWidget {
  final String appName;
  const _AppDrawer({required this.appName});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.centerLeft,
              color: AppTheme.primary,
              child: Text(
                appName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.home_outlined, color: AppTheme.primary),
            title: const Text('Home'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              appTab.value = 0;
            },
          ),
          ListTile(
            leading: const Icon(Icons.grid_view_outlined, color: AppTheme.primary),
            title: const Text('Categories'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              appTab.value = 1;
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined, color: AppTheme.primary),
            title: const Text('Orders'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              appTab.value = 2;
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined, color: AppTheme.primary),
            title: const Text('Cart'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              appTab.value = 3;
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: AppTheme.primary),
            title: const Text('Settings'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              appTab.value = 4;
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: AppTheme.primary),
            title: const Text('Notifications'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const NotificationsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border, color: AppTheme.primary),
            title: const Text('Wishlist'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const WishlistScreen()));
            },
          ),
          ],
        ),
      ),
    );
  }
}
