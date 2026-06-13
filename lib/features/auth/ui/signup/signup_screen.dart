import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/riff_theme.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
import '../../../dashboard/ui/dashboard_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _storeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _storeCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signUp(
        _emailCtrl.text.trim(), _passCtrl.text, _storeCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (ctx, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message), backgroundColor: RC.error));
        } else if (state is AuthSuccess) {
          Navigator.pushAndRemoveUntil(ctx,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
              (_) => false);
        }
      },
      child: Scaffold(
        backgroundColor: RC.black,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;
            if (isWide) return _WideSignupLayout(formContent: _buildForm(context));
            return _NarrowSignupLayout(formContent: _buildForm(context));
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
          const Text('Create your store',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700,
                  color: RC.white, fontFamily: 'GeneralSans')),
          const SizedBox(height: 6),
          const Text('Start advertising on Riff today',
              style: TextStyle(fontSize: 14, color: RC.grey400, fontFamily: 'GeneralSans')),
          const SizedBox(height: 36),

          _Label('Store name'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _storeCtrl,
            style: const TextStyle(color: RC.white, fontFamily: 'GeneralSans'),
            decoration: _darkInputDec('Your brand or store name'),
            validator: (v) => (v ?? '').length >= 2 ? null : 'Min 2 characters',
          ),
          const SizedBox(height: 18),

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

          _Label('Password'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscure,
            style: const TextStyle(color: RC.white, fontFamily: 'GeneralSans'),
            decoration: _darkInputDec('Min 6 characters').copyWith(
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: RC.grey400, size: 20),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => (v ?? '').length >= 6 ? null : 'Min 6 characters',
          ),
          const SizedBox(height: 28),

          BlocBuilder<AuthCubit, AuthState>(
            builder: (_, state) => SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: state is AuthLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RC.accent, foregroundColor: RC.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: state is AuthLoading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: RC.black, strokeWidth: 2))
                    : const Text('Create account',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Already have an account? ',
                style: TextStyle(color: RC.grey400, fontSize: 13)),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Text('Log in',
                  style: TextStyle(color: RC.accent, fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ]),
        ],
      ),
    );
  }
}

class _WideSignupLayout extends StatelessWidget {
  final Widget formContent;
  const _WideSignupLayout({required this.formContent});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        flex: 5,
        child: Container(
          color: RC.blackDeep,
          child: Stack(children: [
            Positioned(
              bottom: 0, left: 0, right: 0, height: 220,
              child: SvgPicture.asset('assets/svgs/waveform_hero.svg',
                  fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset('assets/svgs/riff_logo_dark.svg',
                      height: 40,
                      colorFilter: const ColorFilter.mode(RC.white, BlendMode.srcIn)),
                  const Spacer(),
                  const Text('Your audience\nis already here.',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w700,
                          color: RC.white, height: 1.2, fontFamily: 'GeneralSans')),
                  const SizedBox(height: 16),
                  const Text('Create your store and start publishing\nads that blend into the Riff experience.',
                      style: TextStyle(fontSize: 15, color: RC.grey400,
                          height: 1.6, fontFamily: 'GeneralSans')),
                  const SizedBox(height: 48),
                  // Feature checkmarks
                  ...[
                    'Native in-feed ad placement',
                    'Real-time view tracking',
                    'Multi-media ad support',
                  ].map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(children: [
                      Container(
                        width: 20, height: 20,
                        decoration: const BoxDecoration(
                            color: RC.accent, shape: BoxShape.circle),
                        child: const Icon(Icons.check, size: 12, color: RC.black),
                      ),
                      const SizedBox(width: 10),
                      Text(f, style: const TextStyle(
                          color: RC.white, fontSize: 14, fontFamily: 'GeneralSans')),
                    ]),
                  )),
                  const SizedBox(height: 48),
                ],
              ),
            )),  // close Padding + Positioned.fill
          ]),
        ),
      ),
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

class _NarrowSignupLayout extends StatelessWidget {
  final Widget formContent;
  const _NarrowSignupLayout({required this.formContent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RC.black,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: RC.white),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
            formContent,
          ]),
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────
Widget _Label(String text) => Text(text,
    style: const TextStyle(color: RC.grey400, fontSize: 12,
        fontWeight: FontWeight.w500, fontFamily: 'GeneralSans'));

InputDecoration _darkInputDec(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: RC.grey600, fontFamily: 'GeneralSans'),
  filled: true, fillColor: RC.blackCard,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey800)),
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey800)),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.accent, width: 1.5)),
  errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.error)),
  focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.error, width: 1.5)),
  errorStyle: const TextStyle(color: RC.error),
);
