import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:three_bhai/app.dart';
import 'package:three_bhai/core/config/app_config.dart';
import 'package:three_bhai/core/navigation/auth_redirect.dart';
import 'package:three_bhai/core/navigation/password_recovery_intent.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Capture the callback before Supabase initializes and consumes its auth
  // tokens. AppLinks also needs to be created early for cold starts.
  AppLinks? appLinks;
  var initialUri = kIsWeb
      ? Uri.base
      : Uri.parse(WidgetsBinding.instance.platformDispatcher.defaultRouteName);
  if (!kIsWeb) {
    appLinks = AppLinks();
    try {
      initialUri = await appLinks.getInitialLink() ?? initialUri;
    } catch (_) {
      // The platform route remains a fallback if no initial app link exists.
    }
  }
  final initialPasswordRecovery =
      await PasswordRecoveryIntent.consumeCallback(initialUri);
  final initialEmailConfirmation =
      AuthRedirect.isEmailConfirmation(initialUri);

  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(
    ThreeBhaiApp(
      initialPasswordRecovery: initialPasswordRecovery,
      initialEmailConfirmation: initialEmailConfirmation,
      appLinks: appLinks,
    ),
  );
}
