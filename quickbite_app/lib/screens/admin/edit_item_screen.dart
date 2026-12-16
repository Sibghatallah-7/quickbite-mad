import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/menu_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Add (foodId == null) or edit a menu item. Saved changes show up in the customer app at once.
class EditItemScreen extends StatefulWidget {
  final String? foodId;
  const EditItemScreen({super.key, this.foodId});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  String _category = menuCategories.first;
  String _image = foodImages.values.first;
  bool _available = true;

  bool get _isNew => widget.foodId == null;

  @override
  void initState() {
    super.initState();
    final f = widget.foodId == null ? null : context.read<MenuService>().byId(widget.foodId!);
    if (f != null) {
      _name.text = f.name;
      _price.text = '${f.price}';
      _desc.text = f.description;
      _category = f.category;
      _image = f.image;
      _available = f.available;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool _loadingPhoto = false;

  /// Camera works on Android/iOS and on phone browsers; desktop has no camera picker.
  bool get _cameraSupported =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  /// Picks a photo from the phone (gallery or camera), shrinks it and keeps it as a
  /// base64 data string. It is saved inside the menu item, so customers see it on
  /// every phone and on the web, without needing Firebase Storage.
  Future<void> _pickFromDevice(ImageSource source) async {
    setState(() => _loadingPhoto = true);
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 60,
      );
      if (file == null) return; // user cancelled
      final bytes = await file.readAsBytes();
      if (bytes.length > 700 * 1024) {
        if (mounted) showAppSnack(context, 'Photo bohat bari hai, koi aur photo try karein');
        return;
      }
      final mime = (file.mimeType ?? '').startsWith('image/') ? file.mimeType! : 'image/jpeg';
      if (!mounted) return;
      setState(() => _image = 'data:$mime;base64,${base64Encode(bytes)}');
    } catch (e) {
      if (mounted) {
        showAppSnack(context,
            source == ImageSource.camera ? 'Camera nahi khul saka' : 'Photo nahi mil saki, dobara try karein');
      }
    } finally {
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  void _pickPhoto() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Choose photo', style: AppText.h2()),
            const SizedBox(height: 14),
            Text('Add from mobile', style: AppText.label()),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: _SourceButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFromDevice(ImageSource.gallery);
                  },
                ),
              ),
              if (_cameraSupported) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _SourceButton(
                    icon: Icons.photo_camera_outlined,
                    label: 'Camera',
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickFromDevice(ImageSource.camera);
                    },
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 18),
            Text('Or pick a ready picture', style: AppText.label()),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                for (final img in foodImages.values)
                  GestureDetector(
                    onTap: () {
                      setState(() => _image = img);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: img == _image ? AppColors.primary : Colors.transparent, width: 3),
                      ),
                      child: FoodImage(img, radius: 11),
                    ),
                  ),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  void _save() {
    if (_loadingPhoto) return;
    if (!_formKey.currentState!.validate()) return;
    final menu = context.read<MenuService>();
    final price = int.parse(_price.text.trim());
    if (_isNew) {
      menu.addItem(
          name: _name.text.trim(),
          category: _category,
          price: price,
          description: _desc.text.trim(),
          image: _image,
          available: _available);
    } else {
      menu.updateItem(widget.foodId!,
          name: _name.text.trim(),
          category: _category,
          price: price,
          description: _desc.text.trim(),
          image: _image,
          available: _available);
    }
    showAppSnack(context, _isNew ? 'Item added to menu' : 'Changes saved');
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final menu = context.read<MenuService>();
    final nav = Navigator.of(context);
    if (await confirmDialog(context,
        title: 'Delete item?', message: 'Yeh item menu se hamesha ke liye hat jayega.', confirm: 'Delete', danger: true)) {
      menu.deleteItem(widget.foodId!);
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: PageHeader(title: _isNew ? 'Add Item' : 'Edit Item'),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(24, 14, 24, 16), children: [
                GestureDetector(
                  onTap: _pickPhoto,
                  child: SizedBox(
                    height: 170,
                    child: Stack(fit: StackFit.expand, children: [
                      FoodImage(_image, radius: 16),
                      if (_loadingPhoto)
                        Container(
                          decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(16)),
                          child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                        ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.image_outlined, size: 16),
                            const SizedBox(width: 6),
                            Text('Change photo', style: AppText.label()),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Item name',
                  hint: 'e.g. Zinger Burger',
                  controller: _name,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                ),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Category', style: AppText.label()),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        style: AppText.body(),
                        icon: const Icon(Icons.keyboard_arrow_down),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                        ),
                        items: [for (final c in menuCategories) DropdownMenuItem(value: c, child: Text(c))],
                        onChanged: (v) => setState(() => _category = v ?? _category),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Price (Rs)',
                      hint: '650',
                      controller: _price,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        return (n == null || n <= 0) ? 'Enter a price' : null;
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Description',
                  hint: 'What is in it?',
                  controller: _desc,
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Add a short description' : null,
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Available to order', style: AppText.bodyMedium()),
                        Text('Customers can see and order this item', style: AppText.caption()),
                      ]),
                    ),
                    Switch(value: _available, onChanged: (v) => setState(() => _available = v)),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(children: [
                if (!_isNew) ...[
                  Material(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _delete,
                      child: const SizedBox(
                          width: 52, height: 52, child: Icon(Icons.delete_outline, color: AppColors.danger)),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(child: PrimaryButton(label: _isNew ? 'Add to Menu' : 'Save Changes', onPressed: _save)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SourceButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 6),
            Text(label, style: AppText.label(AppColors.primary)),
          ]),
        ),
      ),
    );
  }
}
