import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../app_config.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'customer_shell.dart';
import '../../widgets/food_widgets.dart';
import '../auth/login_screen.dart';

/// The one place the delivery address is edited. Home, Checkout and Profile all show it.
Future<void> editAddressDialog(BuildContext context) async {
  final auth = context.read<AuthService>();
  final value = await showEditDialog(context,
      title: 'Delivery address', initial: auth.currentUser?.address ?? '', hint: 'House, street, area, city');
  if (value != null && value.isNotEmpty) auth.updateProfile(address: value);
}

void logoutAndGoToLogin(BuildContext context) {
  context.read<CartService>().clear();
  context.read<AuthService>().logout();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

void showFavouritesSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) {
      final favs = ctx.watch<MenuService>().favourites;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Favourites', style: AppText.h2()),
            const SizedBox(height: 12),
            if (favs.isEmpty)
              Text('Item ke page par ♥ dabayein.', style: AppText.body(AppColors.textSecondary)),
            for (final f in favs)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: MenuRow(food: f)),
          ]),
        ),
      );
    },
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context, AppUser user) async {
    final auth = context.read<AuthService>();
    final name = await showEditDialog(context, title: 'Your name', initial: user.name);
    if (name == null || !context.mounted) return;
    final phone = await showEditDialog(context,
        title: 'Phone number', initial: user.phone, keyboardType: TextInputType.phone);
    auth.updateProfile(name: name, phone: phone);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox();
    final orders = context.watch<OrderService>().forCustomer(user.email);
    final saved = orders.where((o) => o.status != OrderStatus.cancelled).fold(0, (s, o) => s + o.discount);
    final favCount = context.watch<MenuService>().favourites.length;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
      Row(children: [
        AppIconButton(icon: Icons.chevron_left, size: 40, onTap: () => CustomerShell.of(context)?.goBack()),
        const SizedBox(width: 12),
        Text('Profile', style: AppText.h1()),
      ]),
      const SizedBox(height: 16),
      AppCard(
        child: Row(children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Text(user.initials, style: AppText.h2(Colors.white)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name, style: AppText.h3()),
              Text(user.email, style: AppText.caption()),
              Text(user.phone, style: AppText.caption()),
            ]),
          ),
          AppIconButton(icon: Icons.edit_outlined, size: 40, soft: true, onTap: () => _editProfile(context, user)),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        _stat('${orders.length}', 'Orders'),
        const SizedBox(width: 12),
        _stat(formatRs(saved), 'Saved'),
        const SizedBox(width: 12),
        _stat('$favCount', 'Favourites'),
      ]),
      const SizedBox(height: 16),
      ListCard(children: [
        ListRow(
          icon: Icons.location_on_outlined,
          title: 'Saved address',
          subtitle: user.address,
          onTap: () => editAddressDialog(context),
        ),
        ListRow(
          icon: Icons.credit_card,
          title: 'Payment methods',
          subtitle: 'Cash or card at delivery',
          onTap: () => showAppSnack(context, 'Checkout par payment method chunein.'),
        ),
        ListRow(icon: Icons.favorite_border, title: 'Favourites', onTap: () => showFavouritesSheet(context)),
        ListRow(
          icon: Icons.notifications_none,
          title: 'Notifications',
          onTap: () => showAppSnack(context, 'Order updates ki notifications ON hain.'),
        ),
        ListRow(
          icon: Icons.help_outline,
          title: 'Help & Support',
          onTap: () => showAppSnack(context, AppConfig.supportText),
        ),
      ]),
      const SizedBox(height: 16),
      LogoutButton(onTap: () => logoutAndGoToLogin(context)),
    ]);
  }

  Widget _stat(String value, String label) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
          child: Column(children: [
            FittedBox(child: Text(value, style: AppText.h3(AppColors.primary))),
            Text(label, style: AppText.caption()),
          ]),
        ),
      );
}
