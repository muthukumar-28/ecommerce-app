import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecommerce/features/products/product_detail.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Map<String, dynamic>> favoriteProducts = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  /// Load all favorite products from local storage
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favJsonList = prefs.getStringList('favoriteProducts') ?? [];
    setState(() {
      favoriteProducts =
          favJsonList
              .map((jsonStr) {
                try {
                  final map = jsonDecode(jsonStr);
                  if (map is Map<String, dynamic>) return map;
                } catch (_) {}
                return <String, dynamic>{};
              })
              .where((map) => map.isNotEmpty)
              .toList();
    });
  }

  /// Remove a product from favorites
  Future<void> _removeFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final favJsonList = prefs.getStringList('favoriteProducts') ?? [];

    final updatedList =
        favJsonList.where((jsonStr) {
          try {
            final map = jsonDecode(jsonStr);
            return map is Map && map['id'] != id;
          } catch (_) {
            return true;
          }
        }).toList();

    await prefs.setStringList('favoriteProducts', updatedList);
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Products')),
      body:
          favoriteProducts.isEmpty
              ? const Center(child: Text('No favorite products found.'))
              : ListView.builder(
                itemCount: favoriteProducts.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final product = favoriteProducts[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(product: product),
                        ),
                      ).then((_) => _loadFavorites());
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image placeholder
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 140,
                                width: double.infinity,
                                color: Colors.grey[300],
                                alignment: Alignment.center,
                                child: Text(
                                  'Product ${product['id'] ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Title
                            Text(
                              product['title'] ?? 'No Title',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C33D2),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Body
                            Text(
                              product['body'] ?? 'No Content',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // User info + Favorite icon
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (product['user'] != null)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        product['user']['name'] ?? 'Unknown',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    _removeFavorite(product['id'].toString());
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
