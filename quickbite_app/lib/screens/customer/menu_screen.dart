import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/menu_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'customer_shell.dart';
import '../../widgets/food_widgets.dart';

class MenuScreen extends StatefulWidget {
  final String? initialCategory;
  const MenuScreen({super.key, this.initialCategory});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late String _category = widget.initialCategory ?? 'All';
  bool _searching = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuService>();
    final all = menu.customerMenu;
    final cats = ['All', ...menuCategories.where((c) => all.any((i) => i.category == c))];
    if (!cats.contains(_category)) _category = 'All';

    var items = _category == 'All' ? all : all.where((i) => i.category == _category).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      items = items.where((i) => i.name.toLowerCase().contains(q)).toList();
    }

    return ListView(padding: const EdgeInsets.only(top: 8, bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(
          height: 44,
          child: Row(children: [
            AppIconButton(icon: Icons.chevron_left, size: 40, onTap: () => CustomerShell.of(context)?.goBack()),
            const SizedBox(width: 12),
            Expanded(
              child: _searching
                  ? TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: AppText.body(),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        hintText: 'Search the menu',
                        hintStyle: AppText.body(AppColors.textSecondary),
                        border: InputBorder.none,
                      ),
                    )
                  : Text('Our Menu', style: AppText.h1()),
            ),
            AppIconButton(
              icon: _searching ? Icons.close : Icons.search,
              onTap: () => setState(() {
                _searching = !_searching;
                _query = '';
              }),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      ChipRow(
        labels: cats,
        selected: cats.indexOf(_category),
        onSelected: (i) => setState(() => _category = cats[i]),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text('${items.length} item${items.length == 1 ? '' : 's'}', style: AppText.caption()),
      ),
      const SizedBox(height: 16),
      for (final f in items)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: MenuRow(food: f),
        ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Kuch nahi mila.', textAlign: TextAlign.center, style: AppText.body(AppColors.textSecondary)),
        ),
    ]);
  }
}
