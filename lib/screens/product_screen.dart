import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as httpclient;
import '../models/product/products.dart';
import 'product_detail_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  // Free, no-auth product API: https://github.com/Kolzsticks/Free-Ecommerce-Products-Api
  static const String _apiUrl =
      "https://kolzsticks.github.io/Free-Ecommerce-Products-Api/main/products.json";
  static const String _baseCategory = "Electronics & Gadgets";

  List<Products> _allProducts = []; // cached Electronics & Gadgets items
  List<Products> productList = [];
  bool isLoading = false;

  // ── Search ──
  String _searchKeyword = "";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // ── Category filter (mapped to closest subCategories in the API) ──
  static const List<Map<String, String>> _categories = [
    {"label": "All", "value": ""},
    {"label": "STEM", "value": "Tablets"},
    {"label": "IoT", "value": "Wearables"},
    {"label": "Hacking Tools", "value": "Computers"},
  ];
  String _selectedCategory = "";

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Map a raw API item to our Products model ──
  Products _mapToProduct(Map<String, dynamic> json) {
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final priceCents = (json['priceCents'] as num?) ?? 0;
    final image = json['image'] as String? ?? "";
    return Products(
      id: int.tryParse("${json['id']}"),
      title: json['name'],
      description: json['description'],
      category: json['subCategory'] ?? json['category'],
      price: priceCents / 100,
      discountPercentage: 0,
      rating: (ratingMap?['stars'] as num?) ?? 0,
      stock: 1,
      tags: (json['keywords'] as List?)?.cast<String>() ?? [],
      thumbnail: image,
      images: [image],
    );
  }

  // ── FETCH (once) then apply local filters ──
  Future<void> _fetchProducts() async {
    setState(() => isLoading = true);
    try {
      final response = await httpclient.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allProducts = data
            .where((item) => item['category'] == _baseCategory)
            .map((item) => _mapToProduct(item as Map<String, dynamic>))
            .toList();
        _applyFilters();
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ── Apply category + search filters over the cached product list ──
  void _applyFilters() {
    final keyword = _searchKeyword.toLowerCase();
    setState(() {
      productList = _allProducts.where((p) {
        final matchesCategory =
            _selectedCategory.isEmpty || p.category == _selectedCategory;
        final matchesSearch = keyword.isEmpty ||
            (p.title ?? "").toLowerCase().contains(keyword) ||
            (p.description ?? "").toLowerCase().contains(keyword);
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  void _onCategorySelected(String category) {
    if (category == _selectedCategory) return;
    _selectedCategory = category;
    _applyFilters();
  }

  void _onSearchChanged(String value) {
    _searchKeyword = value;
    _isSearching = value.isNotEmpty;
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: const Text("STEM • IoT • Hacking Tools",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Search products...",
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search, color: Colors.blue.shade900),
                suffixIcon: _searchKeyword.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged("");
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Category Filter ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: _categories.map((cat) {
                final bool selected = _selectedCategory == cat["value"];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat["label"]!),
                    selected: selected,
                    onSelected: (_) => _onCategorySelected(cat["value"]!),
                    selectedColor: Colors.blue.shade900,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.blue.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                    backgroundColor: Colors.blue.shade50,
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Info Bar ──
          if (!isLoading)
            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.white,
              child: Text(
                _isSearching
                    ? "Found ${productList.length} results for \"$_searchKeyword\""
                    : "Showing ${productList.length} products",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),

          // ── Product List ──
          Expanded(
            child: isLoading
                ? Center(
                child: CupertinoActivityIndicator(color: Colors.blue.shade900))
                : productList.isEmpty
                ? const Center(
                child: Text("No products found",
                    style: TextStyle(color: Colors.grey)))
                : RefreshIndicator(
              color: Colors.white,
              backgroundColor: Colors.blue.shade900,
              onRefresh: _fetchProducts,
              child: ListView.builder(
                padding:
                const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: productList.length,
                itemBuilder: (context, index) =>
                    _buildProductCard(productList[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Product Card ──
  Widget _buildProductCard(Products product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                width: double.infinity,
                height: 220,
                child: Image.network(
                  product.thumbnail ?? "",
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                      child: Icon(Icons.image_not_supported, size: 40)),
                ),
              ),
            ),

            // ── Content ──
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title ?? "No Title",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        "\$${product.price}",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue.shade900,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "-${product.discountPercentage}%",
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 2),
                      Text(
                        "${product.rating}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description ?? "",
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
