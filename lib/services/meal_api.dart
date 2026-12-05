import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';

class MealApi {
  MealApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Category>> fetchCategories() async {
    final url = Uri.https('www.themealdb.com', '/api/json/v1/1/categories.php');
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'TheMealDB responded with HTTP ${response.statusCode}.',
        url,
      );
    }
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final categories = json['categories'] as List<dynamic>;
    return categories
        .cast<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  void close() => _client.close();
}
