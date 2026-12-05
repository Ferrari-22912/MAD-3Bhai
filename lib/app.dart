import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:three_bhai/core/config/app_config.dart';
import 'package:three_bhai/core/navigation/auth_redirect.dart';
import 'package:three_bhai/core/navigation/password_recovery_intent.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/core/theme/app_theme.dart';
import 'package:three_bhai/core/theme/app_theme_cubit.dart';
import 'package:three_bhai/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:three_bhai/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:three_bhai/features/auth/domain/repositories/auth_repository.dart';
import 'package:three_bhai/features/auth/domain/usecases/password_reset.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_in.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_out.dart';
import 'package:three_bhai/features/auth/domain/usecases/sign_up.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:three_bhai/features/auth/presentation/pages/auth_page.dart';
import 'package:three_bhai/features/auth/presentation/pages/reset_password_page.dart';
import 'package:three_bhai/features/chat/data/repositories/local_chat_repository.dart';
import 'package:three_bhai/features/chat/data/repositories/supabase_chat_repository.dart';
import 'package:three_bhai/features/chat/domain/repositories/chat_repository.dart';
import 'package:three_bhai/features/chat/domain/usecases/chat_usecases.dart';
import 'package:three_bhai/features/chat/presentation/bloc/chat_cubit.dart';
import 'package:three_bhai/features/chat/presentation/pages/chat_page.dart';
import 'package:three_bhai/features/recipe/data/datasources/cached_recipe_remote_data_source.dart';
import 'package:three_bhai/features/recipe/data/datasources/edge_function_recipe_data_source.dart';
import 'package:three_bhai/features/recipe/data/datasources/meal_db_recipe_data_source.dart';
import 'package:three_bhai/features/recipe/data/datasources/recipe_remote_data_source.dart';
import 'package:three_bhai/features/recipe/data/repositories/local_history_repository.dart';
import 'package:three_bhai/features/recipe/data/repositories/mock_ingredient_repository.dart';
import 'package:three_bhai/features/recipe/data/repositories/recipe_repository_impl.dart';
import 'package:three_bhai/features/recipe/data/repositories/supabase_history_repository.dart';
import 'package:three_bhai/features/recipe/domain/entities/ingredient.dart';
import 'package:three_bhai/features/recipe/domain/entities/search_record.dart';
import 'package:three_bhai/features/recipe/domain/repositories/history_repository.dart';
import 'package:three_bhai/features/recipe/domain/repositories/ingredient_repository.dart';
import 'package:three_bhai/features/recipe/domain/repositories/recipe_repository.dart';
import 'package:three_bhai/features/recipe/domain/usecases/find_recipes.dart';
import 'package:three_bhai/features/recipe/domain/usecases/get_ingredients.dart';
import 'package:three_bhai/features/recipe/domain/usecases/history_usecases.dart';
import 'package:three_bhai/features/recipe/presentation/bloc/history_cubit.dart';
import 'package:three_bhai/features/recipe/presentation/bloc/ingredient_selection_cubit.dart';
import 'package:three_bhai/features/recipe/presentation/bloc/recipe_results_cubit.dart';
import 'package:three_bhai/features/recipe/presentation/pages/history_page.dart';
import 'package:three_bhai/features/recipe/presentation/pages/ingredient_selection_page.dart';
import 'package:three_bhai/features/recipe/presentation/pages/recipe_results_page.dart';
import 'package:three_bhai/features/settings/presentation/pages/settings_page.dart';

abstract final class AppRoutes {
  static const auth = '/';
  static const ingredients = '/ingredients';
  static const resetPassword = '/reset-password';
  static const settings = '/settings';
}

class ThreeBhaiApp extends StatefulWidget {
  const ThreeBhaiApp({
    super.key,
    this.initialPasswordRecovery = false,
    this.initialEmailConfirmation = false,
    this.appLinks,
  });

  final bool initialPasswordRecovery;
  final bool initialEmailConfirmation;
  final AppLinks? appLinks;

  @override
  State<ThreeBhaiApp> createState() => _ThreeBhaiAppState();
}

