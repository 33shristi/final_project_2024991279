import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  FavoritesStorage();

  FavoritesStorage.withPreferences(SharedPreferencesAsync this._preferences);

  static const _keyPrefix = 'favorite_meal.';
  SharedPreferencesAsync? _preferences;
  Future<void> _pendingWrites = Future.value();

  SharedPreferencesAsync get _store =>
      _preferences ??= SharedPreferencesAsync();

  String _key(String mealId) => '$_keyPrefix$mealId';

  Future<bool> isFavorite(String mealId) async {
    await _pendingWrites;
    return _store.containsKey(_key(mealId));
  }

  Future<List<Meal>> loadFavorites() async {
    await _pendingWrites;
    final preferences = await _store.getAll();
    final meals = <Meal>[];

    for (final entry in preferences.entries) {
      final value = entry.value;
      if (entry.key.startsWith(_keyPrefix) && value is String) {
        meals.add(Meal.fromJson(jsonDecode(value) as Map<String, dynamic>));
      }
    }

    meals.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return meals;
  }

  Future<void> setFavorite(Meal meal, bool isFavorite) {
    final write = _pendingWrites.then((_) {
      final key = _key(meal.id);
      if (isFavorite) {
        return _store.setString(key, jsonEncode(meal.toJson()));
      }
      return _store.remove(key);
    });

    // Reads wait for the write to finish. The caller still receives write errors.
    _pendingWrites = write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return write;
  }
}
