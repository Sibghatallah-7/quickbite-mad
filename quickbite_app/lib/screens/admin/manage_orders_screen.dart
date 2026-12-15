import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'admin_shell.dart';

const _filters = <OrderStatus?>[
  null,
  OrderStatus.pending,
  OrderStatus.preparing,
  OrderStatus.onTheWay,
  OrderStatus.delivered,
  OrderStatus.cancelled,
];

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => ManageOrdersScreenState();
}

class ManageOrdersScreenState extends State<ManageOrdersScreen> {
  int _filter = 0;
  bool _searching = false;
  String _query = '';

  void setFilter(int i) => setState(() => _filter = i);

  @override
  Widget build(BuildContext context) {
    final service = context.watch<OrderService>();
    final all = service.all;
    final labels = [
      for (final f in _filters)
        '${f == null ? 'All' : f.label} (${f == null ? all.length : all.where((o) => o.status == f).length})'
    ];
    var list = _filters[_filter] == null ? all : all.where((o) => o.status == _filters[_filter]).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((o) => o.id.toLowerCase().contains(q) || o.customerName.toLowerCase().contains(q))
          .toList();
    }

    return ListView(padding: const EdgeInsets.only(top: 8, bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(
          height: 44,
          child: Row(children: [
            AppIconButton(
              icon: Icons.chevron_left,
              size: 40,
              onTap: () => AdminShell.of(context)?.goBack(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _searching
                  ? TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: AppText.body(),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        hintText: 'Order # or customer name',
                        hintStyle: AppText.body(AppColors.textSecondary),
                        border: InputBorder.none,
                      ),
                    )
                  : Text('Orders', style: AppText.h1()),
            ),
            AppIconButton(
              icon: _searching ? Icons.close : Icons.search,
              onTap: () => setState(() {
                _searching = !_searching;
                _query = '';
              }),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      ChipRow(labels: labels, selected: _filter, onSelected: setFilter),
      const SizedBox(height: 14),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.all(40),
          child: Text('Is filter mein koi order nahi.',
              textAlign: TextAlign.center, style: AppText.body(AppColors.textSecondary)),
        ),
      for (final o in list)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: _OrderCard(order: o, service: service),
        ),
    ]);
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final OrderService service;
  const _OrderCard({required this.order, required this.service});

  void _set(BuildContext context, OrderStatus s) {
    service.updateStatus(order.id, s);
    showAppSnack(context, '#${order.id} → ${s.label}');
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    Widget? actions;
    switch (o.status) {
      case OrderStatus.pending:
        actions = Row(children: [
          Expanded(
            child: PrimaryButton(
              label: 'Reject',
              outlined: true,
              height: 44,
              onPressed: () async {
                if (await confirmDialog(context,
                    title: 'Reject #${o.id}?', message: 'Customer ko order cancel dikhega.', confirm: 'Reject', danger: true)) {
                  if (context.mounted) _set(context, OrderStatus.cancelled);
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: PrimaryButton(label: 'Accept', height: 44, onPressed: () => _set(context, OrderStatus.preparing))),
        ]);
      case OrderStatus.preparing:
        actions = PrimaryButton(
            label: 'Mark as On the way', height: 44, onPressed: () => _set(context, OrderStatus.onTheWay));
      case OrderStatus.onTheWay:
        actions = PrimaryButton(
            label: 'Mark as Delivered', height: 44, onPressed: () => _set(context, OrderStatus.delivered));
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        actions = null;
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('#${o.id}', style: AppText.h3()),
              Text('${o.customerName} · ${formatDateTime(o.placedAt)}', style: AppText.caption()),
            ]),
          ),
          StatusBadge(o.status),
        ]),
        const Divider(color: AppColors.border, height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(o.itemsSummary, style: AppText.body())),
          const SizedBox(width: 8),
          Text(formatRs(o.total), style: AppText.price()),
        ]),
        const SizedBox(height: 4),
        Text('${o.address} · ${o.customerPhone} · ${o.paymentMethod}', style: AppText.caption()),
        if (actions != null) ...[const SizedBox(height: 10), actions],
      ]),
    );
  }
}
