import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/order_service.dart';
import '../../app_config.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/common.dart';
import '../customer/profile_screen.dart' show logoutAndGoToLogin;
import 'dashboard_screen.dart';
import 'manage_menu_screen.dart';
import 'manage_orders_screen.dart';
import 'settings_screen.dart';

/// Admin panel: same login, role = admin. Bottom nav stays on every tab.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  static AdminShellState? of(BuildContext context) => context.findAncestorStateOfType<AdminShellState>();

  @override
  State<AdminShell> createState() => AdminShellState();
}

class AdminShellState extends State<AdminShell> {
  int _index = 0;
  final _ordersKey = GlobalKey<ManageOrdersScreenState>();

  /// Jump to the Orders tab, optionally with a filter (e.g. pending).
  void openOrders({int filter = 0}) {
    goTo(2);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ordersKey.currentState?.setFilter(filter));
  }

  /// Tabs visited before the current one, so Back returns to where you were.
  final List<int> _history = [];

  void goTo(int i) {
    if (i == _index) return;
    setState(() {
      _history.add(_index);
      _index = i;
    });
  }

  /// Back to the previous tab (Dashboard if there is none).
  void goBack() => setState(() {
        _index = _history.isNotEmpty ? _history.removeLast() : 0;
        if (_index == 0) _history.clear();
      });

  @override
  Widget build(BuildContext context) {
    final pending = context.watch<OrderService>().pendingCount;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goBack();
      },
      child: Scaffold(
      drawer: AppDrawer(
        roleLabel: 'Admin',
        onLogout: () => logoutAndGoToLogin(context),
        entries: [
          DrawerEntry(Icons.grid_view_outlined, 'Dashboard', () => goTo(0), selected: _index == 0),
          DrawerEntry(Icons.restaurant_outlined, 'Manage Menu', () => goTo(1), selected: _index == 1),
          DrawerEntry(Icons.receipt_long_outlined, 'All Orders', () => openOrders(), selected: _index == 2),
          DrawerEntry(Icons.schedule, 'Pending Orders', () => openOrders(filter: 1), badge: pending),
          DrawerEntry(Icons.settings_outlined, 'Settings', () => goTo(3), selected: _index == 3),
          DrawerEntry(Icons.help_outline, 'Help',
              () => showAppSnack(context, AppConfig.supportText)),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: [
          const DashboardScreen(),
          const ManageMenuScreen(),
          ManageOrdersScreen(key: _ordersKey),
          const SettingsScreen(),
        ]),
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: goTo,
        items: const [
          BottomNavItem(Icons.grid_view_outlined, Icons.grid_view_rounded, 'Dashboard'),
          BottomNavItem(Icons.restaurant_outlined, Icons.restaurant, 'Menu'),
          BottomNavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Orders'),
          BottomNavItem(Icons.settings_outlined, Icons.settings, 'Settings'),
        ],
      ),
    ));
  }
}
