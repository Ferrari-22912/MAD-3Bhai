import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/features/recipe/data/datasources/cached_recipe_remote_data_source.dart';
import 'package:three_bhai/features/recipe/data/datasources/recipe_remote_data_source.dart';
import 'package:three_bhai/features/recipe/domain/entities/ingredient.dart';
import 'package:three_bhai/features/recipe/domain/entities/recipe_search_result.dart';

class _CountingRecipeSource implements RecipeRemoteDataSource {
  int calls = 0;
  bool lastForceRefresh = false;

  @override
  Future<RecipeSearchResult> findRecipes(
    List<Ingredient> ingredients, {
    bool forceRefresh = false,
  }) async {
    calls++;
    lastForceRefresh = forceRefresh;
    return RecipeSearchResult(recipes: const [], sourceName: 'call-$calls');
  }
}

class _BlockingRecipeSource implements RecipeRemoteDataSource {
  final requests = <Completer<RecipeSearchResult>>[];

  @override
  Future<RecipeSearchResult> findRecipes(
    List<Ingredient> ingredients, {
    bool forceRefresh = false,
  }) {
    final request = Completer<RecipeSearchResult>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  const chicken = Ingredient(
    id: 'chicken',
    name: 'Chicken',
    emoji: '🍗',
    category: IngredientCategory.proteins,
  );
  const garlic = Ingredient(
    id: 'garlic',
    name: 'Garlic',
    emoji: '🧄',
    category: IngredientCategory.vegetables,
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reuses a persisted result for the same ingredients', () async {
    final remote = _CountingRecipeSource();
    final cached = CachedRecipeRemoteDataSource(remote);

    final first = await cached.findRecipes([chicken, garlic]);
    final second = await cached.findRecipes([garlic, chicken]);

    expect(first.sourceName, 'call-1');
    expect(second.sourceName, 'call-1');
    expect(remote.calls, 1);
  });

  test('clearCache removes recipe results but leaves other preferences', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('recipe_results_v1_one', 'one');
    await preferences.setString('recipe_results_v1_two', 'two');
    await preferences.setString('history_v1_user', 'history');
    await preferences.setString('chat_v1_user', 'chat');
    await preferences.setString('recipe_bhai_theme_palette_v1', 'forest');
    await preferences.setString('unrelated_preference', 'keep');

    final removed = await CachedRecipeRemoteDataSource.clearCache();

    expect(removed, 2);
    expect(
      preferences.getKeys(),
      {
        'history_v1_user',
        'chat_v1_user',
        'recipe_bhai_theme_palette_v1',
        'unrelated_preference',
      },
    );
  });

  test('cache entries are isolated by user scope', () async {
    final remote = _CountingRecipeSource();
    var scope = 'user-a';
    final cached = CachedRecipeRemoteDataSource(
      remote,
      userScope: () => scope,
    );

    await cached.findRecipes([chicken, garlic]);
    scope = 'user-b';
    final otherUser = await cached.findRecipes([chicken, garlic]);

    expect(otherUser.sourceName, 'call-2');
    expect(remote.calls, 2);
  });

  test('force refresh bypasses cache and calls the remote source', () async {
    final remote = _CountingRecipeSource();
    final cached = CachedRecipeRemoteDataSource(remote);

    await cached.findRecipes([chicken, garlic]);
    final refreshed = await cached.findRecipes(
      [chicken, garlic],
      forceRefresh: true,
    );

    expect(refreshed.sourceName, 'call-2');
    expect(remote.calls, 2);
    expect(remote.lastForceRefresh, isTrue);
  });

  test('force refresh is not coalesced with a pending ordinary search', () async {
    final remote = _BlockingRecipeSource();
    final cached = CachedRecipeRemoteDataSource(remote);

    final ordinary = cached.findRecipes([chicken, garlic]);
    await Future<void>.delayed(Duration.zero);
    final refreshed = cached.findRecipes(
      [chicken, garlic],
      forceRefresh: true,
    );
    await Future<void>.delayed(Duration.zero);

    expect(remote.requests, hasLength(2));
    remote.requests[0].complete(
      const RecipeSearchResult(recipes: [], sourceName: 'ordinary'),
    );
    remote.requests[1].complete(
      const RecipeSearchResult(recipes: [], sourceName: 'refreshed'),
    );

    final results = await Future.wait([ordinary, refreshed]);
    expect(results.map((result) => result.sourceName), ['ordinary', 'refreshed']);
  });
}
