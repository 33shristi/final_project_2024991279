import 'package:flutter/material.dart';

import '../services/meal_api.dart';
import 'home_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.mealApi});

  final MealApi? mealApi;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final MealApi _mealApi;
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
        title: Text(_selectedTab == 0 ? 'Recipe Explorer' : 'Search meals'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: _selectedTab,
          sizing: StackFit.expand,
          children: [
            _tab(0, HomeScreen(mealApi: _mealApi)),
            _tab(1, SearchScreen(mealApi: _mealApi)),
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
        ],
      ),
    );
  }
}
