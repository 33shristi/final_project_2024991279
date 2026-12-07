import 'dart:async';
import 'dart:convert';

import 'package:app/models/meal.dart';
import 'package:app/screens/main_screen.dart';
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
            favoritesStorage: FavoritesStorage.withPreferences(preferences),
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

  testWidgets(
    'Favorites opens a saved recipe offline and refreshes on return',
    (tester) async {
      final removal = Completer<void>();
      final preferences = _TestPreferences(
        pendingRemoval: removal.future,
        failFirstLoad: true,
      )..values['unrelated'] = 'Not a recipe';
      final storage = FavoritesStorage.withPreferences(preferences);
      final recipe = Meal.fromJson(
        (jsonDecode(_recipeJson)['meals'] as List).single
            as Map<String, dynamic>,
      );
      await storage.setFavorite(recipe, true);

      final requests = <String>[];
      final api = MealApi(
        client: MockClient((request) async {
          requests.add(request.url.pathSegments.last);
          return http.Response('Unavailable', 503);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(
        MaterialApp(
          home: MainScreen(mealApi: api, favoritesStorage: storage),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Could not load categories.'), findsOneWidget);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load favorites.'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Salmon Bake'));
      await tester.pumpAndSettle();
      expect(find.text('200 g salmon'), findsOneWidget);
      expect(find.text('Bake and serve.'), findsOneWidget);
      expect(requests, ['categories.php']);

      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.pump();
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      removal.complete();
      await tester.pumpAndSettle();
      expect(
        find.text('Tap the heart on a recipe to save it here.'),
        findsOneWidget,
      );
      expect(find.text('Salmon Bake'), findsNothing);
    },
  );
}

class _TestPreferences extends Fake implements SharedPreferencesAsync {
  _TestPreferences({this.pendingRemoval, bool failFirstLoad = false})
    : _listErrors = [
        if (failFirstLoad) StateError('Storage temporarily unavailable'),
      ];

  final values = <String, String>{};
  final Future<void>? pendingRemoval;
  final List<StateError> _listErrors;

  @override
  Future<bool> containsKey(String key) async => values.containsKey(key);

  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async {
    if (_listErrors.isNotEmpty) {
      throw _listErrors.removeAt(0);
    }
    return {
      for (final entry in values.entries)
        if (allowList == null || allowList.contains(entry.key))
          entry.key: entry.value,
    };
  }

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    await pendingRemoval;
    values.remove(key);
  }
}
