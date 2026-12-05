import 'dart:async';

import 'package:app/main.dart';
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

void main() {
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
}
