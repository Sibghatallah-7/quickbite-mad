import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'screens/auth/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/backend.dart';
import 'services/cart_service.dart';
import 'services/menu_service.dart';
import 'services/order_service.dart';
import 'services/store_settings.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Uses Firebase when lib/firebase_options.dart is configured for this
  // platform; otherwise runs in offline demo mode.
  await Backend.init();
  // Poppins is bundled in assets/google_fonts, so the app works offline.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });
  runApp(const QuickBiteApp());
}

class QuickBiteApp extends StatefulWidget {
  const QuickBiteApp({super.key});

  @override
  State<QuickBiteApp> createState() => _QuickBiteAppState();
}

class _QuickBiteAppState extends State<QuickBiteApp> {
  final auth = AuthService();
  final menu = MenuService();
  final cart = CartService();
  final orders = OrderService();
  final settings = StoreSettings();
  String? _syncedUserId;

  @override
  void initState() {
    super.initState();
    auth.addListener(_syncWithUser);
  }

  /// When someone logs in or out, point the live Firestore listeners at them.
  void _syncWithUser() {
    final user = auth.currentUser;
    if (user?.id == _syncedUserId) return;
    _syncedUserId = user?.id;
    menu.attach(user);
    orders.attach(user);
    settings.attach(signedIn: user != null, isAdmin: user?.isAdmin ?? false);
  }

  @override
  void dispose() {
    auth.removeListener(_syncWithUser);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: menu),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider.value(value: orders),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: MaterialApp(
        title: 'QuickBite',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        // On a wide window (desktop/web) keep the phone layout centered.
        builder: (context, child) => ColoredBox(
          color: const Color(0xFFF1E9E2),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: child,
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
