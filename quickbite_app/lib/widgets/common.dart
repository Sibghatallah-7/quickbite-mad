import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

/// Orange (or outlined) 52px button used across the app.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool loading;
  final double height;
  final IconData? icon;
  final Color? color;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.outlined = false,
    this.loading = false,
    this.height = 52,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    final disabled = onPressed == null || loading;
    final fg = outlined ? c : Colors.white;
    final child = loading
        ? SizedBox(
            width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySemi(fg).copyWith(fontSize: height >= 50 ? 16 : 14)),
            ),
          ]);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: outlined ? AppColors.surface : (disabled && !loading ? c.withValues(alpha: 0.45) : c),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: outlined ? BorderSide(color: c, width: 1.5) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: disabled ? null : onPressed,
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Label + 52px input with leading icon, like the Figma "Field" component.
class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData? icon;
  final TextEditingController controller;
  final bool password;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.icon,
    this.password = false,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.suffix,
    this.inputFormatters,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label, style: AppText.label()),
      const SizedBox(height: 6),
      TextFormField(
        controller: widget.controller,
        obscureText: widget.password && _hidden,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        validator: widget.validator,
        maxLines: widget.maxLines,
        style: AppText.body(),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.surface,
          hintText: widget.hint,
          hintStyle: AppText.body(AppColors.textSecondary),
          contentPadding: EdgeInsets.symmetric(
              horizontal: widget.icon == null ? 16 : 0, vertical: widget.maxLines > 1 ? 14 : 15),
          prefixIcon: widget.icon == null
              ? null
              : Icon(widget.icon, size: 20, color: AppColors.textSecondary),
          suffixIcon: widget.password
              ? IconButton(
                  icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20, color: AppColors.textSecondary),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : widget.suffix,
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.primary),
          errorBorder: border(AppColors.danger),
          focusedErrorBorder: border(AppColors.danger),
          errorStyle: AppText.caption(AppColors.danger),
        ),
      ),
    ]);
  }
}

/// 44px square white icon button with border (back, bell, search ...).
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool soft;
  final Color? iconColor;
  final int? badge;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.soft = false,
    this.iconColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: soft ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size >= 44 ? 14 : 10),
        side: soft ? BorderSide.none : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(size >= 44 ? 14 : 10),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon,
              size: size >= 44 ? 20 : 16,
              color: iconColor ?? (soft ? AppColors.primary : AppColors.textPrimary)),
        ),
      ),
    );
    if (badge == null || badge == 0) return btn;
    return Stack(clipBehavior: Clip.none, children: [
      btn,
      Positioned(
        right: -4,
        top: -5,
        child: Container(
          constraints: const BoxConstraints(minWidth: 18),
          height: 18,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
              color: AppColors.primary, borderRadius: BorderRadius.circular(100)),
          alignment: Alignment.center,
          child: Text('$badge', style: AppText.label(Colors.white).copyWith(fontSize: 10)),
        ),
      ),
    ]);
  }
}

/// White rounded card with the light border.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final bool shadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = AppColors.surface,
    this.shadow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: shadow
            ? const [BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: Offset(0, 4))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: AppText.label(selected ? Colors.white : AppColors.textPrimary)),
      ),
    );
  }
}

/// Horizontal scrolling row of chips that bleeds to the screen edge.
class ChipRow extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const ChipRow({super.key, required this.labels, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) =>
            CategoryChip(label: labels[i], selected: i == selected, onTap: () => onSelected(i)),
      ),
    );
  }
}

/// − qty + stepper.
class QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const QtyStepper({super.key, required this.qty, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback f, bool filled) => Material(
          color: filled ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: f,
            child: SizedBox(
                width: 28,
                height: 28,
                child: Icon(i, size: 16, color: filled ? Colors.white : AppColors.textPrimary)),
          ),
        );
    return Container(
      height: 40,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        btn(Icons.remove, onMinus, false),
        SizedBox(
          width: 34,
          child: Text('$qty', textAlign: TextAlign.center, style: AppText.h3()),
        ),
        btn(Icons.add, onPlus, true),
      ]),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const StatusBadge(this.status, {super.key});

  static (Color, Color) colors(OrderStatus s) => switch (s) {
        OrderStatus.pending => (AppColors.warning, AppColors.warningSoft),
        OrderStatus.preparing => (AppColors.info, AppColors.infoSoft),
        OrderStatus.onTheWay => (AppColors.primary, AppColors.primarySoft),
        OrderStatus.delivered => (AppColors.success, AppColors.successSoft),
        OrderStatus.cancelled => (AppColors.danger, AppColors.dangerSoft),
      };

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = colors(status);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(status.label, style: AppText.label(fg)),
      ]),
    );
  }
}

