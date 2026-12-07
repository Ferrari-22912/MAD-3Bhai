import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:three_bhai/features/auth/domain/usecases/password_reset.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_in.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_out.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_up.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:three_bhai/features/auth/presentation/pages/auth_page.dart';
import 'package:three_bhai/features/legal/legal_content.dart';
import 'package:three_bhai/features/legal/presentation/pages/legal_page.dart';
import 'package:three_bhai/features/legal/presentation/widgets/legal_footer.dart';

void main() {
  test('every legal document has titled, non-empty sections', () {
    expect(LegalContent.privacy, isNotEmpty);
    expect(LegalContent.terms, isNotEmpty);
    for (final section in [...LegalContent.privacy, ...LegalContent.terms]) {
      expect(section.title.trim(), isNotEmpty);
      expect(
        section.paragraphs.length + section.bullets.length,
        greaterThan(0),
        reason: '${section.title} should have content',
      );
    }
  });

  test('support contact is present in both documents', () {
    for (final sections in [LegalContent.privacy, LegalContent.terms]) {
      final text = sections
          .expand((s) => [...s.paragraphs, ...s.bullets])
          .join(' ');
      expect(text, contains(LegalContent.supportEmail));
    }
  });

  testWidgets('LegalFooter opens both documents', (tester) async {
    var privacyOpened = 0;
    var termsOpened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LegalFooter(
            onOpenPrivacy: () => privacyOpened++,
            onOpenTerms: () => termsOpened++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Privacy Policy'));
    await tester.tap(find.text('Terms & Conditions'));

    expect(privacyOpened, 1);
    expect(termsOpened, 1);
  });

  testWidgets('LegalPage renders a privacy policy section', (tester) async {
    AppColors.usePalette(AppPalette.options.first);
    await tester.pumpWidget(
      const MaterialApp(home: LegalPage(document: LegalDocument.privacy)),
    );

    expect(find.text('Privacy Policy'), findsWidgets);
    expect(find.text('1. Who we are'), findsOneWidget);
    expect(find.textContaining('Last updated'), findsOneWidget);
  });

  testWidgets('login page links to the Privacy Policy and Terms', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppColors.usePalette(AppPalette.options.first);
    final repository = MockAuthRepository();
    final cubit = AuthCubit(
      signIn: SignIn(repository),
      signUp: SignUp(repository),
      signOut: SignOut(repository),
      sendPasswordResetEmail: SendPasswordResetEmail(repository),
      updatePassword: UpdatePassword(repository),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: cubit,
        child: MaterialApp(home: AuthPage(onAuthenticated: () {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terms & Conditions'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('1. Who we are'), findsOneWidget);
  });
}
