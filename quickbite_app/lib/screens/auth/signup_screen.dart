import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _agree = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      showAppSnack(context, 'Please agree to the Terms & Privacy Policy.');
      return;
    }
    setState(() => _loading = true);
    final error = await context.read<AuthService>().register(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
        );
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
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppIconButton(icon: Icons.chevron_left, onTap: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 16),
            Text('Create account', style: AppText.h1()),
            const SizedBox(height: 6),
            Text('Sign up in a minute and get Rs 200 off your first order.',
                style: AppText.body(AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Full name',
              hint: 'Ali Khan',
              icon: Icons.person_outline,
              controller: _name,
              validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Email',
              hint: 'ali.khan@gmail.com',
              icon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Phone',
              hint: '+92 300 1234567',
              icon: Icons.phone_outlined,
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().length < 10) ? 'Enter your phone number' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              hint: 'Min. 8 characters',
              icon: Icons.lock_outline,
              controller: _password,
              password: true,
              validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => setState(() => _agree = !_agree),
              child: Row(children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _agree ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _agree ? AppColors.primary : AppColors.border, width: 1.5),
                  ),
                  child: _agree ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                ),
                const SizedBox(width: 10),
                Text('I agree to the Terms & Privacy Policy', style: AppText.caption()),
              ]),
            ),
            const SizedBox(height: 32),
            PrimaryButton(label: 'Create Account', loading: _loading, onPressed: _submit),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Already have an account? ', style: AppText.body(AppColors.textSecondary)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text('Login', style: AppText.bodySemi(AppColors.primary)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
