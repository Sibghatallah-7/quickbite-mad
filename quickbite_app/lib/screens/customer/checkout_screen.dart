import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../services/payment_validation.dart';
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
  _Pay(Icons.credit_card, 'Debit / Credit Card', 'Visa, Mastercard, UnionPay'),
  _Pay(Icons.account_balance_wallet_outlined, 'Mobile Wallet', 'JazzCash, Easypaisa'),
];

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

const _wallets = ['JazzCash', 'Easypaisa'];

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _method = 0;
  final _payForm = GlobalKey<FormState>();
  final _cardNumber = TextEditingController();
  final _cardName = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  int _wallet = 0;
  final _walletNumber = TextEditingController();

  @override
  void dispose() {
    for (final c in [_cardNumber, _cardName, _expiry, _cvv, _walletNumber]) {
      c.dispose();
    }
    super.dispose();
  }

  /// What gets saved on the order. Never the full card number or the CVV.
  String get _paymentLabel => switch (_method) {
        1 => '${PaymentValidation.cardBrand(_cardNumber.text)} •••• ${PaymentValidation.last4(_cardNumber.text)}',
        2 => '${_wallets[_wallet]} •••• ${PaymentValidation.last4(_walletNumber.text)}',
        _ => _methods[0].title,
      };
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
    if (_method != 0 && !(_payForm.currentState?.validate() ?? false)) {
      showAppSnack(context, 'Payment ki details check karein.');
      return;
    }

    setState(() => _placing = true);
    final Order order;
    try {
      order = await orders.placeOrder(
      cart: cart,
      name: user.name,
      email: user.email,
      phone: user.phone,
      address: user.address,
      paymentMethod: _paymentLabel,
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
              if (_method != 0) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Form(
                    key: _payForm,
                    child: _method == 1 ? _cardForm() : _walletForm(),
                  ),
                ),
              ],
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

  Widget _cardForm() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppTextField(
          label: 'Card number',
          hint: '1234 5678 9012 3456',
          icon: Icons.credit_card,
          controller: _cardNumber,
          keyboardType: TextInputType.number,
          inputFormatters: [CardNumberFormatter()],
          validator: PaymentValidation.cardNumber,
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Name on card',
          hint: 'Ali Khan',
          icon: Icons.person_outline,
          controller: _cardName,
          validator: PaymentValidation.cardName,
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: AppTextField(
              label: 'Expiry',
              hint: 'MM/YY',
              controller: _expiry,
              keyboardType: TextInputType.number,
              inputFormatters: [ExpiryFormatter()],
              validator: (v) => PaymentValidation.expiry(v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppTextField(
              label: 'CVV',
              hint: '123',
              controller: _cvv,
              password: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              validator: PaymentValidation.cvv,
            ),
          ),
        ]),
        const SizedBox(height: 12),
        _secureNote(),
      ]);

  Widget _walletForm() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Wallet', style: AppText.label()),
        const SizedBox(height: 6),
        Row(children: [
          for (var i = 0; i < _wallets.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _wallet = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _wallet == i ? AppColors.primarySoft : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _wallet == i ? AppColors.primary : AppColors.border, width: 1.5),
                  ),
                  child: Text(_wallets[i],
                      style: AppText.bodyMedium(_wallet == i ? AppColors.primary : AppColors.textPrimary)),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        AppTextField(
          label: '${_wallets[_wallet]} mobile number',
          hint: '03XX XXXXXXX',
          icon: Icons.phone_iphone,
          controller: _walletNumber,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
          validator: PaymentValidation.walletNumber,
        ),
        const SizedBox(height: 12),
        _secureNote(),
      ]);

  Widget _secureNote() => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lock_outline, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Online payment jald shuru hogi. Tab tak payment delivery par rider ko di jayegi. '
            'Aap ka poora card number aur CVV save nahi hota.',
            style: AppText.caption(),
          ),
        ),
      ]);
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
