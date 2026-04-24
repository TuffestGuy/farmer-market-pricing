import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item_model.dart';

class DatabaseService {
  final supabase = Supabase.instance.client;

  // 1. Fetch the master list of products
  Future<List<Item>> fetchMarketItems() async {
    try {
      final List<dynamic> response = await supabase.from('daily_market_prices').select();
      return response.map((data) => Item.fromJson(data)).toList();
    } catch (e) {
      print('Error fetching items: $e');
      throw Exception('Failed to load market items');
    }
  }

  // 2. Fetch price history for Details Screen
  Future<List<Map<String, dynamic>>> fetchPriceHistory(String productId) async {
    try {
      return await supabase
          .from('price_reports')
          .select('price, report_date, markets(name)')
          .eq('product_id', productId)
          .order('report_date', ascending: false)
          .limit(10);
    } catch (e) {
      print('Error fetching history: $e');
      return [];
    }
  }

  // 3. Fetch user order stats for Account Screen
  Future<Map<String, dynamic>> fetchUserStats(String userId) async {
    try {
      final response = await supabase.from('orders').select('total_amount').eq('user_id', userId);
      int orderCount = response.length;
      double totalSpent = 0.0;
      for (var order in response) {
        totalSpent += (order['total_amount'] as num).toDouble();
      }
      return {
        'orders': orderCount.toString(),
        'spent': '₱${totalSpent.toStringAsFixed(0)}',
      };
    } catch (e) {
      print('Error fetching order stats: $e');
      return {'orders': '0', 'spent': '₱0'};
    }
  }

  // 4. NEW: Place an order
  Future<void> placeOrder(String productId, double price, {int quantity = 1}) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    try {
      await supabase.from('orders').insert({
        'user_id': user.id,
        'product_id': productId,
        'price_at_order': price,
        'quantity': quantity,
      });
    } catch (e) {
      print('Error placing order: $e');
      throw Exception('Failed to place order. Please try again.');
    }
  }
}