class _ThreeBhaiAppState extends State<ThreeBhaiApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<dynamic>? _authSubscription;
  StreamSubscription<Uri>? _appLinkSubscription;
  late bool _recoveryRouteActive;
  late bool _emailConfirmationPending;

  @override
  void initState() {
    super.initState();
    _recoveryRouteActive =
        widget.initialPasswordRecovery || _startsOnPasswordResetRoute();
    _emailConfirmationPending = widget.initialEmailConfirmation;

    if (!kIsWeb) {
      final appLinks = widget.appLinks ?? AppLinks();
      _appLinkSubscription = appLinks.uriLinkStream.listen(_handleAppLink);
    }

    if (AppConfig.hasSupabase) {
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
        (data) {
          if (data.event == AuthChangeEvent.passwordRecovery) {
            _openPasswordReset();
          } else if (data.event == AuthChangeEvent.signedIn &&
              _emailConfirmationPending) {
            _completeEmailConfirmation();
          }
        },
      );
    }
  }

  void _handleAppLink(Uri? uri) {
    if (uri == null) return;
    if (AuthRedirect.isEmailConfirmation(uri)) {
      _emailConfirmationPending = true;
      // The SDK and this listener both receive app links. If the SDK has
      // already exchanged the PKCE code, finish routing even though its
      // signedIn event arrived before this listener classified the URI.
      if (AppConfig.hasSupabase &&
          Supabase.instance.client.auth.currentUser != null) {
        _completeEmailConfirmation();
      }
    }
    unawaited(_handleAppLinkAsync(uri));
  }

  Future<void> _handleAppLinkAsync(Uri uri) async {
    if (await PasswordRecoveryIntent.consumeCallback(uri)) {
      _openPasswordReset();
    }
  }

  void _completeEmailConfirmation() {
    if (!mounted || !_emailConfirmationPending) return;
    _emailConfirmationPending = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.ingredients,
        (route) => false,
      );
    });
  }

  void _openPasswordReset() {
    if (!mounted || _recoveryRouteActive) return;
    _recoveryRouteActive = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.resetPassword,
        (route) => false,
      );
    });
  }

  bool _startsOnPasswordResetRoute() {
    final uri = kIsWeb
        ? Uri.base
        : Uri.parse(
            WidgetsBinding.instance.platformDispatcher.defaultRouteName,
          );
    return AuthRedirect.isPasswordRecovery(uri);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _appLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useSupabase = AppConfig.hasSupabase;

    return BlocProvider<AppThemeCubit>(
      create: (_) => AppThemeCubit()..restore(),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<http.Client>(
            create: (_) => http.Client(),
            dispose: (client) => client.close(),
          ),
          RepositoryProvider<AuthRepository>(
            create: (_) {
              if (useSupabase) {
                return SupabaseAuthRepository(Supabase.instance.client);
              }
              return MockAuthRepository();
            },
          ),
          RepositoryProvider<IngredientRepository>(
            create: (_) => MockIngredientRepository(),
          ),
          RepositoryProvider<HistoryRepository>(
            create: (context) {
              if (useSupabase) {
                return SupabaseHistoryRepository(Supabase.instance.client);
              }
              return LocalHistoryRepository(context.read<AuthRepository>());
            },
          ),
          RepositoryProvider<ChatRepository>(
            create: (context) {
              if (useSupabase) {
                return SupabaseChatRepository(Supabase.instance.client);
              }
              return LocalChatRepository(context.read<AuthRepository>());
            },
          ),
          RepositoryProvider<RecipeRemoteDataSource>(
            create: (context) {
              if (useSupabase) {
                return EdgeFunctionRecipeDataSource(Supabase.instance.client);
              }
              return MealDbRecipeDataSource(context.read<http.Client>());
            },
          ),
          RepositoryProvider<RecipeRepository>(
            create: (context) {
              final authRepository = context.read<AuthRepository>();
              return RecipeRepositoryImpl(
                CachedRecipeRemoteDataSource(
                  context.read<RecipeRemoteDataSource>(),
                  userScope: () =>
                      authRepository.currentUser?.id ?? 'signed_out',
                ),
              );
            },
          ),
        ],
        child: BlocProvider<AuthCubit>(
          create: (context) {
            final repo = context.read<AuthRepository>();
            return AuthCubit(
              signIn: SignIn(repo),
              signUp: SignUp(repo),
              signOut: SignOut(repo),
              sendPasswordResetEmail: SendPasswordResetEmail(repo),
              updatePassword: UpdatePassword(repo),
            );
          },
          child: BlocBuilder<AppThemeCubit, AppPalette>(
            builder: (context, palette) {
              AppColors.usePalette(palette);
              // A restored Supabase session skips the login screen.
              final signedIn =
                  context.read<AuthRepository>().currentUser != null;

              return MaterialApp(
                navigatorKey: _navigatorKey,
                title: 'Recipe Bhai',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                initialRoute: _recoveryRouteActive
                    ? AppRoutes.resetPassword
                    : signedIn
                        ? AppRoutes.ingredients
                        : AppRoutes.auth,
                routes: {
                  AppRoutes.auth: (context) => AuthPage(
                        onAuthenticated: () => Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.ingredients),
                      ),
                  AppRoutes.resetPassword: (context) => ResetPasswordPage(
                        onContinue: () {
                          _recoveryRouteActive = false;
                          _navigatorKey.currentState?.pushNamedAndRemoveUntil(
                            AppRoutes.ingredients,
                            (route) => false,
                          );
                        },
                      ),
                  AppRoutes.settings: (context) => SettingsPage(
                        onSignedOut: () {
                          _navigatorKey.currentState?.pushNamedAndRemoveUntil(
                            AppRoutes.auth,
                            (route) => false,
                          );
                        },
                      ),
                  AppRoutes.ingredients: (context) =>
                      BlocProvider<IngredientSelectionCubit>(
                        create: (context) => IngredientSelectionCubit(
                          GetIngredients(context.read<IngredientRepository>()),
                        )..load(),
                        child: IngredientSelectionPage(
                          onGenerate: (ingredients) =>
                              _openLiveResults(context, ingredients),
                          onOpenHistory: () => _openHistory(context),
                          onOpenChat: () => _openChat(context),
                          onOpenSettings: () => Navigator.of(context)
                              .pushNamed(AppRoutes.settings),
                        ),
                      ),
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

void _openLiveResults(BuildContext context, List<Ingredient> ingredients) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<RecipeResultsCubit>(
        create: (ctx) => RecipeResultsCubit(FindRecipes(
          ctx.read<RecipeRepository>(),
          ctx.read<HistoryRepository>(),
        ))
          ..search(ingredients),
        child: RecipeResultsPage(
          labels: [for (final i in ingredients) '${i.emoji} ${i.name}'],
        ),
      ),
    ),
  );
}

void _openSaved(BuildContext context, SearchRecord record) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<RecipeResultsCubit>(
        create: (ctx) => RecipeResultsCubit(FindRecipes(
          ctx.read<RecipeRepository>(),
          ctx.read<HistoryRepository>(),
        ))
          ..showSaved(record),
        child: RecipeResultsPage(
          labels: record.ingredients,
          canSearchAgain: false,
        ),
      ),
    ),
  );
}

void _openHistory(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (pageContext) => BlocProvider<HistoryCubit>(
        create: (ctx) {
          final repo = ctx.read<HistoryRepository>();
          return HistoryCubit(
            getHistory: GetHistory(repo),
            deleteItem: DeleteHistoryItem(repo),
            clearAll: ClearHistory(repo),
          )..load();
        },
        child: HistoryPage(onOpen: (record) => _openSaved(pageContext, record)),
      ),
    ),
  );
}

void _openChat(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<ChatCubit>(
        create: (ctx) {
          final repo = ctx.read<ChatRepository>();
          return ChatCubit(
            load: LoadChat(repo),
            send: SendChatMessage(repo),
            clear: ClearChat(repo),
          )..load();
        },
        child: const ChatPage(),
      ),
    ),
  );
}
