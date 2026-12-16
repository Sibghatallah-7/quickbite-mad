import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quickbite/screens/admin/edit_item_screen.dart';
import 'package:quickbite/services/menu_service.dart';
import 'package:quickbite/widgets/common.dart';

// 1x1 red PNG, the same shape of string the "Add from mobile" picker saves.
const _phonePhoto =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg==';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('photo sheet offers Gallery, Camera and the ready pictures', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => MenuService(),
      child: const MaterialApp(home: EditItemScreen()),
    ));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
    expect(find.text('Add from mobile'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Or pick a ready picture'), findsOneWidget);
  });

  testWidgets('a phone photo saved on an item is shown to customers', (tester) async {
    final menu = MenuService();
    final f = menu.allItems.first;
    menu.updateItem(f.id,
        name: f.name, category: f.category, price: f.price, description: f.description, image: _phonePhoto, available: true);
    expect(menu.byId(f.id)!.image, _phonePhoto);
    await tester.pumpWidget(MaterialApp(home: FoodImage(menu.byId(f.id)!.image, width: 80, height: 80)));
    final img = tester.widget<Image>(find.byType(Image));
    expect(img.image, isA<MemoryImage>());
  });
}
