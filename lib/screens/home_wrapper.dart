import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../services/database_service.dart';
import '../services/favorites_service.dart';
import 'dashboard_screen.dart';
import 'account_screen.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int _currentIndex = 0;
  
  final DatabaseService _dbService = DatabaseService();
  final FavoritesService _favoritesService = FavoritesService();
  
  List<Item> _marketItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGlobalData();
  }

  Future<void> _loadGlobalData() async {
    await _favoritesService.loadFavorites();
    final items = await _dbService.fetchMarketItems();
    
    if (mounted) {
      setState(() {
        _marketItems = items;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.green)),
      );
    }

    final List<Widget> screens = [
      DashboardScreen(
        allMarketItems: _marketItems,
        onRefresh: _loadGlobalData, // NEW: Pass the refresh function down
      ),
      AccountScreen(allMarketItems: _marketItems),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.green,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Market'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}