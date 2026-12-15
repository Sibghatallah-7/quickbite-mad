import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/menu_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/common.dart';
import '../../widgets/food_widgets.dart';
import 'cart_screen.dart';
import 'customer_shell.dart';
import 'profile_screen.dart';

const _homeCategories = ['All', 'Burgers', 'Pizza', 'Biryani', 'Sides', 'Drinks'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _cat = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final menu = context.watch<MenuService>();
    final cartCount = context.watch<CartService>().count;

    var items = menu.customerMenu;
    if (_cat > 0) items = items.where((i) => i.category == _homeCategories[_cat]).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      items = items
          .where((i) => i.name.toLowerCase().contains(q) || i.category.toLowerCase().contains(q))
          .toList();
    }

    return ListView(padding: const EdgeInsets.only(top: 8, bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(children: [
          const OpenDrawerButton(),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => editAddressDialog(context),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Deliver to', style: AppText.caption()),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(user?.address ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySemi().copyWith(height: 1.2)),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 16),
                ]),
              ]),
            ),
          ),
          AppIconButton(
            icon: Icons.notifications_none,
            onTap: () => showAppSnack(context, 'Koi nayi notification nahi.'),
          ),
          const SizedBox(width: 10),
          AppIconButton(
            icon: Icons.shopping_bag_outlined,
            badge: cartCount,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text('Hi ${user?.firstName ?? ''}, kya khayenge aaj?', style: AppText.h1()),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                style: AppText.body(),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface,
                  hintText: 'Search burgers, pizza, biryani…',
                  hintStyle: AppText.body(AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => CustomerShell.of(context)?.goTo(1),
              child: const SizedBox(width: 52, height: 52, child: Icon(Icons.tune, color: Colors.white, size: 20)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      if (_query.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: _DealBanner(menu: menu)),
      if (_query.isEmpty) const SizedBox(height: 16),
      ChipRow(labels: _homeCategories, selected: _cat, onSelected: (i) => setState(() => _cat = i)),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(children: [
          Expanded(child: Text(_query.isEmpty ? 'Popular now' : 'Results', style: AppText.h2())),
          GestureDetector(
            onTap: () => CustomerShell.of(context)?.goTo(1),
            child: Text('See all', style: AppText.label(AppColors.primary)),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Kuch nahi mila. Doosra naam try karein.',
              textAlign: TextAlign.center, style: AppText.body(AppColors.textSecondary)),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 222,
            ),
            itemBuilder: (_, i) => FoodCard(food: items[i]),
          ),
        ),
    ]);
  }
}

class _DealBanner extends StatelessWidget {
  final MenuService menu;
  const _DealBanner({required this.menu});

  void _addDeal(BuildContext context) {
    // The deal is a real menu item (Rs 999), so the cart charges exactly what the banner shows.
    final deal = menu.byId(dealId);
    if (deal == null || !deal.available) {
      showAppSnack(context, 'Yeh deal abhi available nahi hai.');
      return;
    }
    quickAdd(context, deal);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _addDeal(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 156,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/deal_banner.png', fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration:
                      BoxDecoration(color: AppColors.textPrimary, borderRadius: BorderRadius.circular(6)),
                  child: Text('BITE BOX DEAL', style: AppText.label(Colors.white).copyWith(fontSize: 10)),
                ),
                const SizedBox(height: 4),
                Text('Zinger + Fries\n+ Drink',
                    style: AppText.h2(Colors.white).copyWith(height: 1.2)),
                const Spacer(),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100)),
                    child: Text('Rs 999', style: AppText.price()),
                  ),
                  const SizedBox(width: 8),
                  Text('Save Rs 161', style: AppText.caption(Colors.white)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
