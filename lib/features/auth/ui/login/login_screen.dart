import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/riff_theme.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
import '../signup/signup_screen.dart';
import '../../../dashboard/ui/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().logIn(_emailCtrl.text.trim(), _passCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (ctx, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: RC.error,
          ));
        } else if (state is AuthSuccess) {
          Navigator.pushReplacement(ctx,
              MaterialPageRoute(builder: (_) => const DashboardScreen()));
        }
      },
      child: Scaffold(
        backgroundColor: RC.black,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;
            if (isWide) return _WideLayout(formContent: _buildForm(context));
            return _NarrowLayout(formContent: _buildForm(context));
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo (mobile only — hidden on wide since panel shows it)
          LayoutBuilder(builder: (ctx, c) => c.maxWidth < 600
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: SvgPicture.asset('assets/svgs/riff_logo_dark.svg',
                      height: 36, colorFilter: const ColorFilter.mode(RC.white, BlendMode.srcIn)),
                )
              : const SizedBox.shrink()),

          const Text('Welcome back',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700,
                  color: RC.white, fontFamily: 'GeneralSans')),
          const SizedBox(height: 6),
          const Text('Sign in to manage your ads on Riff',
              style: TextStyle(fontSize: 14, color: RC.grey400, fontFamily: 'GeneralSans')),
          const SizedBox(height: 36),

          // Email
          _Label('Email address'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: RC.white, fontFamily: 'GeneralSans'),
            decoration: _darkInputDec('you@brand.com'),
            validator: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email',
          ),
          const SizedBox(height: 18),

          // Password
          _Label('Password'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscure,
            style: const TextStyle(color: RC.white, fontFamily: 'GeneralSans'),
            decoration: _darkInputDec('••••••••').copyWith(
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: RC.grey400, size: 20),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => (v ?? '').length >= 6 ? null : 'Min 6 characters',
          ),
          const SizedBox(height: 28),

          // Submit
          BlocBuilder<AuthCubit, AuthState>(
            builder: (_, state) => SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: state is AuthLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RC.accent,
                  foregroundColor: RC.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: state is AuthLoading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: RC.black, strokeWidth: 2))
                    : const Text('Log in',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Switch
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text("Don't have an account? ",
                style: TextStyle(color: RC.grey400, fontSize: 13)),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<AuthCubit>(),
                  child: const SignupScreen(),
                ),
              )),
              child: const Text('Create account',
                  style: TextStyle(color: RC.accent, fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ]),
        ],
      ),
    );
  }
}

// ── Layout variants ────────────────────────────────────────────────────────────

class _WideLayout extends StatelessWidget {
  final Widget formContent;
  const _WideLayout({required this.formContent});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      // Left brand panel
      Expanded(
        flex: 5,
        child: Container(
          color: RC.blackDeep,
          child: Stack(children: [
            // Waveform art — explicit height avoids unbounded constraint
            Positioned(
              bottom: 0, left: 0, right: 0, height: 220,
              child: SvgPicture.asset('assets/svgs/waveform_hero.svg',
                  fit: BoxFit.cover),
            ),
            // Content fills the whole panel so Spacer has bounded height
            Positioned.fill(
              child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  SvgPicture.asset('assets/svgs/riff_logo_dark.svg',
                      height: 40,
                      colorFilter: const ColorFilter.mode(RC.white, BlendMode.srcIn)),
                  const Spacer(),
                  // Headline
                  const Text('Reach millions\nof music fans.',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w700,
                          color: RC.white, height: 1.2, fontFamily: 'GeneralSans')),
                  const SizedBox(height: 16),
                  const Text('Advertise directly inside the Riff feed\nand grow your audience organically.',
                      style: TextStyle(fontSize: 15, color: RC.grey400,
                          height: 1.6, fontFamily: 'GeneralSans')),
                  const SizedBox(height: 48),
                  // Stats pills
                  Row(children: const [
                    _StatPill(value: '50K+', label: 'Monthly listeners'),
                    SizedBox(width: 12),
                    _StatPill(value: '3×', label: 'Avg ad engagement'),
                    SizedBox(width: 12),
                    _StatPill(value: '100%', label: 'Real audiences'),
                  ]),
                  const SizedBox(height: 48),
                ],
              ),
            )),  // close Padding + Positioned.fill
          ]),
        ),
      ),
      // Right form panel
      Expanded(
        flex: 4,
        child: Container(
          color: RC.black,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 48),
              child: formContent,
            ),
          ),
        ),
      ),
    ]);
  }
}

class _NarrowLayout extends StatelessWidget {
  final Widget formContent;
  const _NarrowLayout({required this.formContent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RC.black,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
          child: formContent,
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value, label;
  const _StatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: RC.blackCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: RC.grey800),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: const TextStyle(
          color: RC.accent, fontSize: 18, fontWeight: FontWeight.w700,
          fontFamily: 'GeneralSans')),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(
          color: RC.grey400, fontSize: 11, fontFamily: 'GeneralSans')),
    ]),
  );
}

// ── Helpers ────────────────────────────────────────────────────────────────────

Widget _Label(String text) => Text(text,
    style: const TextStyle(color: RC.grey400, fontSize: 12,
        fontWeight: FontWeight.w500, fontFamily: 'GeneralSans'));

InputDecoration _darkInputDec(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: RC.grey600, fontFamily: 'GeneralSans'),
  filled: true,
  fillColor: RC.blackCard,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey800)),
  enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey800)),
  focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.accent, width: 1.5)),
  errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.error)),
  focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.error, width: 1.5)),
  errorStyle: const TextStyle(color: RC.error),
);
