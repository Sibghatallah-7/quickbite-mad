import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class _Page {
  final String image;
  final String title;
  final String body;
  const _Page(this.image, this.title, this.body);
}

const _pages = [
  _Page('assets/images/chicken_biryani.png', 'Your cravings, delivered fast',
      'Burgers, pizza, biryani aur bohat kuch — QuickBite kitchen se seedha aap ke ghar.'),
  _Page('assets/images/zinger_burger.png', 'Make it just the way you like',
      'Size chunein, extras add karein, aur apna order apne hisaab se banayein.'),
  _Page('assets/images/pepperoni_pizza.png', 'Track every order live',
      'Kitchen se darwaze tak, har step ka pata chalta rahega.'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _finish() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Text('Skip', style: AppText.bodyMedium(AppColors.textSecondary)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: FoodImage(_pages[i].image, width: double.infinity, radius: 24)),
                  const SizedBox(height: 20),
                  Row(
                    children: List.generate(_pages.length, (d) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: d == _index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: d == _index ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(100),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Text(_pages[i].title, style: AppText.h1().copyWith(fontSize: 26, height: 1.25)),
                  const SizedBox(height: 16),
                  Text(_pages[i].body, style: AppText.body(AppColors.textSecondary)),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
            PrimaryButton(
              label: last ? 'Get Started' : 'Next',
              onPressed: () => last
                  ? _finish()
                  : _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
            ),
          ]),
        ),
      ),
    );
  }
}
