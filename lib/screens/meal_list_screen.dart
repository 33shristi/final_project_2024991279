import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/catalog_message.dart';
import '../widgets/meal_results.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({
    super.key,
    required this.category,
    required this.mealApi,
    required this.favoritesStorage,
  });

  final Category category;
  final MealApi mealApi;
  final FavoritesStorage favoritesStorage;

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  late Future<List<Meal>> _meals;

  @override
  void initState() {
    super.initState();
    _meals = widget.mealApi.fetchMealsByCategory(widget.category.name);
  }

  void _retry() {
    final request = widget.mealApi.fetchMealsByCategory(widget.category.name);
    setState(() {
      _meals = request;
    });
  }

  void _openMeal(Meal meal) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          meal: meal,
          mealApi: widget.mealApi,
          favoritesStorage: widget.favoritesStorage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: FutureBuilder<List<Meal>>(
              future: _meals,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Loading meals',
                    ),
                  );
                }

                final meals = snapshot.data ?? const <Meal>[];
                if (meals.isEmpty) {
                  return CatalogMessage(
                    message: snapshot.hasError
                        ? 'Could not load meals.'
                        : 'No meals found in this category.',
                    onRetry: _retry,
                  );
                }

                return MealResults(meals: meals, onMealTap: _openMeal);
              },
            ),
          ),
        ),
      ),
    );
  }
}
