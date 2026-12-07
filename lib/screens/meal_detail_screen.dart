import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/catalog_message.dart';
import '../widgets/favorite_button.dart';
import '../widgets/meal_photo.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.meal,
    required MealApi this.mealApi,
    this.favoritesStorage,
  });

  const MealDetailScreen.saved({
    super.key,
    required this.meal,
    required this.favoritesStorage,
  }) : mealApi = null;

  final Meal meal;
  final MealApi? mealApi;
  final FavoritesStorage? favoritesStorage;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal?> _recipe;

  @override
  void initState() {
    super.initState();
    _recipe = _loadRecipe();
  }

  Future<Meal?> _loadRecipe() {
    return widget.mealApi?.fetchMeal(widget.meal.id) ??
        Future.value(widget.meal);
  }

  void _retry() {
    final request = _loadRecipe()..ignore();
    setState(() {
      _recipe = request;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: FutureBuilder<Meal?>(
              future: _recipe,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Loading recipe',
                    ),
                  );
                }

                final recipe = snapshot.data;
                if (recipe == null) {
                  return CatalogMessage(
                    message: snapshot.hasError
                        ? 'Could not load this recipe.'
                        : 'Recipe not found.',
                    onRetry: _retry,
                  );
                }

                return _RecipeContent(
                  meal: recipe,
                  favoritesStorage: widget.favoritesStorage,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeContent extends StatelessWidget {
  const _RecipeContent({required this.meal, required this.favoritesStorage});

  final Meal meal;
  final FavoritesStorage? favoritesStorage;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = [
      meal.category,
      meal.area,
    ].where((value) => value.isNotEmpty).join(' · ');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: MealPhoto(url: meal.thumbnailUrl),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(meal.name, style: textTheme.headlineMedium)),
              const SizedBox(width: 8),
              FavoriteButton(meal: meal, storage: favoritesStorage),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description, style: textTheme.bodyLarge),
          ],
          const SizedBox(height: 24),
          Text('Ingredients', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          if (meal.ingredients.isEmpty)
            const Text('Ingredients are unavailable.')
          else
            for (final ingredient in meal.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  ingredient.measure.isEmpty
                      ? ingredient.name
                      : '${ingredient.measure} ${ingredient.name}',
                  style: textTheme.bodyLarge,
                ),
              ),
          const SizedBox(height: 24),
          Text('Instructions', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            meal.instructions.isEmpty
                ? 'Cooking instructions are unavailable.'
                : meal.instructions.replaceAll('\r\n', '\n'),
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
