import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  FavoritesStorage({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  String _key(String mealId) => 'favorite_meal.$mealId';

  Future<bool> isFavorite(String mealId) {
    return _preferences.containsKey(_key(mealId));
  }

  Future<void> setFavorite(Meal meal, bool isFavorite) {
    final key = _key(meal.id);
    if (isFavorite) {
      return _preferences.setString(key, jsonEncode(meal.toJson()));
    }
    return _preferences.remove(key);
  }
}
