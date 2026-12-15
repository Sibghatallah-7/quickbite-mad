import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../screens/customer/item_detail_screen.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

void quickAdd(BuildContext context, FoodItem food) {
  context.read<CartService>().add(food);
  showAppSnack(context, '${food.name} added to cart');
}

void openItem(BuildContext context, FoodItem food) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(foodId: food.id)));
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: const SizedBox(width: 32, height: 32, child: Icon(Icons.add, size: 18, color: Colors.white)),
      ),
    );
  }
}

/// Grid card from the Home screen.
class FoodCard extends StatelessWidget {
  final FoodItem food;
  const FoodCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      shadow: true,
      onTap: () => openItem(context, food),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: SizedBox(width: double.infinity, child: FoodImage(food.image, radius: 0))),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(food.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySemi()),
            Text(food.shortDescription,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption()),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text(formatRs(food.price), style: AppText.price())),
              _AddButton(onTap: () => quickAdd(context, food)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// List row from the Menu screen.
class MenuRow extends StatelessWidget {
  final FoodItem food;
  const MenuRow({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => openItem(context, food),
      child: Row(children: [
        FoodImage(food.image, width: 80, height: 80),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(food.name, style: AppText.bodySemi()),
            Text(food.shortDescription, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.caption()),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(formatRs(food.price), style: AppText.price())),
              _AddButton(onTap: () => quickAdd(context, food)),
            ]),
          ]),
        ),
      ]),
    );
  }
}
