import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  MealApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Category>> fetchCategories() async {
    final json = await _getJson('categories.php');
    final categories = json['categories'] as List<dynamic>;
    return categories
        .cast<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) {
    return _getMeals('filter.php', {'c': category});
  }

  Future<List<Meal>> searchMeals(String name) {
    return _getMeals('search.php', {'s': name});
  }

  Future<Meal?> fetchMeal(String id) async {
    final json = await _getJson('lookup.php', query: {'i': id});
    final meals = json['meals'] as List<dynamic>? ?? [];
    if (meals.isEmpty) {
      return null;
    }
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<List<Meal>> _getMeals(
    String endpoint,
    Map<String, String> query,
  ) async {
    final json = await _getJson(endpoint, query: query);
    final meals = json['meals'] as List<dynamic>? ?? [];
    return meals.cast<Map<String, dynamic>>().map(Meal.fromJson).toList();
  }

  Future<Map<String, dynamic>> _getJson(
    String endpoint, {
    Map<String, String>? query,
  }) async {
    final url = Uri.https(
      'www.themealdb.com',
      '/api/json/v1/1/$endpoint',
      query,
    );
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'TheMealDB responded with HTTP ${response.statusCode}.',
        url,
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  void close() => _client.close();
}
