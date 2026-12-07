import 'package:flutter/material.dart';
import 'package:three_bhai/core/theme/app_colors.dart';

/// The small consent line shown under the login and registration form, the
/// same way most apps link their legal documents on the sign-in screen.
class LegalFooter extends StatelessWidget {
  const LegalFooter({
    super.key,
    required this.onOpenPrivacy,
    required this.onOpenTerms,
    this.prefix = 'By continuing, you agree to our',
  });

  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenTerms;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 12.5, color: AppColors.muted);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$prefix ', style: style, textAlign: TextAlign.center),
        _LegalLink(label: 'Terms & Conditions', onTap: onOpenTerms),
        Text(' and ', style: style),
        _LegalLink(label: 'Privacy Policy', onTap: onOpenPrivacy),
        Text('.', style: style),
      ],
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.underline,
          ),
        ),
        child: Text(label),
      );
}
