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
  bool _large = false;
  final Set<Extra> _extras = {};
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuService>();
    final food = menu.byId(widget.foodId);
    if (food == null) {
      return const Scaffold(body: Center(child: Text('This item was removed.')));
    }
    final unit = food.price +
        (_large ? largeSizeExtraPrice : 0) +
        _extras.fold<int>(0, (s, e) => s + e.price);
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
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _sizeBox('Regular', formatRs(food.price), !_large, () => setState(() => _large = false))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _sizeBox('Large', '+ ${formatRs(largeSizeExtraPrice)}', _large,
                            () => setState(() => _large = true))),
                  ]),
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
            QtyStepper(
              qty: _qty,
              onMinus: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1),
              onPlus: () => setState(() => _qty++),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: PrimaryButton(
                label: 'Add · ${formatRs(unit * _qty)}',
                onPressed: () {
                  context.read<CartService>().add(food, large: _large, extras: _extras.toList(), qty: _qty);
                  showAppSnack(context, '${food.name} ×$_qty added to cart');
                  Navigator.pop(context);
                },
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _meta(IconData i, String t, Color c) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 16, color: c),
        const SizedBox(width: 4),
        Text(t, style: AppText.caption()),
      ]);

  Widget _sizeBox(String title, String sub, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppText.bodyMedium()),
          Text(sub, style: AppText.caption(selected ? AppColors.primary : AppColors.textSecondary)),
        ]),
      ),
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
