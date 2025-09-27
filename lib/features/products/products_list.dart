import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecommerce/features/products/product_detail.dart';
import 'package:ecommerce/features/account/account.dart';
import 'package:ecommerce/utils/colors.dart';

class ProductScreen extends StatefulWidget {
  final List products;
  const ProductScreen({Key? key, required this.products}) : super(key: key);

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Map<String, dynamic>> _sortedProducts = [];
  String? _currentSortType;
  String _searchText = '';

  int _itemsToShow = 10; // Pagination: initial items

  /// 🔹 Store full product data for favorites
  Map<String, Map<String, dynamic>> favoriteMap = {};

  @override
  void initState() {
    super.initState();
    _sortedProducts = List<Map<String, dynamic>>.from(widget.products);
    _loadFavorites();
  }

  void handleSort(String sortType) {
    setState(() {
      _currentSortType = sortType;
      _itemsToShow = 10; // Reset items on sort
    });
  }

  void _loadMore() {
    setState(() {
      _itemsToShow += 10;
    });
  }

  /// 🔹 Load favorites from local storage
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favJsonList = prefs.getStringList('favoriteProducts') ?? [];

    setState(() {
      favoriteMap = {
        for (var jsonStr in favJsonList)
          jsonDecode(jsonStr)['id'].toString(): Map<String, dynamic>.from(
            jsonDecode(jsonStr),
          ),
      };
    });
  }

  /// 🔹 Toggle add/remove favorite and save to local storage
  Future<void> _toggleFavorite(Map<String, dynamic> product) async {
    final prefs = await SharedPreferences.getInstance();
    final favJsonList = prefs.getStringList('favoriteProducts') ?? [];
    final updatedList = List<String>.from(favJsonList);

    final productId = product['id'].toString();

    setState(() {
      if (favoriteMap.containsKey(productId)) {
        // remove product
        updatedList.removeWhere((jsonStr) {
          try {
            final map = jsonDecode(jsonStr);
            return map['id'].toString() == productId;
          } catch (_) {
            return false;
          }
        });
        favoriteMap.remove(productId);
      } else {
        // add full product
        updatedList.add(jsonEncode(product));
        favoriteMap[productId] = product;
      }
    });

    await prefs.setStringList('favoriteProducts', updatedList);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/home_bg.png"),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "User Name",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF222326),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AccountScreen(),
                              ),
                            );
                          },
                          child: const CircleAvatar(
                            radius: 20,
                            backgroundImage: AssetImage(
                              'assets/images/avatar.png',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        hintText: 'Search',
                        suffixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchText = value.trim().toLowerCase();
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(child: _buildProductList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductList() {
    List<Map<String, dynamic>> displayList = List.from(_sortedProducts);

    // Sorting
    if (_currentSortType != null) {
      displayList.sort((a, b) {
        switch (_currentSortType) {
          case 'product_asc':
            return (a['id'] ?? 0).compareTo(b['id'] ?? 0);
          case 'product_desc':
            return (b['id'] ?? 0).compareTo(a['id'] ?? 0);
          case 'seller':
            return (a['user']['name'] ?? '').compareTo(b['user']['name'] ?? '');
          default:
            return 0;
        }
      });
    }

    // Search
    if (_searchText.isNotEmpty) {
      displayList =
          displayList.where((product) {
            final title = (product['title'] ?? '').toLowerCase();
            final userName = (product['user']?['name'] ?? '').toLowerCase();
            return title.contains(_searchText) ||
                userName.contains(_searchText);
          }).toList();
    }

    // Pagination
    final paginatedList = displayList.take(_itemsToShow).toList();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Product Lists',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: AppColor.primaryTextColor,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder:
                        (context) => SortOptionsSheet(
                          currentSortType: _currentSortType,
                          onSortSelected: handleSort,
                        ),
                  );
                },
                icon: const Icon(Icons.sort, color: Colors.black),
                label: const Text(
                  'Sort',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Expanded(
            child:
                paginatedList.isNotEmpty
                    ? ListView.builder(
                      itemCount: paginatedList.length + 1,
                      padding: const EdgeInsets.only(bottom: 10),
                      itemBuilder: (context, index) {
                        if (index < paginatedList.length) {
                          return _buildProductCard(paginatedList[index]);
                        } else if (_itemsToShow < displayList.length) {
                          return Center(
                            child: TextButton(
                              onPressed: _loadMore,
                              child: const Text('Load More'),
                            ),
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      },
                    )
                    : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/mail_box.png',
                            height: 130,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No Products Found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColor.primaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> post) {
    final productId = post['id'].toString();
    final isFavorite = favoriteMap.containsKey(productId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(product: post),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 140,
                width: double.infinity,
                color: Colors.grey[300],
                alignment: Alignment.center,
                child: Text(
                  'Product $productId',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              post['title'] ?? 'No Title',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C33D2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              post['body'] ?? 'No Content',
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            if (post['user'] != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        post['user']['name'] ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () => _toggleFavorite(post),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class SortOptionsSheet extends StatelessWidget {
  final String? currentSortType;
  final Function(String sortType) onSortSelected;

  const SortOptionsSheet({
    Key? key,
    required this.onSortSelected,
    this.currentSortType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        _buildTile(context, 'Sort by Seller Name', 'seller'),
        _buildTile(context, 'Sort by Product ID: ASC', 'product_asc'),
        _buildTile(context, 'Sort by Product ID: DESC', 'product_desc'),
      ],
    );
  }

  ListTile _buildTile(BuildContext context, String title, String type) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontWeight:
              currentSortType == type ? FontWeight.bold : FontWeight.normal,
          color: currentSortType == type ? Colors.blue : null,
        ),
      ),
      onTap: () {
        onSortSelected(type);
        Navigator.pop(context);
      },
    );
  }
}
