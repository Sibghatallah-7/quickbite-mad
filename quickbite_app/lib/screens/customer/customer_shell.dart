import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/cart_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/common.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';

/// Customer app: four tabs with a labelled bottom nav that is always visible.
class CustomerShell extends StatefulWidget {
  final int initialTab;
  const CustomerShell({super.key, this.initialTab = 0});

  static CustomerShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<CustomerShellState>();

  @override
  State<CustomerShell> createState() => CustomerShellState();
}

class CustomerShellState extends State<CustomerShell> {
  late int _index = widget.initialTab;
  String? menuCategory;

  void goTo(int tab, {String? category}) => setState(() {
        _index = tab;
        if (category != null) menuCategory = category;
      });

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartService>().count;
    return Scaffold(
      drawer: AppDrawer(
        roleLabel: 'Customer',
        onLogout: () => logoutAndGoToLogin(context),
        entries: [
          DrawerEntry(Icons.home_outlined, 'Home', () => goTo(0), selected: _index == 0),
          DrawerEntry(Icons.restaurant_outlined, 'Menu', () => goTo(1), selected: _index == 1),
          DrawerEntry(Icons.receipt_long_outlined, 'My Orders', () => goTo(2), selected: _index == 2),
          DrawerEntry(Icons.shopping_bag_outlined, 'Cart', badge: cartCount,
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()))),
          DrawerEntry(Icons.favorite_border, 'Favourites', () => showFavouritesSheet(context)),
          DrawerEntry(Icons.location_on_outlined, 'Delivery address', () => editAddressDialog(context)),
          DrawerEntry(Icons.person_outline, 'Profile', () => goTo(3), selected: _index == 3),
          DrawerEntry(Icons.help_outline, 'Help & Support',
              () => showAppSnack(context, 'Support: help@quickbite.com · 051-111-222-333')),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: [
          const HomeScreen(),
          MenuScreen(initialCategory: menuCategory, key: ValueKey(menuCategory)),
          const MyOrdersScreen(),
          const ProfileScreen(),
        ]),
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
          BottomNavItem(Icons.restaurant_outlined, Icons.restaurant, 'Menu'),
          BottomNavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Orders'),
          BottomNavItem(Icons.person_outline, Icons.person, 'Profile'),
        ],
      ),
    );
  }
}
