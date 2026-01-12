import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/product_card.dart';
import '../home/product_detail_screen.dart';
import '../cart/cart_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _searchQuery = "";
  RangeValues _priceRange = const RangeValues(0, 2000000);
  String _sortOption = "terbaru";
  String? _selectedCategory;

  List<Product> _filterProducts(List<Product> allProducts) {
    return allProducts.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesPrice = p.price >= _priceRange.start && p.price <= _priceRange.end;
      final matchesCategory = _selectedCategory == null || p.category == _selectedCategory;
      return matchesSearch && matchesPrice && matchesCategory;
    }).toList()
      ..sort((a, b) {
        if (_sortOption == 'termurah') return a.price.compareTo(b.price);
        if (_sortOption == 'termahal') return b.price.compareTo(a.price);
        return b.id.compareTo(a.id);
      });
  }

  void _showFilterModal(List<String> categories) {
    showModalBottomSheet(context: context, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setModalState) {
            return Container(padding: const EdgeInsets.all(20), height: 550,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("Filter & Urutkan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  const Text("Urutkan Berdasarkan"),
                  Wrap(spacing: 10, children: [
                      ChoiceChip(label: const Text("Terbaru"), selected: _sortOption == 'terbaru', onSelected: (v) => setModalState(() => _sortOption = 'terbaru')),
                      ChoiceChip(label: const Text("Termurah"), selected: _sortOption == 'termurah', onSelected: (v) => setModalState(() => _sortOption = 'termurah')),
                      ChoiceChip(label: const Text("Termahal"), selected: _sortOption == 'termahal', onSelected: (v) => setModalState(() => _sortOption = 'termahal')),
                  ]),
                  const SizedBox(height: 20),
                  const Text("Kategori"),
                  DropdownButton<String>(isExpanded: true, value: _selectedCategory, items: [
                      const DropdownMenuItem(value: null, child: Text("Semua Kategori")),
                      ...categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    ],
                    onChanged: (val) => setModalState(() => _selectedCategory = val),
                  ),
                  const SizedBox(height: 20),
                  const Text("Rentang Harga"),
                  RangeSlider(values: _priceRange, min: 0, max: 2000000, divisions: 20, labels: RangeLabels("Rp ${_priceRange.start.toInt()}", "Rp ${_priceRange.end.toInt()}"),
                    activeColor: AppColors.primary, onChanged: (val) => setModalState(() => _priceRange = val),
                  ),
                  const Spacer(),
                  SizedBox(width: double.infinity,
                    child: ElevatedButton(onPressed: () { setState(() {}); Navigator.pop(context); },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 15)),
                      child: const Text("TERAPKAN", style: TextStyle(color: Colors.white)),
                    ),
                  )
              ]),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final allProducts = Provider.of<ProductProvider>(context).products;
    final filteredList = _filterProducts(allProducts);
    final categories = allProducts.map((e) => e.category).toSet().toList();

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
        title: Container(height: 40, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
          child: TextField(onChanged: (val) => setState(() => _searchQuery = val),
            decoration: const InputDecoration(hintText: "Cari produk...", border: InputBorder.none, prefixIcon: Icon(Icons.search, color: Colors.grey)),
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list, color: Colors.black), onPressed: () => _showFilterModal(categories)),
          IconButton(icon: const Icon(Icons.shopping_cart, color: AppColors.primary), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))),
        ],
      ),
      body: filteredList.isEmpty ? const Center(child: Text("Produk tidak ditemukan")) : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7, crossAxisSpacing: 16, mainAxisSpacing: 16),
            itemCount: filteredList.length,
            itemBuilder: (ctx, i) => ProductCard(product: filteredList[i], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: filteredList[i])))),
          ),
    );
  }
}