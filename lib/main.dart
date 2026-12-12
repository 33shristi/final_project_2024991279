import 'package:flutter/material.dart';

import 'app_info.dart';
import 'screens/main_screen.dart';
import 'services/meal_api.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.mealApi});

  final MealApi? mealApi;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E664B)),
        scaffoldBackgroundColor: const Color(0xFFFAF8F0),
      ),
      home: MainScreen(mealApi: mealApi),
    );
  }
}