/// Shows a food photo. [path] can be:
/// - an asset path (the preset pictures, e.g. `assets/images/zinger_burger.png`),
/// - a `data:image/...;base64,...` string (a photo the admin added from their phone),
/// - an `http(s)://` link.
class FoodImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final double radius;

  const FoodImage(this.path, {super.key, this.width, this.height, this.radius = 12});

  // Decoded phone photos, so lists don't decode the same base64 on every rebuild.
  static final Map<String, Uint8List> _decoded = {};

  static Uint8List? _bytes(String dataUrl) {
    final cached = _decoded[dataUrl];
    if (cached != null) return cached;
    final comma = dataUrl.indexOf(',');
    if (comma < 0) return null;
    try {
      final bytes = base64Decode(dataUrl.substring(comma + 1));
      if (_decoded.length > 60) _decoded.clear();
      _decoded[dataUrl] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _fallback(BuildContext context, Object error, StackTrace? stack) => Container(
        width: width,
        height: height,
        color: AppColors.primarySoft,
        child: const Icon(Icons.fastfood_outlined, color: AppColors.primary),
      );

  @override
  Widget build(BuildContext context) {
    final Widget img;
    if (path.startsWith('data:image')) {
      final bytes = _bytes(path);
      img = bytes == null
          ? _fallback(context, 'bad image', null)
          : Image.memory(bytes, width: width, height: height, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: _fallback);
    } else if (path.startsWith('http')) {
      img = Image.network(path, width: width, height: height, fit: BoxFit.cover, errorBuilder: _fallback);
    } else {
      img = Image.asset(path, width: width, height: height, fit: BoxFit.cover, errorBuilder: _fallback);
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}

/// A row inside a settings/profile style list: soft icon box, title, subtitle, trailing.
class ListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  const ListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.bodyMedium()),
              if (subtitle != null) Text(subtitle!, style: AppText.caption()),
            ]),
          ),
          ?trailing,
          if (trailing == null && showChevron)
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textPrimary),
        ]),
      ),
    );
  }
}

/// White card holding [ListRow]s separated by thin dividers.
class ListCard extends StatelessWidget {
  final List<Widget> children;
  const ListCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: AppColors.border));
      }
      rows.add(children[i]);
    }
    return AppCard(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: rows));
  }
}

/// Soft red logout button from Profile / Settings.
class LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const LogoutButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.dangerSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.logout, size: 20, color: AppColors.danger),
            const SizedBox(width: 10),
            Text('Logout', style: AppText.h3(AppColors.danger)),
          ]),
        ),
      ),
    );
  }
}

/// Header row: back button, centered title, optional trailing.
class PageHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  const PageHeader({super.key, required this.title, this.trailing, this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(alignment: Alignment.center, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppIconButton(
              icon: Icons.chevron_left, onTap: onBack ?? () => Navigator.of(context).maybePop()),
        ),
        Text(title, style: AppText.h2()),
        if (trailing != null) Align(alignment: Alignment.centerRight, child: trailing!),
      ]),
    );
  }
}

/// Label/value row in totals cards.
class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const SummaryRow(this.label, this.value, {super.key, this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(label, style: bold ? AppText.h3() : AppText.body(AppColors.textSecondary))),
        Text(value,
            style: bold
                ? AppText.h3(valueColor ?? AppColors.primary)
                : AppText.bodyMedium(valueColor ?? AppColors.textPrimary)),
      ]),
    );
  }
}

/// Labelled bottom navigation (customer & admin).
class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const BottomNavItem(this.icon, this.activeIcon, this.label);
}

class AppBottomNav extends StatelessWidget {
  final List<BottomNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const AppBottomNav({super.key, required this.items, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(top: 10, bottom: 10 + MediaQuery.of(context).padding.bottom, left: 12, right: 12),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onTap(i),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 56,
                    height: 30,
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Icon(i == index ? items[i].activeIcon : items[i].icon,
                        size: 22, color: i == index ? AppColors.primary : AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(items[i].label,
                      style: i == index
                          ? AppText.label(AppColors.primary)
                          : AppText.caption().copyWith(fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small "BOLT" logo square.
class LogoMark extends StatelessWidget {
  final double size;
  final bool inverted;
  const LogoMark({super.key, this.size = 40, this.inverted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Icon(Icons.bolt_rounded,
          size: size * 0.62, color: inverted ? AppColors.primary : Colors.white),
    );
  }
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}

/// Simple text-entry dialog. Returns the new value or null.
Future<String?> showEditDialog(
  BuildContext context, {
  required String title,
  required String initial,
  String? hint,
  TextInputType? keyboardType,
}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        keyboardType: keyboardType,
        style: AppText.body(),
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, c.text.trim()),
          child: Text('Save', style: AppText.bodySemi(AppColors.primary)),
        ),
      ],
    ),
  );
}

Future<bool> confirmDialog(BuildContext context,
    {required String title, required String message, String confirm = 'Yes', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirm, style: AppText.bodySemi(danger ? AppColors.danger : AppColors.primary)),
        ),
      ],
    ),
  );
  return r ?? false;
}
