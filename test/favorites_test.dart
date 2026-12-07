import 'dart:convert';

import 'package:app/models/meal.dart';
import 'package:app/screens/meal_detail_screen.dart';
import 'package:app/services/favorites_storage.dart';
import 'package:app/services/meal_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _meal = Meal(id: '52771', name: 'Salmon Bake', thumbnailUrl: '');
const _recipeJson = '''
{
  "meals": [
    {
      "idMeal": "52771",
      "strMeal": "Salmon Bake",
      "strInstructions": "Bake and serve.",
      "strIngredient1": "salmon",
      "strMeasure1": "200 g"
    }
  ]
}
''';

void main() {
  testWidgets('Saving and removing a favorite survive reopening', (
    tester,
  ) async {
    final preferences = _TestPreferences();
    final api = MealApi(
      client: MockClient((_) async => http.Response(_recipeJson, 200)),
    );
    addTearDown(api.close);

    Future<void> openRecipe() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          home: MealDetailScreen(
            meal: _meal,
            mealApi: api,
            favoritesStorage: FavoritesStorage(preferences: preferences),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openRecipe();
    final saveButton = find.byTooltip('Save to favorites');
    final removeButton = find.byTooltip('Remove from favorites');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(removeButton, findsOneWidget);

    final savedJson = jsonDecode(preferences.values.values.single);
    final savedMeal = Meal.fromJson(savedJson as Map<String, dynamic>);
    expect(savedMeal.id, _meal.id);
    expect(savedMeal.instructions, 'Bake and serve.');
    expect(savedMeal.ingredients.single.measure, '200 g');

    await openRecipe();
    expect(removeButton, findsOneWidget);
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(preferences.values, isEmpty);

    await openRecipe();
    expect(saveButton, findsOneWidget);
  });
}

class _TestPreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<bool> containsKey(String key) async => values.containsKey(key);

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}
