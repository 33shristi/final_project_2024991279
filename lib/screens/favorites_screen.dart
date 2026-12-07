import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/catalog_message.dart';
import '../widgets/meal_results.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.storage});

  final FavoritesStorage storage;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Meal>> _meals;

  @override
  void initState() {
    super.initState();
    _meals = widget.storage.loadFavorites();
  }

  void _reload() {
    final meals = widget.storage.loadFavorites()..ignore();
    setState(() {
      _meals = meals;
    });
  }

  Future<void> _openMeal(Meal meal) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MealDetailScreen.saved(
          meal: meal,
          favoritesStorage: widget.storage,
        ),
      ),
    );
    if (mounted) {
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: FutureBuilder<List<Meal>>(
          future: _meals,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading favorites',
                ),
              );
            }
            if (snapshot.hasError) {
              return CatalogMessage(
                message: 'Could not load favorites.',
                onRetry: _reload,
              );
            }
            final meals = snapshot.requireData;
            if (meals.isEmpty) {
              return const CatalogMessage(
                message: 'Tap the heart on a recipe to save it here.',
              );
            }
            return MealResults(meals: meals, onMealTap: _openMeal);
          },
        ),
      ),
    );
  }
}
