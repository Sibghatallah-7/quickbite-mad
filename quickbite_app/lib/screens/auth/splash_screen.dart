import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _dots =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final restoring = context.read<AuthService>().restoreSession();
    _timer = Timer(const Duration(milliseconds: 1800), () async {
      // Already signed in with Firebase? Go straight to the right home.
      final signedIn = await restoring;
      if (!mounted) return;
      if (signedIn) return openHomeForRole(context);
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, _, _) => const OnboardingScreen(),
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      ));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(children: [
          const Spacer(),
          const LogoMark(size: 104, inverted: true),
          const SizedBox(height: 20),
          Text('QuickBite', style: AppText.h1(Colors.white).copyWith(fontSize: 32, height: 1.25)),
          const SizedBox(height: 12),
          Text('Garam khana, jaldi delivery', style: AppText.body(Colors.white.withValues(alpha: 0.9))),
          const Spacer(),
          AnimatedBuilder(
            animation: _dots,
            builder: (_, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = (_dots.value * 3).floor() == i;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: active ? 1 : 0.5),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          Text('v1.0', style: AppText.caption(Colors.white.withValues(alpha: 0.7))),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
