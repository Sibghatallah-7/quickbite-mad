import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/store_settings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'admin_shell.dart';
import '../customer/profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editNumber(BuildContext context, String title, int current, ValueChanged<int> onSave) async {
    final v = await showEditDialog(context, title: title, initial: '$current', keyboardType: TextInputType.number);
    final n = int.tryParse(v ?? '');
    if (n != null && n >= 0) onSave(n);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StoreSettings>();
    final auth = context.watch<AuthService>();
    final admins = auth.admins;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
      Row(children: [
        AppIconButton(icon: Icons.chevron_left, size: 40, onTap: () => AdminShell.of(context)?.goBack()),
        const SizedBox(width: 12),
        Text('Settings', style: AppText.h1()),
      ]),
      const SizedBox(height: 16),
      AppCard(
        child: Row(children: [
          const LogoMark(size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.kitchenName, style: AppText.h3()),
              Text(s.kitchenAddress, style: AppText.caption()),
              Text(auth.currentUser?.email ?? '', style: AppText.caption()),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Text('Store', style: AppText.label(AppColors.textSecondary)),
      const SizedBox(height: 10),
      ListCard(children: [
        ListRow(
          icon: Icons.power_settings_new,
          title: 'Accepting orders',
          subtitle: s.acceptingOrders ? 'Open · closes ${s.openingHours.split('–').last.trim()}' : 'Closed · customers cannot order',
          trailing: Switch(value: s.acceptingOrders, onChanged: s.setAcceptingOrders),
        ),
        ListRow(
          icon: Icons.notifications_none,
          title: 'New order alerts',
          subtitle: 'Sound + notification',
          trailing: Switch(value: s.newOrderAlerts, onChanged: s.setNewOrderAlerts),
        ),
        ListRow(
          icon: Icons.delivery_dining_outlined,
          title: 'Delivery fee',
          subtitle: formatRs(s.deliveryFee),
          onTap: () => _editNumber(context, 'Delivery fee (Rs)', s.deliveryFee, s.setDeliveryFee),
        ),
        ListRow(
          icon: Icons.sell_outlined,
          title: 'Minimum order',
          subtitle: formatRs(s.minimumOrder),
          onTap: () => _editNumber(context, 'Minimum order (Rs)', s.minimumOrder, s.setMinimumOrder),
        ),
        ListRow(
          icon: Icons.schedule,
          title: 'Opening hours',
          subtitle: s.openingHours,
          onTap: () async {
            final v = await showEditDialog(context, title: 'Opening hours', initial: s.openingHours);
            if (v != null && v.isNotEmpty) s.setOpeningHours(v);
          },
        ),
      ]),
      const SizedBox(height: 16),
      Text('Account', style: AppText.label(AppColors.textSecondary)),
      const SizedBox(height: 10),
      ListCard(children: [
        ListRow(
          icon: Icons.group_outlined,
          title: 'Manage admins',
          subtitle: '${admins.length} admin accounts',
          onTap: () => showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Admin accounts'),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final a in admins)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('${a.name} · ${a.email}', style: AppText.body()),
                  ),
              ]),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
            ),
          ),
        ),
      ]),
      const SizedBox(height: 16),
      LogoutButton(onTap: () => logoutAndGoToLogin(context)),
    ]);
  }
}
