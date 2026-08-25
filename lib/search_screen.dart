import 'package:flutter/material.dart';
import 'services/app_service.dart';
import '/product_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() =>
      _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCtrl =
  TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';
  final List<String> _recentSearches = [];

  final List<String> _trending = [
    'Burger', 'Pizza', 'Biryani', 'Pasta',
    'Sushi', 'Coffee', 'Fries', 'Dessert',
  ];

  final List<String> _filters = [
    'All', 'Burger', 'Pizza', 'Drink',
    'Dessert', 'Fries', 'Other',
  ];

  List<ProductModel> get _results {
    if (_query.isEmpty) return [];
    List<ProductModel> filtered = globalProducts
        .where((p) =>
    p.name.toLowerCase().contains(
        _query.toLowerCase()) ||
        p.description.toLowerCase().contains(
            _query.toLowerCase()) ||
        p.category.toLowerCase().contains(
            _query.toLowerCase()))
        .toList();

    if (_selectedFilter != 'All') {
      filtered = filtered
          .where((p) => p.category == _selectedFilter)
          .toList();
    }
    return filtered;
  }

  void _search(String val) {
    setState(() => _query = val.trim());
  }

  void _submit(String val) {
    String q = val.trim();
    if (q.isEmpty) return;
    setState(() {
      _query = q;
      if (!_recentSearches.contains(q)) {
        _recentSearches.insert(0, q);
        if (_recentSearches.length > 6) {
          _recentSearches.removeLast();
        }
      }
    });
  }

  void _showProductDetail(ProductModel product) {
    String? selectedSize =
    product.sizes.isNotEmpty ? product.sizes[0] : null;
    String? selectedFlavor =
    product.flavors.isNotEmpty ? product.flavors[0] : null;
    int qty = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setS) {
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24, right: 24, top: 24,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.fastfood, size: 70, color: Colors.orange),
                          if (product.isSpicy)
                            const Text('🌶️ Spicy', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: Text(product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(product.category, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.delivery_dining, color: Colors.orange, size: 15),
                        const SizedBox(width: 4),
                        Text('${product.deliveryMinutes} min delivery', style: const TextStyle(color: Colors.orange, fontSize: 12)),
                      ],
                    ),
                    if (product.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(product.description, style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.5)),
                    ],
                    const SizedBox(height: 14),
                    if (product.sizes.isNotEmpty) ...[
                      const Text('Size', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: product.sizes.map((s) {
                          bool isSel = selectedSize == s;
                          return GestureDetector(
                            onTap: () => setS(() => selectedSize = s),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSel ? Colors.orange : Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                                border: isSel ? null : Border.all(color: Colors.grey[300]!),
                              ),
                              child: Text(s, style: TextStyle(color: isSel ? Colors.white : Colors.black87, fontWeight: FontWeight.w500)),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (product.flavors.isNotEmpty) ...[
                      const Text('Flavor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: product.flavors.map((f) {
                          bool isSel = selectedFlavor == f;
                          return GestureDetector(
                            onTap: () => setS(() => selectedFlavor = f),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSel ? Colors.orange : Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                                border: isSel ? null : Border.all(color: Colors.grey[300]!),
                              ),
                              child: Text(f, style: TextStyle(color: isSel ? Colors.white : Colors.black87, fontWeight: FontWeight.w500)),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Text('Rs ${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange)),
                        const Spacer(),
                        GestureDetector(
                          onTap: () { if (qty > 1) setS(() => qty--); },
                          child: Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.remove, size: 18)),
                        ),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                        GestureDetector(
                          onTap: () => setS(() => qty++),
                          child: Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add, size: 18, color: Colors.white)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          String key = '${product.name}_${selectedSize ?? ''}_${selectedFlavor ?? ''}';
                          bool exists = false;
                          for (var item in globalCart) {
                            if (item['key'] == key) {
                              item['quantity'] += qty;
                              exists = true;
                              break;
                            }
                          }
                          if (!exists) {
                            globalCart.add({
                              'key': key, 'name': product.name,
                              'price': product.price, 'quantity': qty,
                              'size': selectedSize ?? '', 'flavor': selectedFlavor ?? '',
                              'isSpicy': product.isSpicy, 'category': product.category,
                              'deliveryMinutes': product.deliveryMinutes,
                            });
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} cart mein add ho gaya!'), backgroundColor: Colors.green));
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        child: Text('Add to Cart — Rs ${(product.price * qty).toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: globalDarkMode
          ? Colors.grey[900]
          : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: globalDarkMode
            ? Colors.grey[850]
            : Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: globalDarkMode
                ? Colors.grey[800]
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _query.isNotEmpty
                  ? Colors.orange
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _search,
            onSubmitted: _submit,
            style: TextStyle(
              color: globalDarkMode
                  ? Colors.white
                  : Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: 'Kya khana chahte ho?',
              hintStyle:
              const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search,
                  color: Colors.grey),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close,
                    color: Colors.grey),
              )
                  : null,
              border: InputBorder.none,
              contentPadding:
              const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        children: [

          // Filter chips
          if (_query.isNotEmpty)
            Container(
              color: globalDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((f) {
                    bool isSel = _selectedFilter == f;
                    return GestureDetector(
                      onTap: () => setState(
                              () => _selectedFilter = f),
                      child: Container(
                        margin:
                        const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSel
                              ? Colors.orange
                              : globalDarkMode
                              ? Colors.grey[700]
                              : Colors.grey[100],
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            color: isSel
                                ? Colors.white
                                : Colors.grey,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          Expanded(
            child: _query.isEmpty
                ? _buildHomeView()
                : _results.isEmpty
                ? _buildNoResults()
                : _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Searches',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: globalDarkMode
                            ? Colors.white
                            : Colors.black87)),
                GestureDetector(
                  onTap: () => setState(
                          () => _recentSearches.clear()),
                  child: const Text('Clear',
                      style: TextStyle(
                          color: Colors.orange,
                          fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches.map((s) {
                return GestureDetector(
                  onTap: () {
                    _searchCtrl.text = s;
                    _submit(s);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: globalDarkMode
                          ? Colors.grey[800]
                          : Colors.white,
                      borderRadius:
                      BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.grey[300]!),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(s,
                            style: TextStyle(
                                fontSize: 13,
                                color: globalDarkMode
                                    ? Colors.white
                                    : Colors.black87)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],

          Row(
            children: [
              const Icon(Icons.trending_up,
                  color: Colors.orange, size: 18),
              const SizedBox(width: 6),
              Text(
                'Trending',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: globalDarkMode
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _trending.map((t) {
              return GestureDetector(
                onTap: () {
                  _searchCtrl.text = t;
                  _submit(t);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.orange[200]!),
                  ),
                  child: Text(t,
                      style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // All products
          if (globalProducts.isNotEmpty) ...[
            Text(
              'All Items',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: globalDarkMode
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            ...globalProducts
                .map((p) => _productCard(p))
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${_results.length} results for "$_query"',
              style: const TextStyle(
                  color: Colors.grey, fontSize: 13),
            ),
          );
        }
        return _productCard(_results[index - 1]);
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off,
              size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('"$_query" nahi mila',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: globalDarkMode
                      ? Colors.white
                      : Colors.black87)),
          const SizedBox(height: 8),
          const Text('Kuch aur try karo',
              style: TextStyle(
                  color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            children: _trending.take(4).map((t) {
              return GestureDetector(
                onTap: () {
                  _searchCtrl.text = t;
                  _submit(t);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    border:
                    Border.all(color: Colors.orange),
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                  child: Text(t,
                      style: const TextStyle(
                          color: Colors.orange)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _productCard(ProductModel p) {
    return GestureDetector(
      onTap: () => _showProductDetail(p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: globalDarkMode
              ? Colors.grey[850]
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.fastfood,
                        color: Colors.orange, size: 32),
                  ),
                  if (p.isSpicy)
                    const Positioned(
                      top: 4,
                      right: 4,
                      child: Text('🌶️',
                          style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: globalDarkMode
                              ? Colors.white
                              : Colors.black87)),
                  if (p.description.isNotEmpty)
                    Text(p.description,
                        style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange
                              .withValues(alpha: 0.1),
                          borderRadius:
                          BorderRadius.circular(6),
                        ),
                        child: Text(p.category,
                            style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 11)),
                      ),
                      const Spacer(),
                      Text('Rs ${p.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add,
                  color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}