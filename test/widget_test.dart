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
}
