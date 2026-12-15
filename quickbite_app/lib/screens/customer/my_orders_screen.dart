import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'cart_screen.dart';
import 'customer_shell.dart';
import 'order_tracking_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  bool _active = true;

  void _reorder(Order o) {
    final menu = context.read<MenuService>();
    final cart = context.read<CartService>();
    var added = 0;
    for (final l in o.lines) {
      final food = menu.byId(l.foodId);
      if (food != null && food.available) {
        cart.add(food, large: l.options.contains('Large'),
            extras: availableExtras.where((e) => l.options.contains(e.name)).toList(), qty: l.qty);
        added++;
      }
    }
    if (added == 0) {
      showAppSnack(context, 'Yeh items abhi available nahi hain.');
      return;
    }
    if (added < o.lines.length) showAppSnack(context, 'Kuch items available nahi the, baqi cart mein add ho gaye.');
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthService>().currentUser?.email ?? '';
    final mine = context.watch<OrderService>().forCustomer(email);
    final active = mine.where((o) => o.status.isActive).toList();
    final past = mine.where((o) => !o.status.isActive).toList();
    final list = _active ? active : past;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
      Row(children: [
        AppIconButton(
          icon: Icons.chevron_left,
          size: 40,
          onTap: () => CustomerShell.of(context)?.goBack(),
        ),
        const SizedBox(width: 12),
        Text('My Orders', style: AppText.h1()),
      ]),
      const SizedBox(height: 14),
      Container(
        height: 46,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          _seg('Active (${active.length})', _active, () => setState(() => _active = true)),
          _seg('Past orders', !_active, () => setState(() => _active = false)),
        ]),
      ),
      const SizedBox(height: 14),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(children: [
            const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.border),
            const SizedBox(height: 10),
            Text(_active ? 'Koi active order nahi.' : 'Abhi tak koi purana order nahi.',
                style: AppText.body(AppColors.textSecondary)),
          ]),
        ),
      for (final o in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: o.id))),
            child: Column(children: [
              Row(children: [
                FoodImage(o.lines.first.image, width: 52, height: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text('#${o.id}', style: AppText.bodySemi())),
                      StatusBadge(o.status),
                    ]),
                    Text(o.itemsSummary, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption()),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(formatDateTime(o.placedAt), style: AppText.caption()),
                    Text(formatRs(o.total), style: AppText.h3()),
                  ]),
                ),
                o.status.isActive
                    ? _smallBtn('Track Order', true, () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: o.id))))
                    : _smallBtn('Reorder', false, () => _reorder(o)),
              ]),
            ]),
          ),
        ),
    ]);
  }

  Widget _seg(String label, bool on, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(label, style: AppText.label(on ? Colors.white : AppColors.textSecondary)),
          ),
        ),
      );

  Widget _smallBtn(String label, bool filled, VoidCallback onTap) => Material(
        color: filled ? AppColors.primary : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(label, style: AppText.label(filled ? Colors.white : AppColors.primary)),
          ),
        ),
      );
}
