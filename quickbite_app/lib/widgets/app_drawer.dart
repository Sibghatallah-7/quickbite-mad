import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// One row in the side drawer.
class DrawerEntry {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final int? badge;
  const DrawerEntry(this.icon, this.label, this.onTap, {this.selected = false, this.badge});
}

/// Side drawer used by both the customer app and the admin panel.
/// Shows the signed-in user at the top, the entries, and Logout at the bottom.
class AppDrawer extends StatelessWidget {
  final String roleLabel;
  final List<DrawerEntry> entries;
  final VoidCallback onLogout;

  const AppDrawer({super.key, required this.roleLabel, required this.entries, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    return Drawer(
      width: 290,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(24))),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 28, 24, 24),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(topRight: Radius.circular(24)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const LogoMark(size: 32, inverted: true),
              const SizedBox(width: 10),
              Text('QuickBite', style: AppText.h3(Colors.white)),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Text(user?.initials ?? '', style: AppText.h3(AppColors.primary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.name ?? '',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySemi(Colors.white)),
                  Text(user?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(Colors.white.withValues(alpha: 0.85))),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(roleLabel, style: AppText.label(Colors.white)),
            ),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(12, 16, 12, 16), children: [
            for (final e in entries) _tile(context, e),
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 16),
          child: LogoutButton(onTap: () {
            Navigator.of(context).pop();
            onLogout();
          }),
        ),
      ]),
    );
  }

  Widget _tile(BuildContext context, DrawerEntry e) {
    final color = e.selected ? AppColors.primary : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: e.selected ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).pop();
            e.onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(children: [
              Icon(e.icon, size: 22, color: color),
              const SizedBox(width: 14),
              Expanded(child: Text(e.label, style: AppText.bodyMedium(color))),
              if (e.badge != null && e.badge! > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                  child: Text('${e.badge}', style: AppText.label(Colors.white)),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Small hamburger button that opens the nearest Scaffold's drawer.
class OpenDrawerButton extends StatelessWidget {
  const OpenDrawerButton({super.key});

  @override
  Widget build(BuildContext context) =>
      AppIconButton(icon: Icons.menu_rounded, onTap: () => Scaffold.of(context).openDrawer());
}
