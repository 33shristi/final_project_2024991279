import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/catalog_message.dart';
import '../widgets/meal_results.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.mealApi});

  final MealApi mealApi;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _submittedQuery = '';
  Future<List<Meal>>? _results;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      _clear();
      return;
    }
    FocusScope.of(context).unfocus();
    _search(query);
  }

  void _search(String query) {
    final request = widget.mealApi.searchMeals(query);
    // FutureBuilder subscribes on the next frame, even if the request fails first.
    request.ignore();
    setState(() {
      _submittedQuery = query;
      _results = request;
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _submittedQuery = '';
      _results = null;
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
        title: const Text('Search meals'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Meal name',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: _clear,
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.clear),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _submit,
                        child: const Text('Search'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _results == null
                      ? const SizedBox.shrink()
                      : FutureBuilder<List<Meal>>(
                          future: _results,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState !=
                                ConnectionState.done) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  semanticsLabel: 'Searching for meals',
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return CatalogMessage(
                                message: 'Could not search for meals.',
                                onRetry: () => _search(_submittedQuery),
                              );
                            }
                            final meals = snapshot.requireData;
                            if (meals.isEmpty) {
                              return CatalogMessage(
                                message:
                                    'No meals found for “$_submittedQuery”.',
                              );
                            }
                            return MealResults(
                              meals: meals,
                              onMealTap: _openMeal,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
