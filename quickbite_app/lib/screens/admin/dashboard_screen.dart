import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/common.dart';
import 'admin_shell.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning, Admin';
    if (h < 17) return 'Good afternoon, Admin';
    return 'Good evening, Admin';
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderService>();
    final menu = context.watch<MenuService>();
    final week = orders.last7DaysRevenue;
    final weekTotal = week.fold(0, (s, v) => s + v);
    final ordersChange = orders.changeVsYesterday(revenue: false);
    final revenueChange = orders.changeVsYesterday(revenue: true);
    final recent = orders.all.take(4).toList();

    String pct(int? v) => v == null ? '' : '${v >= 0 ? '+' : ''}$v%';

    return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
      Row(children: [
        const OpenDrawerButton(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_greeting(), style: AppText.caption()),
            Text('Dashboard', style: AppText.h1()),
          ]),
        ),
        AppIconButton(
          icon: Icons.notifications_none,
          badge: orders.pendingCount,
          onTap: () => AdminShell.of(context)?.openOrders(filter: 1),
        ),
      ]),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 165 / 114,
        children: [
          _StatCard(
            icon: Icons.inventory_2_outlined,
            value: '${orders.ordersToday}',
            label: 'Orders today',
            note: pct(ordersChange),
            noteColor: (ordersChange ?? 0) >= 0 ? AppColors.success : AppColors.danger,
          ),
          _StatCard(
            icon: Icons.payments_outlined,
            value: formatRs(orders.revenueToday),
            label: 'Revenue today',
            note: pct(revenueChange),
            noteColor: (revenueChange ?? 0) >= 0 ? AppColors.success : AppColors.danger,
          ),
          _StatCard(
            icon: Icons.schedule,
            value: '${orders.pendingCount}',
            label: 'Pending orders',
            note: orders.pendingCount > 0 ? 'Needs action' : 'All clear',
            onTap: () => AdminShell.of(context)?.openOrders(filter: 1),
          ),
          _StatCard(
            icon: Icons.restaurant_outlined,
            value: '${menu.allItems.length}',
            label: 'Menu items',
            note: '${menu.unavailableCount} unavailable',
            onTap: () => AdminShell.of(context)?.goTo(1),
          ),
        ],
      ),
      const SizedBox(height: 16),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Revenue this week', style: AppText.h3()),
                Text('${formatRs(weekTotal)} total', style: AppText.caption()),
              ]),
            ),
            Text('Last 7 days', style: AppText.label(AppColors.primary)),
          ]),
          const SizedBox(height: 14),
          _BarChart(values: week),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: Text('Recent orders', style: AppText.h2())),
        GestureDetector(
          onTap: () => AdminShell.of(context)?.openOrders(),
          child: Text('See all', style: AppText.label(AppColors.primary)),
        ),
      ]),
      const SizedBox(height: 14),
      for (final o in recent)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () => AdminShell.of(context)?.openOrders(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('#${o.id} · ${formatRs(o.total)}', style: AppText.bodySemi()),
                  Text('${o.customerName} · ${o.itemCount} item${o.itemCount == 1 ? '' : 's'}',
                      style: AppText.caption()),
                ]),
              ),
              StatusBadge(o.status),
            ]),
          ),
        ),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String note;
  final Color? noteColor;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.note,
    this.noteColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(note, style: noteColor != null ? AppText.label(noteColor!) : AppText.caption()),
              ),
            ),
          ),
        ]),
        const Spacer(),
        FittedBox(child: Text(value, style: AppText.h2().copyWith(fontSize: 20))),
        Text(label, style: AppText.caption()),
      ]),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<int> values; // index 6 = today
  const _BarChart({required this.values});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (m, v) => v > m ? v : m);
    final today = DateTime.now();
    return SizedBox(
      height: 112,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Tooltip(
              message: formatRs(values[i]),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Container(
                  width: 26,
                  height: (values[i] / maxV * 84).clamp(4, 84).toDouble(),
                  decoration: BoxDecoration(
                    color: i == 6 ? AppColors.primary : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _days[today.subtract(Duration(days: 6 - i)).weekday - 1],
                  style: i == 6 ? AppText.label(AppColors.primary) : AppText.caption(),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}
