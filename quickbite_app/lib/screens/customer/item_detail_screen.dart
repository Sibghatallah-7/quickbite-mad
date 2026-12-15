import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/cart_service.dart';
import '../../services/menu_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ItemDetailScreen extends StatefulWidget {
  final String foodId;
  const ItemDetailScreen({super.key, required this.foodId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  // Items with sizes: each size has its own quantity, so the customer can
  // order Regular and Large together. Items without sizes use _qty.
  int _regularQty = 1;
  int _largeQty = 0;
  final Set<Extra> _extras = {};
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuService>();
    final food = menu.byId(widget.foodId);
    if (food == null) {
      return const Scaffold(body: Center(child: Text('This item was removed.')));
    }
    final extrasPrice = _extras.fold<int>(0, (s, e) => s + e.price);
    final regularUnit = food.price + extrasPrice;
    final largeUnit = food.price + largeSizeExtraPrice + extrasPrice;
    final total = food.hasSizes
        ? regularUnit * _regularQty + largeUnit * _largeQty
        : regularUnit * _qty;
    final count = food.hasSizes ? _regularQty + _largeQty : _qty;
    final fav = menu.isFavourite(food.id);

    return Scaffold(
      body: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            SizedBox(
              height: 320,
              child: Stack(fit: StackFit.expand, children: [
                FoodImage(food.image, radius: 0),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AppIconButton(icon: Icons.chevron_left, onTap: () => Navigator.pop(context)),
                      const Spacer(),
                      AppIconButton(
                        icon: fav ? Icons.favorite : Icons.favorite_border,
                        iconColor: fav ? AppColors.primary : null,
                        onTap: () => menu.toggleFavourite(food.id),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(food.name, style: AppText.h1())),
                  const SizedBox(width: 12),
                  Text(formatRs(food.price), style: AppText.h2(AppColors.primary)),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 14, runSpacing: 6, children: [
                  _meta(Icons.star_rounded, '${food.rating} (${food.ratingCount})', const Color(0xFFF59E0B)),
                  _meta(Icons.schedule, food.prepTime, AppColors.textSecondary),
                  _meta(Icons.local_fire_department_outlined, '${food.kcal} kcal', AppColors.textSecondary),
                ]),
                const SizedBox(height: 14),
                Text(food.description, style: AppText.body(AppColors.textSecondary)),
                if (food.hasSizes) ...[
                  const SizedBox(height: 14),
                  Text('Choose size', style: AppText.h3()),
                  const SizedBox(height: 4),
                  Text('Dono size bhi le sakte hain, har ek ki tadaad alag chunein.',
                      style: AppText.caption()),
                  const SizedBox(height: 12),
                  _sizeRow('Regular', formatRs(food.price), _regularQty,
                      (v) => setState(() => _regularQty = v)),
                  const SizedBox(height: 10),
                  _sizeRow('Large', '${formatRs(food.price + largeSizeExtraPrice)} (+ ${formatRs(largeSizeExtraPrice)})',
                      _largeQty, (v) => setState(() => _largeQty = v)),
                ],
                if (food.hasExtras) ...[
                  const SizedBox(height: 14),
                  Text('Add extras', style: AppText.h3()),
                  const SizedBox(height: 10),
                  for (final e in availableExtras) _extraRow(e),
                ],
              ]),
            ),
          ]),
        ),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.of(context).padding.bottom),
          child: Row(children: [
            if (!food.hasSizes) ...[
              QtyStepper(
                qty: _qty,
                onMinus: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1),
                onPlus: () => setState(() => _qty++),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: PrimaryButton(
                label: count == 0 ? 'Size chunein' : 'Add $count · ${formatRs(total)}',
                onPressed: count == 0 ? null : () => _addToCart(food),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  void _addToCart(FoodItem food) {
    final cart = context.read<CartService>();
    final extras = _extras.toList();
    final parts = <String>[];
    if (food.hasSizes) {
      if (_regularQty > 0) {
        cart.add(food, extras: extras, qty: _regularQty);
        parts.add('$_regularQty Regular');
      }
      if (_largeQty > 0) {
        cart.add(food, large: true, extras: extras, qty: _largeQty);
        parts.add('$_largeQty Large');
      }
    } else {
      cart.add(food, extras: extras, qty: _qty);
      parts.add('×$_qty');
    }
    showAppSnack(context, '${food.name} ${parts.join(' + ')} added to cart');
    Navigator.pop(context);
  }

  Widget _meta(IconData i, String t, Color c) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 16, color: c),
        const SizedBox(width: 4),
        Text(t, style: AppText.caption()),
      ]);

  /// One size with its own quantity. 0 means this size is not ordered.
  Widget _sizeRow(String title, String price, int qty, ValueChanged<int> onChanged) {
    final selected = qty > 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.fromLTRB(15, 10, 10, 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.bodyMedium()),
            Text(price, style: AppText.caption(selected ? AppColors.primary : AppColors.textSecondary)),
          ]),
        ),
        QtyStepper(
          qty: qty,
          onMinus: () => onChanged(qty > 0 ? qty - 1 : 0),
          onPlus: () => onChanged(qty + 1),
        ),
      ]),
    );
  }

  Widget _extraRow(Extra e) {
    final on = _extras.contains(e);
    return InkWell(
      onTap: () => setState(() => on ? _extras.remove(e) : _extras.add(e)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: on ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: on ? AppColors.primary : AppColors.border, width: 1.5),
            ),
            child: on ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(e.name, style: AppText.body())),
          Text('+ ${formatRs(e.price)}', style: AppText.body(AppColors.textSecondary)),
        ]),
      ),
    );
  }
}
