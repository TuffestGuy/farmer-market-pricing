import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/favorites_service.dart';
import '../services/database_service.dart'; // Make sure this is imported!
import '../models/item_model.dart';
import 'login_screen.dart';

class AccountScreen extends StatelessWidget {
  final List<Item> allMarketItems;

  AccountScreen({super.key, required this.allMarketItems});

  final AuthService _authService = AuthService();
  final FavoritesService _favoritesService = FavoritesService();
  final DatabaseService _dbService = DatabaseService(); // Added DatabaseService

  // --- LOGOUT CONFIRMATION DIALOG ---
  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out of your account?'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent, 
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.of(context).pop(); 
                await _authService.logout();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  // --- HELPER: GET USER INITIALS ---
  String _getInitials(String name) {
    if (name.isEmpty || name == 'Guest') return '?';
    List<String> nameParts = name.trim().split(' ');
    if (nameParts.length > 1) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    }
    return nameParts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // 1. 👤 DYNAMIC USER PROFILE DATA
    final user = Supabase.instance.client.auth.currentUser;
    final isGuest = user == null;
    
    // Safely extract metadata, falling back gracefully
    final email = user?.email ?? 'Browsing as Guest';
    final displayName = user?.userMetadata?['name'] as String? ?? (isGuest ? 'Guest' : 'Market User');
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?; 
    final initials = _getInitials(displayName);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 2. DYNAMIC GREEN HEADER ---
            Container(
              color: const Color(0xFF22B14C),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
                  child: Column(
                    children: [
                      // Dynamic Avatar (Image vs Initials)
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white,
                        backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl == null 
                            ? Text(initials, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF22B14C)))
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        displayName,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
                      ),
                      const SizedBox(height: 16),
                      if (!isGuest) // Hide edit profile if they are a guest
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          ),
                          onPressed: () {}, // Future: Edit Profile
                          child: const Text('Edit Profile'),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // --- 3. 📊 DYNAMIC STATS ROW (Orders, Favorites, Spent) ---
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: FutureBuilder<Map<String, dynamic>>(
                // If guest, return zeros. If logged in, fetch from database!
                future: isGuest ? Future.value({'orders': '0', 'spent': '₱0'}) : _dbService.fetchUserStats(user.id),
                builder: (context, snapshot) {
                  // Default to '0' while waiting for database
                  final orders = snapshot.data?['orders'] ?? '0';
                  final spent = snapshot.data?['spent'] ?? '₱0';

                  return IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // DYNAMIC ORDERS
                        _buildStatColumn(orders, 'Orders'),
                        const VerticalDivider(thickness: 1, color: Colors.black12),
                        
                        // REACTIVE FAVORITES
                        ValueListenableBuilder<Set<String>>(
                          valueListenable: _favoritesService.favoriteIds,
                          builder: (context, favorites, child) {
                            return _buildStatColumn(favorites.length.toString(), 'Favorites');
                          },
                        ),
                        
                        const VerticalDivider(thickness: 1, color: Colors.black12),
                        
                        // DYNAMIC TOTAL SPENT
                        _buildStatColumn(spent, 'Spent'),
                      ],
                    ),
                  );
                }
              ),
            ),
            const SizedBox(height: 8),

            // --- MENU SECTIONS (Static layout for now) ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isGuest) ...[
                    _buildSectionTitle('Account'),
                    Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                      child: Column(
                        children: [
                          _buildMenuTile(Icons.person_outline, Colors.green, 'Personal Information', 'Name, phone, address', () {}),
                          const Divider(height: 1, indent: 60),
                          _buildMenuTile(Icons.shield_outlined, Colors.orange, 'Security', 'Password, 2FA', () {}),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // --- 4. ❤️ DYNAMIC FAVORITES SECTION ---
                  const Text('My Favorites', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // REACTIVE: Rebuilds horizontal list when favorites change
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: _favoritesService.favoriteIds,
                    builder: (context, favoriteIds, child) {
                      final myFavorites = allMarketItems.where((item) => favoriteIds.contains(item.id)).toList();

                      // POLISHED EMPTY STATE
                      if (myFavorites.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200)
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.favorite_border, size: 48, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text('No favorites yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                              const SizedBox(height: 4),
                              Text('Items you heart will appear here.', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                            ],
                          ),
                        );
                      }

                      // POPULATED HORIZONTAL LIST
                      return SizedBox(
                        height: 180, 
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: myFavorites.length,
                          itemBuilder: (context, index) {
                            return _buildHorizontalFavoriteCard(context, myFavorites[index]);
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // --- LOGOUT BUTTON ---
                  OutlinedButton.icon(
                    icon: Icon(isGuest ? Icons.login : Icons.logout, color: Colors.red),
                    label: Text(isGuest ? 'Log In / Sign Up' : 'Logout', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.red,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.red, width: 1),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _showLogoutDialog(context),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF22B14C))),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildMenuTile(IconData icon, Color iconColor, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildHorizontalFavoriteCard(BuildContext context, Item item) {
    return Container(
      width: 140, 
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('₱${item.price.toStringAsFixed(2)}', style: const TextStyle(color: const Color(0xFF22B14C), fontWeight: FontWeight.w800, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: () => _favoritesService.toggleFavorite(item.id),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.9),
                radius: 14,
                child: const Icon(Icons.favorite, color: Colors.red, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}