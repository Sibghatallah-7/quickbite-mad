import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../admin/admin_shell.dart';
import '../customer/customer_shell.dart';
import 'signup_screen.dart';

/// Opens the right panel for the signed-in account and clears the back stack.
void openHomeForRole(BuildContext context) {
  final isAdmin = context.read<AuthService>().isAdmin;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => isAdmin ? const AdminShell() : const CustomerShell()),
    (_) => false,
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'ali.khan@gmail.com');
  final _password = TextEditingController(text: 'ali12345');
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final error = await context.read<AuthService>().login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      showAppSnack(context, error);
      return;
    }
    openHomeForRole(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 24), children: [
            Row(children: [
              const LogoMark(size: 40),
              const SizedBox(width: 10),
              Text('QuickBite', style: AppText.h2()),
            ]),
            const SizedBox(height: 30),
            Text('Welcome back!', style: AppText.h1()),
            const SizedBox(height: 6),
            Text('Login to order your favourite food.', style: AppText.body(AppColors.textSecondary)),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              icon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Password',
              hint: 'Your password',
              icon: Icons.lock_outline,
              controller: _password,
              password: true,
              validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final err = await context.read<AuthService>().sendPasswordReset(_email.text);
                  if (!context.mounted) return;
                  showAppSnack(context, err ?? 'Password reset link ${_email.text.trim()} par bhej diya gaya.');
                },
                child: Text('Forgot password?', style: AppText.label(AppColors.primary)),
              ),
            ),
            const SizedBox(height: 4),
            PrimaryButton(label: 'Login', loading: _loading, onPressed: _login),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.shield_outlined, size: 20, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'One login for everyone. Admin accounts open the Dashboard automatically.',
                    style: AppText.caption(AppColors.textPrimary),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Text('Demo: admin@quickbite.com / admin123',
                textAlign: TextAlign.center, style: AppText.caption()),
            const SizedBox(height: 40),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('New to QuickBite? ', style: AppText.body(AppColors.textSecondary)),
              GestureDetector(
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                child: Text('Create account', style: AppText.bodySemi(AppColors.primary)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
