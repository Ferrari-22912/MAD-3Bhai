import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/core/error/failures.dart';
import 'package:three_bhai/features/recipe/data/datasources/recipe_remote_data_source.dart';
import 'package:three_bhai/features/recipe/data/models/recipe_model.dart';
import 'package:three_bhai/features/recipe/domain/entities/ingredient.dart';
import 'package:three_bhai/features/recipe/domain/entities/recipe_search_result.dart';

/// Persistent cache shared by mobile preferences and browser local storage.
/// Entries are scoped to the current user; no credentials or tokens are stored.
class CachedRecipeRemoteDataSource implements RecipeRemoteDataSource {
  CachedRecipeRemoteDataSource(
    this._remote, {
    String Function()? userScope,
  }) : _userScope = userScope ?? _defaultScope;

  static String _defaultScope() => 'shared';

  static const _prefix = 'recipe_results_v1_';
  static const _freshFor = Duration(hours: 24);
  static const _staleFor = Duration(days: 7);
  static const _maxEntries = 20;

  /// Removes only this app's persisted recipe-result cache.
  static Future<int> clearCache() async {
    final preferences = await SharedPreferences.getInstance();
    final keys = preferences
        .getKeys()
        .where((key) => key.startsWith(_prefix))
        .toList(growable: false);
    for (final key in keys) {
      await preferences.remove(key);
    }
    return keys.length;
  }

  final RecipeRemoteDataSource _remote;
  final String Function() _userScope;
  Future<SharedPreferences>? _preferences;
  final Map<String, Future<RecipeSearchResult>> _inFlight = {};

  Future<SharedPreferences> get _prefs =>
      _preferences ??= SharedPreferences.getInstance();

  @override
  Future<RecipeSearchResult> findRecipes(
    List<Ingredient> ingredients, {
    bool forceRefresh = false,
  }) async {
    if (ingredients.isEmpty) {
      return _remote.findRecipes(ingredients, forceRefresh: forceRefresh);
    }

    final key = _cacheKey(ingredients);
    // A forced request must never be coalesced with an ordinary in-flight
    // request, otherwise pull-to-refresh could return a stale pending result.
    final requestKey = forceRefresh ? '$key|refresh' : key;
    final pending = _inFlight[requestKey];
    if (pending != null) return pending;

    final request = _load(key, ingredients, forceRefresh: forceRefresh);
    _inFlight[requestKey] = request;
    try {
      return await request;
    } finally {
      if (identical(_inFlight[requestKey], request)) {
        _inFlight.remove(requestKey);
      }
    }
  }

  Future<RecipeSearchResult> _load(
    String key,
    List<Ingredient> ingredients, {
    required bool forceRefresh,
  }) async {
    final SharedPreferences prefs;
    try {
      prefs = await _prefs;
    } catch (_) {
      // Storage may be disabled or full in a browser; do not block the search.
      return _remote.findRecipes(ingredients, forceRefresh: forceRefresh);
    }

    final cached = _decode(prefs.getString(key));
    final now = DateTime.now();

    if (!forceRefresh &&
        cached != null &&
        now.difference(cached.savedAt) < _freshFor) {
      return cached.result;
    }

    try {
      final result = await _remote.findRecipes(
        ingredients,
        forceRefresh: forceRefresh,
      );
      try {
        await prefs.setString(key, _encode(result, now));
        await _trimCache(prefs);
      } catch (_) {
        // Cache writes are best-effort; the fresh response remains usable.
      }
      return result;
    } on Failure catch (error) {
      final age = cached == null ? null : now.difference(cached.savedAt);
      if (cached != null &&
          age! < _staleFor &&
          (error is NetworkFailure || error is ServerFailure)) {
        return cached.result;
      }
      rethrow;
    }
  }

  String _cacheKey(List<Ingredient> ingredients) {
    final names = ingredients
        .map((ingredient) => ingredient.name.trim().toLowerCase())
        .toSet()
        .toList()
      ..sort();
    final encoded = base64Url.encode(
      utf8.encode(jsonEncode({'user': _userScope(), 'ingredients': names})),
    );
    return '$_prefix${encoded.replaceAll('=', '')}';
  }

  String _encode(RecipeSearchResult result, DateTime savedAt) => jsonEncode({
        'savedAt': savedAt.millisecondsSinceEpoch,
        'source': result.sourceName,
        'recipes': result.recipes.map(RecipeModel.toJson).toList(),
      });

  _CachedResult? _decode(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic> ||
          json['savedAt'] is! num ||
          json['recipes'] is! List) {
        return null;
      }
      final recipes = (json['recipes'] as List)
          .whereType<Map<String, dynamic>>()
          .map(RecipeModel.fromJson)
          .toList(growable: false);
      return _CachedResult(
        savedAt:
            DateTime.fromMillisecondsSinceEpoch((json['savedAt'] as num).toInt()),
        result: RecipeSearchResult(
          recipes: recipes,
          sourceName: (json['source'] ?? 'Recipe service').toString(),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _trimCache(SharedPreferences prefs) async {
    final keys = prefs.getKeys().where((key) => key.startsWith(_prefix));
    if (keys.length <= _maxEntries) return;

    final entries = <MapEntry<String, int>>[];
    for (final key in keys) {
      final decoded = _decode(prefs.getString(key));
      entries.add(MapEntry(key, decoded?.savedAt.millisecondsSinceEpoch ?? 0));
    }
    entries.sort((a, b) => a.value.compareTo(b.value));
    final removeCount = entries.length - _maxEntries;
    for (final entry in entries.take(removeCount)) {
      await prefs.remove(entry.key);
    }
  }
}

class _CachedResult {
  const _CachedResult({required this.savedAt, required this.result});

  final DateTime savedAt;
  final RecipeSearchResult result;
}
