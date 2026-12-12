import 'package:flutter/material.dart';

import '../app_info.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.mealApi, this.favoritesStorage});

  final MealApi? mealApi;
  final FavoritesStorage? favoritesStorage;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _titles = [appName, 'Search meals', 'Favorites', 'Profile'];

  late final MealApi _mealApi;
  late final FavoritesStorage _favorites =
      widget.favoritesStorage ?? FavoritesStorage();
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _mealApi = widget.mealApi ?? MealApi();
  }

  @override
  void dispose() {
    if (widget.mealApi == null) {
      _mealApi.close();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedTab) {
      return;
    }
    setState(() {
      _selectedTab = index;
    });
  }

  Widget _tab(int index, Widget child) {
    final isSelected = index == _selectedTab;
    return TickerMode(
      enabled: isSelected,
      child: ExcludeFocus(excluding: !isSelected, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedTab]),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: _selectedTab,
          sizing: StackFit.expand,
          children: [
            _tab(
              0,
              HomeScreen(mealApi: _mealApi, favoritesStorage: _favorites),
            ),
            _tab(
              1,
              SearchScreen(mealApi: _mealApi, favoritesStorage: _favorites),
            ),
            _tab(
              2,
              _selectedTab == 2
                  ? FavoritesScreen(storage: _favorites)
                  : const SizedBox.shrink(),
            ),
            _tab(3, const ProfileScreen()),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
