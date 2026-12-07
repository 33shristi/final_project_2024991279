import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/catalog_message.dart';
import '../widgets/meal_photo.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  const MealListScreen({
    super.key,
    required this.category,
    required this.mealApi,
  });

  final Category category;
  final MealApi mealApi;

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
        builder: (context) =>
            MealDetailScreen(meal: meal, mealApi: widget.mealApi),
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

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: meals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return _MealRow(meal: meal, onTap: () => _openMeal(meal));
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({required this.meal, required this.onTap});

  final Meal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 62,
                  child: MealPhoto(url: meal.thumbnailUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(meal.name, style: theme.textTheme.titleMedium),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
