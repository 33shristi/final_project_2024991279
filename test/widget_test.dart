import 'dart:async';

import 'package:app/app_info.dart';
import 'package:app/main.dart';
import 'package:app/models/meal.dart';
import 'package:app/services/meal_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const categoriesJson = '''
{
  "categories": [
    {
      "strCategory": "Seafood",
      "strCategoryThumb": "https://www.themealdb.com/images/category/seafood.png"
    },
    {"strCategory": "Vegetarian"}
  ]
}
''';

const mealThumbnail = 'https://www.themealdb.com/images/media/meals/salmon.jpg';
const mealsJson =
    '''
{
  "meals": [
    {"idMeal": "52771", "strMeal": "Salmon Bake", "strMealThumb": "$mealThumbnail"}
  ]
}
''';

const recipeJson =
    '''
{
  "meals": [
    {
      "idMeal": "52771",
      "strMeal": "Salmon Bake",
      "strMealThumb": "$mealThumbnail",
      "strCategory": "Seafood",
      "strArea": "British",
      "strInstructions": "Bake and serve.",
      "strIngredient1": " salmon ",
      "strMeasure1": " 200 g ",
      "strIngredient2": null,
      "strIngredient3": " ",
      "strIngredient20": "sea salt",
      "strMeasure20": null
    }
  ]
}
''';

void main() {
  test('Uses the recipe country when the area is missing', () {
    final meal = Meal.fromJson({
      'idMeal': '53483',
      'strMeal': 'Acaraje',
      'strArea': ' ',
      'strCountry': ' Brazil ',
    });
    expect(meal.area, 'Brazil');
  });

  testWidgets('Shows loading, then the category names and thumbnails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final response = Completer<http.Response>();
    final api = MealApi(client: MockClient((_) => response.future));
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(http.Response(categoriesJson, 200));
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Vegetarian'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_outlined), findsWidgets);
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      'https://www.themealdb.com/images/category/seafood.png',
    );
  });

  testWidgets('Retry reloads categories after a failed request', (
    tester,
  ) async {
    var requests = 0;
    final api = MealApi(
      client: MockClient((_) async {
        requests++;
        return requests == 1
            ? http.Response('Unavailable', 503)
            : http.Response(categoriesJson, 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    expect(find.text('Could not load categories.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(requests, 2);
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('Opens the selected category and shows its meals', (
    tester,
  ) async {
    final filterResponse = Completer<http.Response>();
    final requests = <Uri>[];
    final api = MealApi(
      client: MockClient((request) async {
        requests.add(request.url);
        if (request.url.path.endsWith('/categories.php')) {
          return http.Response(categoriesJson, 200);
        }
        return filterResponse.future;
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seafood'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(requests.last.path, '/api/json/v1/1/filter.php');
    expect(requests.last.queryParameters, {'c': 'Seafood'});

    filterResponse.complete(http.Response(mealsJson, 200));
    await tester.pumpAndSettle();
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Salmon Bake'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, mealThumbnail);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(requests, hasLength(2));
  });

  testWidgets('Meal list retries and handles a null result', (tester) async {
    var mealRequests = 0;
    final api = MealApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/categories.php')) {
          return http.Response(categoriesJson, 200);
        }
        mealRequests++;
        return mealRequests == 1
            ? http.Response('Unavailable', 503)
            : http.Response('{"meals": null}', 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetarian'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load meals.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(mealRequests, 2);
    expect(find.text('No meals found in this category.'), findsOneWidget);
  });

  testWidgets('Opens a meal and loads its recipe details by ID', (
    tester,
  ) async {
    var lookups = 0;
    final api = MealApi(
      client: MockClient((request) async {
        final endpoint = request.url.pathSegments.last;
        if (endpoint == 'categories.php') {
          return http.Response(categoriesJson, 200);
        }
        if (endpoint == 'filter.php') {
          return http.Response(mealsJson, 200);
        }
        expect(endpoint, 'lookup.php');
        expect(request.url.queryParameters, {'i': '52771'});
        lookups++;
        if (lookups == 1) {
          return http.Response('Unavailable', 503);
        }
        if (lookups == 2) {
          return http.Response('{"meals": null}', 200);
        }
        return http.Response(recipeJson, 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salmon Bake'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load this recipe.'), findsOneWidget);

    final retry = find.widgetWithText(FilledButton, 'Retry');
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('Recipe not found.'), findsOneWidget);

    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(lookups, 3);
    expect(find.text('Salmon Bake'), findsOneWidget);
    expect(find.text('Seafood · British'), findsOneWidget);
    expect(find.text('200 g salmon'), findsOneWidget);
    expect(find.text('sea salt'), findsOneWidget);
    expect(find.text('Bake and serve.'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, mealThumbnail);
  });

  testWidgets('Searches by name and opens a matching recipe', (tester) async {
    final searchResponse = Completer<http.Response>();
    final queries = <String?>[];
    final api = MealApi(
      client: MockClient((request) async {
        switch (request.url.pathSegments.last) {
          case 'categories.php':
            return http.Response(categoriesJson, 200);
          case 'search.php':
            queries.add(request.url.queryParameters['s']);
            return searchResponse.future;
          case 'lookup.php':
            return http.Response(recipeJson, 200);
          default:
            return http.Response('Not found', 404);
        }
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  salmon bake  ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(queries, ['salmon bake']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    searchResponse.complete(http.Response(mealsJson, 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salmon Bake'));
    await tester.pumpAndSettle();
    expect(find.text('200 g salmon'), findsOneWidget);
  });

  testWidgets('Search can retry, show no matches, and clear the query', (
    tester,
  ) async {
    var requests = 0;
    final api = MealApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/categories.php')) {
          return http.Response(categoriesJson, 200);
        }
        expect(request.url.pathSegments.last, 'search.php');
        expect(request.url.queryParameters, {'s': 'unknown meal'});
        requests++;
        return requests == 1
            ? http.Response('Unavailable', 503)
            : http.Response('{"meals": null}', 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));
    await tester.pumpAndSettle();

    final searchButton = find.widgetWithText(FilledButton, 'Search');
    await tester.tap(searchButton);
    await tester.pumpAndSettle();
    expect(requests, 0);

    final field = find.byType(TextField);
    await tester.enterText(field, 'unknown meal');
    await tester.tap(searchButton);
    await tester.pumpAndSettle();
    expect(find.text('Could not search for meals.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    final noMatches = find.text('No meals found for “unknown meal”.');
    expect(requests, 2);
    expect(noMatches, findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller?.text, isEmpty);
    expect(noMatches, findsNothing);
  });

  testWidgets('Bottom tabs keep the category grid and search results', (
    tester,
  ) async {
    final categoriesResponse = Completer<http.Response>();
    final requests = <String>[];
    final api = MealApi(
      client: MockClient((request) async {
        final endpoint = request.url.pathSegments.last;
        requests.add(endpoint);
        if (endpoint == 'categories.php') {
          return categoriesResponse.future;
        }
        return http.Response(mealsJson, 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    final searchTab = find.widgetWithText(NavigationDestination, 'Search');
    await tester.tap(searchTab);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);

    final field = find.byType(TextField);
    await tester.enterText(field, 'salmon');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();
    expect(find.text('Salmon Bake'), findsOneWidget);

    categoriesResponse.complete(http.Response(categoriesJson, 200));
    await tester.tap(field);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Salmon Bake'), findsNothing);

    await tester.tap(searchTab);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller?.text, 'salmon');
    expect(find.text('Salmon Bake'), findsOneWidget);
    expect(requests, ['categories.php', 'search.php']);
  });

  testWidgets('Shows the student profile in the bottom navigation', (
    tester,
  ) async {
    final api = MealApi(
      client: MockClient((_) async => http.Response(categoriesJson, 200)),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(mealApi: api));
    await tester.pumpAndSettle();
    expect(find.text(appName), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.byIcon(Icons.info_outline), findsNothing);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();

    expect(find.text(studentName), findsOneWidget);
    expect(find.text('Student ID $studentId'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });
}
