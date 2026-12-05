import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/core/utils/validators.dart';
import 'package:three_bhai/core/widgets/gradient_button.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_state.dart';
import 'package:three_bhai/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _updated = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().updatePassword(password: _password.text);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthPasswordUpdated) {
            setState(() => _updated = true);
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return Scaffold(
            body: DecoratedBox(
              decoration: const BoxDecoration(gradient: AppColors.brandGradient),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: _updated
                            ? _PasswordUpdated(
                                key: const ValueKey('password-updated'),
                                onContinue: widget.onContinue,
                              )
                            : _PasswordForm(
                                key: const ValueKey('password-form'),
                                formKey: _formKey,
                                password: _password,
                                confirm: _confirm,
                                isLoading: isLoading,
                                onSubmit: _submit,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

class _PasswordForm extends StatelessWidget {
  const _PasswordForm({
    super.key,
    required this.formKey,
    required this.password,
    required this.confirm,
    required this.isLoading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController password;
  final TextEditingController confirm;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => _ResetCard(
        icon: Icons.password_rounded,
        title: 'Choose a new password',
        subtitle:
            'Create a new password for your Recipe Bhai account. '
            'The reset link must still be valid.',
        children: [
          Form(
            key: formKey,
            child: Column(
              children: [
                AuthTextField(
                  controller: password,
                  label: 'New password',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  enabled: !isLoading,
                  validator: Validators.newPassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: confirm,
                  label: 'Confirm new password',
                  icon: Icons.lock_reset_rounded,
                  isPassword: true,
                  enabled: !isLoading,
                  validator: Validators.confirmPassword(() => password.text),
                  textInputAction: TextInputAction.done,
                  onSubmitted: onSubmit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Save new password',
            isLoading: isLoading,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: isLoading
                ? null
                : () => Navigator.of(context).pushNamedAndRemoveUntil(
                      '/',
                      (route) => false,
                    ),
            child: const Text('Link expired? Back to log in'),
          ),
        ],
      );
}

class _PasswordUpdated extends StatelessWidget {
  const _PasswordUpdated({super.key, required this.onContinue});

  final VoidCallback onContinue;

  Future<void> _openApp(BuildContext context) async {
    final appUri = Uri(
      scheme: 'com.threebhai.app',
      host: 'auth',
      path: '/open',
    );
    try {
      final opened = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) _showAppNotOpened(context);
    } catch (_) {
      if (context.mounted) _showAppNotOpened(context);
    }
  }

  void _showAppNotOpened(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Open Recipe Bhai on your device and sign in with your new '
            'password.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => _ResetCard(
        icon: Icons.check_circle_outline_rounded,
        title: 'Password updated',
        subtitle: kIsWeb
            ? 'Your password is ready. Open the Recipe Bhai app and sign in '
                'with your new password.'
            : 'Your new password is ready. Continue to your Recipe Bhai '
                'account.',
        children: [
          if (kIsWeb) ...[
            GradientButton(
              label: 'Open Recipe Bhai app',
              icon: Icons.open_in_new_rounded,
              isLoading: false,
              onPressed: () {
                _openApp(context);
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onContinue,
              child: const Text('Continue in this browser instead'),
            ),
          ] else
            GradientButton(
              label: 'Continue to Recipe Bhai',
              icon: Icons.arrow_forward_rounded,
              isLoading: false,
              onPressed: onContinue,
            ),
        ],
      );
}

class _ResetCard extends StatelessWidget {
  const _ResetCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/images/logo.png',
                width: 76,
                height: 76,
                fit: BoxFit.cover,
                semanticLabel: 'Recipe Bhai app logo',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'RECIPE BHAI',
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
              letterSpacing: 2.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Three brothers. One kitchen. Zero food waste.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          Icon(icon, size: 42, color: AppColors.primary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}
