import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item_model.dart';
import '../services/favorites_service.dart';
import '../services/database_service.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Item item;
  const ItemDetailsScreen({super.key, required this.item});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  final DatabaseService _dbService = DatabaseService();
  bool _isOrdering = false;

  // --- ORDER CONFIRMATION DIALOG ---
  Future<void> _confirmAndPlaceOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Order'),
        content: Text('Place an order for 1x ${widget.item.name} at ₱${widget.item.price.toStringAsFixed(2)}?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: const Text('Cancel', style: TextStyle(color: Colors.grey))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isOrdering = true);
    try {
      await _dbService.placeOrder(widget.item.id, widget.item.price);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Successfully ordered ${widget.item.name}!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isOrdering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final isGuest = user == null;

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ValueListenableBuilder<Set<String>>(
              valueListenable: _favoritesService.favoriteIds,
              builder: (context, favorites, child) {
                final isFav = favorites.contains(widget.item.id);
                return CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.3),
                  child: IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : Colors.white),
                    onPressed: () => _favoritesService.toggleFavorite(widget.item.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      
      // --- ORDER BUTTON FOOTER ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isGuest ? Colors.grey[300] : Colors.green,
              foregroundColor: isGuest ? Colors.grey[600] : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: isGuest ? 0 : 2,
            ),
            onPressed: isGuest || _isOrdering ? null : _confirmAndPlaceOrder,
            child: _isOrdering 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(
                    isGuest ? 'Login to place orders' : 'Order Now - ₱${widget.item.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HERO IMAGE ---
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              clipBehavior: Clip.antiAlias,
              child: CachedNetworkImage(
                imageUrl: widget.item.imageUrl, fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: Colors.grey[200]),
                errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.grey)),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- TITLE & PRICE ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.name, 
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 1.2)
                        )
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          '₱${widget.item.price.toStringAsFixed(2)}', 
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.green)
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // --- PRODUCT INFO CARD ---
                  const Text('Product Info', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0, color: Colors.grey[100],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.category_outlined, 'Category', widget.item.description.replaceAll('Category: ', '')),
                          const Divider(height: 24),
                          _buildInfoRow(Icons.scale_outlined, 'Sold by', widget.item.unit),
                          const Divider(height: 24),
                          _buildInfoRow(Icons.storefront_outlined, 'Market Source', widget.item.marketName),
                          const Divider(height: 24),
                          _buildInfoRow(
                            Icons.calendar_today_outlined, 'Last Updated', 
                            widget.item.reportDate != null ? '${widget.item.reportDate!.month}/${widget.item.reportDate!.day}/${widget.item.reportDate!.year}' : 'Unknown'
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- PRICE HISTORY ---
                  const Text('Price History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _dbService.fetchPriceHistory(widget.item.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.green));
                      final history = snapshot.data;
                      if (history == null || history.isEmpty) return const Text('No history available.', style: TextStyle(color: Colors.grey));

                      return ListView.builder(
                        padding: EdgeInsets.zero, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                        itemCount: history.length,
                        itemBuilder: (context, index) {
                          final record = history[index];
                          final price = (record['price'] as num).toDouble();
                          final date = DateTime.parse(record['report_date'].toString());
                          
                          Widget trendIcon = const SizedBox(width: 24); 
                          if (index < history.length - 1) {
                            final olderPrice = (history[index + 1]['price'] as num).toDouble();
                            if (price > olderPrice) {
                              trendIcon = const Icon(Icons.arrow_upward, color: Colors.red, size: 18);
                            } else if (price < olderPrice) {
                              trendIcon = const Icon(Icons.arrow_downward, color: Colors.green, size: 18);
                            } else {
                              trendIcon = const Icon(Icons.remove, color: Colors.grey, size: 18);
                            }
                          }

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)), child: trendIcon),
                            title: Text('₱${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${date.month}/${date.day}/${date.year} - ${record['markets']['name']}'),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- FIXED HELPER METHOD ---
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start, // Aligns icon with text if it wraps to 2 lines
      children: [
        Icon(icon, color: Colors.green, size: 24), 
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)), 
        
        const SizedBox(width: 16), // Replaces the Spacer() to guarantee a gap
        
        // Wrap the value in Expanded so it respects screen bounds
        Expanded(
          child: Text(
            value, 
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.right, // Pushes the text to the right side
            maxLines: 2, // Allows long market names to wrap to a second line
            overflow: TextOverflow.ellipsis, // Adds '...' if it somehow exceeds 2 lines
          ),
        ),
      ],
    );
  }
}