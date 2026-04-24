import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesService {
  // Singleton pattern so the entire app shares the exact same state
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  final supabase = Supabase.instance.client;
  
  // ValueNotifier alerts the UI instantly when this set changes
  final ValueNotifier<Set<String>> favoriteIds = ValueNotifier<Set<String>>({});

  // 1. Load favorites on app start
  Future<void> loadFavorites() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final response = await supabase.from('favorites').select('product_id').eq('user_id', userId);
    final Set<String> loadedIds = response.map((fav) => fav['product_id'].toString()).toSet();
    favoriteIds.value = loadedIds;
  }

  // 2. Toggle favorite state
  Future<void> toggleFavorite(String productId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final isFav = favoriteIds.value.contains(productId);
    
    // Optimistic UI update (update screen instantly before server replies)
    final newFavorites = Set<String>.from(favoriteIds.value);
    if (isFav) {
      newFavorites.remove(productId);
      favoriteIds.value = newFavorites;
      await supabase.from('favorites').delete().match({'user_id': userId, 'product_id': productId});
    } else {
      newFavorites.add(productId);
      favoriteIds.value = newFavorites;
      await supabase.from('favorites').insert({'user_id': userId, 'product_id': productId});
    }
  }
}