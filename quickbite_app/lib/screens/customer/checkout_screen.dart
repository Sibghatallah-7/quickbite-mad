import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../services/store_settings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'customer_shell.dart';
import 'order_tracking_screen.dart';
import 'profile_screen.dart';

class _Pay {
  final IconData icon;
  final String title;
  final String sub;
  const _Pay(this.icon, this.title, this.sub);
}

const _methods = [
  _Pay(Icons.payments_outlined, 'Cash on Delivery', 'Pay when food arrives'),
  _Pay(Icons.credit_card, 'Debit / Credit Card', 'Visa •••• 4242'),
  _Pay(Icons.account_balance_wallet_outlined, 'Mobile Wallet', 'Pay with your wallet app'),
];

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _method = 0;
  bool _placing = false;

  Future<void> _place() async {
    final auth = context.read<AuthService>();
    final cart = context.read<CartService>();
    final settings = context.read<StoreSettings>();
    final orders = context.read<OrderService>();
    final user = auth.currentUser!;
    final nav = Navigator.of(context);

    if (!settings.acceptingOrders) {
      showAppSnack(context, 'Kitchen abhi orders nahi le raha. Thori dair baad try karein.');
      return;
    }
    if (cart.isEmpty) return;

    setState(() => _placing = true);
    final Order order;
    try {
      order = await orders.placeOrder(
      cart: cart,
      name: user.name,
      email: user.email,
      phone: user.phone,
      address: user.address,
      paymentMethod: _methods[_method].title,
      deliveryFee: settings.deliveryFee,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _placing = false);
        showAppSnack(context, 'Order nahi ja saka. Internet check karein.');
      }
      return;
    }
    if (!mounted) return;
    // Back to the app (Orders tab), then open tracking for this one order.
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CustomerShell(initialTab: 2)),
      (_) => false,
    );
    nav.push(MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: order.id)));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser!;
    final cart = context.watch<CartService>();
    final fee = context.watch<StoreSettings>().deliveryFee;
    final total = cart.total(fee);

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: const PageHeader(title: 'Checkout'),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 14, 24, 16), children: [
              Text('Deliver to', style: AppText.h3()),
              const SizedBox(height: 14),
              AppCard(
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.home_outlined, size: 20, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Home', style: AppText.bodyMedium()),
                      Text(user.address, style: AppText.caption()),
                    ]),
                  ),
                  GestureDetector(
                    onTap: () => editAddressDialog(context),
                    child: Text('Change', style: AppText.label(AppColors.primary)),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Text('Payment method', style: AppText.h3()),
              const SizedBox(height: 14),
              ListCard(children: [
                for (var i = 0; i < _methods.length; i++)
                  ListRow(
                    icon: _methods[i].icon,
                    title: _methods[i].title,
                    subtitle: _methods[i].sub,
                    onTap: () => setState(() => _method = i),
                    trailing: _Radio(selected: _method == i),
                  ),
              ]),
              const SizedBox(height: 14),
              Text('Order summary', style: AppText.h3()),
              const SizedBox(height: 14),
              AppCard(
                child: Column(children: [
                  SummaryRow('Items (${cart.count})', formatRs(cart.subtotal)),
                  SummaryRow('Delivery fee', formatRs(cart.deliveryFee(fee))),
                  if (cart.discount() > 0)
                    SummaryRow('Discount ($promoCode)', formatRs(-cart.discount()), valueColor: AppColors.success),
                  const Divider(color: AppColors.border, height: 16),
                  SummaryRow('Total', formatRs(total), bold: true),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: PrimaryButton(
              label: 'Place Order · ${formatRs(total)}',
              loading: _placing,
              onPressed: cart.isEmpty ? null : _place,
            ),
          ),
        ]),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  final bool selected;
  const _Radio({required this.selected});

  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 6 : 1.5),
        ),
      );
}
