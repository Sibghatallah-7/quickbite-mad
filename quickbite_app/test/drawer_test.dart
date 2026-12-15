import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quickbite/screens/admin/admin_shell.dart';
import 'package:quickbite/screens/customer/customer_shell.dart';
import 'package:quickbite/services/auth_service.dart';
import 'package:quickbite/services/cart_service.dart';
import 'package:quickbite/services/menu_service.dart';
import 'package:quickbite/services/order_service.dart';
import 'package:quickbite/services/store_settings.dart';

Future<void> pumpShell(WidgetTester tester, String email, String password, Widget shell) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  tester.view.physicalSize = const Size(430, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthService();
  await tester.runAsync(() => auth.login(email, password));
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider(create: (_) => MenuService()),
      ChangeNotifierProvider(create: (_) => CartService()),
      ChangeNotifierProvider(create: (_) => OrderService()),
      ChangeNotifierProvider(create: (_) => StoreSettings()),
    ],
    child: MaterialApp(home: shell),
  ));
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('customer drawer opens and switches to My Orders', (tester) async {
    await pumpShell(tester, 'ali.khan@gmail.com', 'ali12345', const CustomerShell());
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ali Khan'), findsWidgets);
    expect(find.text('Favourites'), findsOneWidget);
    await tester.tap(find.text('My Orders'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(find.textContaining('Active ('), findsOneWidget); // My Orders tab is showing
  });

  testWidgets('admin drawer shows pending count and opens Settings', (tester) async {
    await pumpShell(tester, 'admin@quickbite.com', 'admin123', const AdminShell());
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Pending Orders'), findsOneWidget);
    expect(find.text('Admin'), findsWidgets);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Accepting orders'), findsOneWidget);
  });
}
