import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:three_bhai/core/config/app_config.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/core/utils/validators.dart';
import 'package:three_bhai/core/widgets/gradient_button.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_state.dart';
import 'package:three_bhai/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:three_bhai/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:three_bhai/features/legal/legal_content.dart';
import 'package:three_bhai/features/legal/presentation/pages/legal_page.dart';
import 'package:three_bhai/features/legal/presentation/widgets/legal_footer.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.onAuthenticated});

  /// Called once after a successful login or registration.
  final VoidCallback onAuthenticated;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isLogin = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _setMode(bool login) {
    if (_isLogin == login || context.read<AuthCubit>().state is AuthLoading) {
      return;
    }
    setState(() => _isLogin = login);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cubit = context.read<AuthCubit>();
    if (_isLogin) {
      cubit.signIn(email: _email.text.trim(), password: _password.text);
    } else {
      cubit.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
    }
  }

  void _openLegal(LegalDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LegalPage(document: document)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is AuthSuccess) {
          widget.onAuthenticated();
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.brandGradient),
            child: Stack(
              children: [
                const Positioned(top: -80, right: -60, child: _GlowCircle(260)),
                const Positioned(
                    bottom: -110, left: -90, child: _GlowCircle(320)),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _Brand(),
                            const SizedBox(height: 28),
                            _buildCard(context, isLoading),
                            if (!AppConfig.hasSupabase) const _DemoBanner(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, bool isLoading) {
    final text = Theme.of(context).textTheme;
    final enabled = !isLoading;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _isLogin ? 'Welcome back' : 'Create your account',
                key: ValueKey(_isLogin),
                style: text.headlineSmall,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isLogin
                  ? 'Log in to see what you can cook tonight.'
                  : 'Save recipes and pick up where you left off.',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_isLogin) ...[
                    AuthTextField(
                      controller: _name,
                      label: 'Full name',
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      enabled: enabled,
                      validator: Validators.name,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: 14),
                  ],
                  AuthTextField(
                    controller: _email,
                    label: 'Email',
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    enabled: enabled,
                    validator: Validators.email,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_outline_rounded,
                    isPassword: true,
                    enabled: enabled,
                    textInputAction:
                        _isLogin ? TextInputAction.done : TextInputAction.next,
                    onSubmitted: _isLogin ? _submit : null,
                    validator: _isLogin
                        ? (v) =>
                            Validators.requiredField(v, 'Enter your password')
                        : Validators.newPassword,
                    autofillHints: [
                      _isLogin
                          ? AutofillHints.password
                          : AutofillHints.newPassword,
                    ],
                  ),
                  if (!_isLogin) ...[
                    const SizedBox(height: 14),
                    AuthTextField(
                      controller: _confirm,
                      label: 'Confirm password',
                      icon: Icons.lock_reset_rounded,
                      isPassword: true,
                      enabled: enabled,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _submit,
                      validator:
                          Validators.confirmPassword(() => _password.text),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: _isLogin ? 'Log in' : 'Create account',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _isLogin
                      ? 'New to Recipe Bhai? '
                      : 'Already have an account? ',
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                TextButton(
                  onPressed: enabled ? () => _setMode(!_isLogin) : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 40),
                  ),
                  child: Text(_isLogin ? 'Create account' : 'Log in'),
                ),
              ],
            ),
            if (_isLogin)
              TextButton.icon(
                onPressed: enabled
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ForgotPasswordPage(
                              initialEmail: _email.text.trim(),
                            ),
                          ),
                        )
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 40),
                ),
                icon: const Icon(Icons.lock_reset_rounded, size: 18),
                label: const Text('Forgot password?'),
              ),
            const SizedBox(height: 4),
            Divider(height: 1, color: AppColors.outline),
            const SizedBox(height: 10),
            LegalFooter(
              onOpenPrivacy: () => _openLegal(LegalDocument.privacy),
              onOpenTerms: () => _openLegal(LegalDocument.terms),
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Image.asset(
              'assets/images/logo.png',
              width: 112,
              height: 112,
              semanticLabel: 'Recipe Bhai logo: three brothers in chef hats',
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Recipe Bhai',
          style: text.displaySmall?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          'Three brothers. One kitchen. Zero food waste.',
          textAlign: TextAlign.center,
          style: text.bodyLarge
              ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
        ),
      ],
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Demo mode: add Supabase keys to enable real accounts.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 12.5),
          ),
        ),
      );
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle(this.size);
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.12),
          ),
        ),
      );
}
