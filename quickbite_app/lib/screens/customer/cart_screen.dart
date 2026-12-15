import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/cart_service.dart';
import '../../services/store_settings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartService>();
    final settings = context.watch<StoreSettings>();
    final fee = settings.deliveryFee;
    final belowMin = cart.subtotal < settings.minimumOrder;

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: PageHeader(
              title: 'My Cart',
              trailing: cart.isEmpty
                  ? null
                  : GestureDetector(
                      onTap: () async {
                        if (await confirmDialog(context,
                            title: 'Clear cart?', message: 'Sab items cart se nikal diye jayenge.', confirm: 'Clear', danger: true)) {
                          cart.clear();
                        }
                      },
                      child: Text('Clear', style: AppText.label(AppColors.primary)),
                    ),
            ),
          ),
          Expanded(
            child: cart.isEmpty
                ? _empty(context)
                : ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 16), children: [
                    for (final item in cart.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: AppCard(
                          padding: const EdgeInsets.all(13),
                          child: Row(children: [
                            FoodImage(item.food.image, width: 68, height: 68),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(item.food.name, style: AppText.bodySemi()),
                                if (item.optionsLabel.isNotEmpty)
                                  Text(item.optionsLabel, style: AppText.caption()),
                                const SizedBox(height: 2),
                                Text(formatRs(item.total), style: AppText.price()),
                              ]),
                            ),
                            QtyStepper(
                              qty: item.qty,
                              onMinus: () => cart.decrement(item),
                              onPlus: () => cart.increment(item),
                            ),
                          ]),
                        ),
                      ),
                    _promo(cart),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(children: [
                        SummaryRow('Subtotal', formatRs(cart.subtotal)),
                        SummaryRow('Delivery fee', formatRs(cart.deliveryFee(fee))),
                        if (cart.discount() > 0)
                          SummaryRow('Discount ($promoCode)', formatRs(-cart.discount()),
                              valueColor: AppColors.success),
                        const Divider(color: AppColors.border, height: 16),
                        SummaryRow('Total', formatRs(cart.total(fee)), bold: true),
                      ]),
                    ),
                    if (belowMin)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Minimum order ${formatRs(settings.minimumOrder)} hai. Thora aur add karein.',
                          style: AppText.caption(AppColors.danger),
                        ),
                      ),
                  ]),
          ),
          if (!cart.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PrimaryButton(
                label: 'Proceed to Checkout',
                onPressed: belowMin
                    ? null
                    : () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const CheckoutScreen())),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _promo(CartService cart) {
    if (!cart.promoApplied) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: cart.applyPromo,
          icon: const Icon(Icons.sell_outlined, size: 18, color: AppColors.primary),
          label: Text('Apply $promoCode — Rs 200 off', style: AppText.label(AppColors.primary)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
    }
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.sell_outlined, size: 18, color: AppColors.success),
        const SizedBox(width: 10),
        Expanded(child: Text('$promoCode applied — Rs 200 off', style: AppText.bodyMedium(AppColors.success))),
        TextButton(
          onPressed: cart.removePromo,
          child: Text('Remove', style: AppText.label(AppColors.success)),
        ),
      ]),
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_bag_outlined, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text('Your cart is empty', style: AppText.h2()),
            const SizedBox(height: 6),
            Text('Menu se kuch mazedaar add karein.',
                textAlign: TextAlign.center, style: AppText.body(AppColors.textSecondary)),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: PrimaryButton(label: 'Browse menu', height: 44, onPressed: () => Navigator.pop(context)),
            ),
          ]),
        ),
      );
}
