import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/menu_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'admin_shell.dart';
import 'edit_item_screen.dart';

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  String _cat = 'All';
  String _query = '';

  void _open([FoodItem? item]) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => EditItemScreen(foodId: item?.id)));

  Future<void> _delete(FoodItem f) async {
    final menu = context.read<MenuService>();
    if (await confirmDialog(context,
        title: 'Delete ${f.name}?', message: 'Yeh item menu se hamesha ke liye hat jayega.', confirm: 'Delete', danger: true)) {
      menu.deleteItem(f.id);
      if (mounted) showAppSnack(context, '${f.name} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuService>();
    final all = menu.allItems;
    final cats = ['All', ...menuCategories.where((c) => all.any((i) => i.category == c))];
    if (!cats.contains(_cat)) _cat = 'All';
    var items = _cat == 'All' ? all : all.where((i) => i.category == _cat).toList();
    if (_query.isNotEmpty) {
      items = items.where((i) => i.name.toLowerCase().contains(_query.toLowerCase())).toList();
    }

    return ListView(padding: const EdgeInsets.only(top: 8, bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(children: [
          AppIconButton(icon: Icons.chevron_left, size: 40, onTap: () => AdminShell.of(context)?.goBack()),
          const SizedBox(width: 12),
          Expanded(child: Text('Manage Menu', style: AppText.h1())),
          SizedBox(
            width: 120,
            child: PrimaryButton(label: 'Add Item', icon: Icons.add, height: 38, onPressed: () => _open()),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(
          height: 48,
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            style: AppText.body(),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              hintText: 'Search menu items',
              hintStyle: AppText.body(AppColors.textSecondary),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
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
      const SizedBox(height: 14),
      ChipRow(
        labels: [for (final c in cats) c == 'All' ? 'All (${all.length})' : c],
        selected: cats.indexOf(_cat),
        onSelected: (i) => setState(() => _cat = cats[i]),
      ),
      const SizedBox(height: 14),
      for (final f in items)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: AppCard(
            padding: const EdgeInsets.all(13),
            child: Row(children: [
              Opacity(opacity: f.available ? 1 : 0.5, child: FoodImage(f.image, width: 60, height: 60)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.name, style: AppText.bodySemi()),
                  Text('${f.category} · ${formatRs(f.price)}', style: AppText.caption()),
                  const SizedBox(height: 2),
                  Row(children: [
                    Transform.scale(
                      scale: 0.8,
                      alignment: Alignment.centerLeft,
                      child: Switch(value: f.available, onChanged: (v) => menu.setAvailable(f.id, v)),
                    ),
                    Text(f.available ? 'Available' : 'Unavailable',
                        style: AppText.caption(f.available ? AppColors.success : AppColors.textSecondary)),
                  ]),
                ]),
              ),
              Column(children: [
                AppIconButton(icon: Icons.edit_outlined, size: 32, soft: true, onTap: () => _open(f)),
                const SizedBox(height: 8),
                AppIconButton(
                    icon: Icons.delete_outline,
                    size: 32,
                    soft: true,
                    iconColor: AppColors.danger,
                    onTap: () => _delete(f)),
              ]),
            ]),
          ),
        ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Koi item nahi mila.', textAlign: TextAlign.center, style: AppText.body(AppColors.textSecondary)),
        ),
    ]);
  }
}
