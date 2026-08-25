import 'dart:io';
import 'package:flutter/material.dart';
import 'services/app_service.dart';
import 'product_model.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: globalDarkMode
          ? Colors.grey[900]
          : Colors.grey[100],
      body: _currentIndex == 0
          ? _HomeTab(
        onRefresh: () => setState(() {}),
        onSearchTap: () => _goToTab(1),
      )
          : _currentIndex == 1
          ? const SearchScreen()
          : _currentIndex == 2
          ? const CartScreen()
          : _currentIndex == 3
          ? const OrdersScreen()
          : const ProfileScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        backgroundColor: globalDarkMode
            ? Colors.grey[850]
            : Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: _goToTab,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (globalCart.isNotEmpty)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${globalCart.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            activeIcon: const Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ── Home Tab ──────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  final VoidCallback onRefresh;
  final VoidCallback onSearchTap;

  const _HomeTab({
    required this.onRefresh,
    required this.onSearchTap,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All', 'Burger', 'Pizza', 'Drink',
    'Dessert', 'Fries', 'Sushi', 'Biryani', 'Other',
  ];

  List<ProductModel> get _filtered {
    if (_selectedCategory == 'All') return globalProducts;
    return globalProducts
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  Widget productImageWidget(ProductModel product,
      {double size = 50, bool rounded = false}) {
    if (product.imagePath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(rounded ? 50 : 12),
        child: Image.file(
          File(product.imagePath),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Icon(Icons.fastfood, color: Colors.orange, size: size * 0.6);
  }

  void _showProductDetail(ProductModel product) {
    String? selectedSize = product.sizePrices.isNotEmpty
        ? product.sizePrices.keys.first
        : null;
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
            bool isFav = globalFavorites
                .any((f) => f.name == product.name);
            double currentPrice =
            product.priceForSize(selectedSize);

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Product Image
                    Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: product.imagePath.isNotEmpty
                                ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                File(product.imagePath),
                                width: double.infinity,
                                height: 180,
                                fit: BoxFit.cover,
                              ),
                            )
                                : const Icon(Icons.fastfood,
                                size: 80, color: Colors.orange),
                          ),
                          if (product.isSpicy)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.red[200]!),
                                ),
                                child: const Row(
                                  children: [
                                    Text('🌶️', style: TextStyle(fontSize: 12)),
                                    SizedBox(width: 4),
                                    Text('Spicy',
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          // Favorite button
                          Positioned(
                            top: 12,
                            left: 12,
                            child: GestureDetector(
                              onTap: () {
                                setS(() {
                                  if (isFav) {
                                    globalFavorites.removeWhere(
                                            (f) => f.name == product.name);
                                  } else {
                                    globalFavorites.add(product);
                                  }
                                });
                                setState(() {});
                              },
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: isFav ? Colors.red : Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Name + Category
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(product.category,
                              style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(Icons.delivery_dining,
                            color: Colors.orange, size: 15),
                        const SizedBox(width: 4),
                        Text(
                          'Estimated delivery: ${product.deliveryMinutes} minutes',
                          style: const TextStyle(
                              color: Colors.orange, fontSize: 12),
                        ),
                      ],
                    ),

                    if (product.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(product.description,
                          style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              height: 1.5)),
                    ],

                    const SizedBox(height: 16),

                    // Size Selection with individual prices
                    if (product.sizePrices.isNotEmpty) ...[
                      const Text(
                        'Select Size',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: product.sizePrices.entries.map((entry) {
                          bool isSel = selectedSize == entry.key;
                          return GestureDetector(
                            onTap: () => setS(() => selectedSize = entry.key),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? Colors.orange : Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                                border: isSel
                                    ? null
                                    : Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      color: isSel
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    'PKR ${entry.value.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: isSel
                                          ? Colors.white70
                                          : Colors.orange,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Flavor Selection
                    if (product.flavors.isNotEmpty) ...[
                      const Text(
                        'Select Flavor',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: product.flavors.map((flavor) {
                          bool isSel = selectedFlavor == flavor;
                          return GestureDetector(
                            onTap: () => setS(() => selectedFlavor = flavor),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? Colors.orange : Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                                border: isSel
                                    ? null
                                    : Border.all(color: Colors.grey[300]!),
                              ),
                              child: Text(
                                flavor,
                                style: TextStyle(
                                  color: isSel ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Price + Quantity
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PKR ${currentPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            if (selectedSize != null)
                              Text(
                                '$selectedSize size',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                          ],
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            if (qty > 1) setS(() => qty--);
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.remove, size: 18),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('$qty',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                        GestureDetector(
                          onTap: () => setS(() => qty++),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.add,
                                size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Add to Cart button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          String key =
                              '${product.name}_${selectedSize ?? ''}_${selectedFlavor ?? ''}';
                          double itemPrice =
                          product.priceForSize(selectedSize);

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
                              'key': key,
                              'name': product.name,
                              'price': itemPrice,
                              'quantity': qty,
                              'size': selectedSize ?? '',
                              'flavor': selectedFlavor ?? '',
                              'isSpicy': product.isSpicy,
                              'category': product.category,
                              'deliveryMinutes': product.deliveryMinutes,
                            });
                          }

                          Navigator.pop(context);
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Add to Cart  —  PKR ${(currentPrice * qty).toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  color: globalDarkMode ? Colors.grey[850] : Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: Colors.orange,
                            backgroundImage: globalUserImagePath.isNotEmpty
                                ? FileImage(File(globalUserImagePath))
                                : null,
                            child: globalUserImagePath.isEmpty
                                ? Text(
                              globalUserName.isEmpty
                                  ? '?'
                                  : globalUserName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                globalUserName.isEmpty
                                    ? 'Welcome!'
                                    : 'Hi, ${globalUserName.split(' ')[0]}!',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: globalDarkMode
                                      ? Colors.grey[400]
                                      : Colors.grey,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.location_on,
                                      color: Colors.orange, size: 14),
                                  const SizedBox(width: 2),
                                  Text(
                                    globalUserLocation.isEmpty
                                        ? 'Set in Profile'
                                        : globalUserLocation.length > 22
                                        ? '${globalUserLocation.substring(0, 22)}...'
                                        : globalUserLocation,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: globalDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(Icons.notifications_outlined,
                                size: 28,
                                color: globalDarkMode
                                    ? Colors.white
                                    : Colors.black87),
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                GestureDetector(
                  onTap: widget.onSearchTap,
                  child: Container(
                    color: globalDarkMode ? Colors.grey[850] : Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: globalDarkMode
                            ? Colors.grey[800]
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            'Search food items...',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  color: globalDarkMode ? Colors.grey[850] : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: _categories.map((cat) {
                        bool isSelected = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = cat),
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.orange
                                  : globalDarkMode
                                  ? Colors.grey[700]
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : globalDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Available Items',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: globalDarkMode
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      Text(
                        '${_filtered.length} items',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                globalProducts.isEmpty
                    ? Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  height: 220,
                  decoration: BoxDecoration(
                    color: globalDarkMode
                        ? Colors.grey[850]
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fastfood,
                            size: 60, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'No Items Available',
                          style: TextStyle(
                            color: globalDarkMode
                                ? Colors.white
                                : Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Admin will add items soon',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
                    : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final product = _filtered[index];
                    bool isFav = globalFavorites
                        .any((f) => f.name == product.name);

                    return GestureDetector(
                      onTap: () => _showProductDetail(product),
                      child: Container(
                        decoration: BoxDecoration(
                          color: globalDarkMode
                              ? Colors.grey[850]
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.08),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: product.imagePath.isNotEmpty
                                          ? ClipRRect(
                                        borderRadius:
                                        const BorderRadius.vertical(
                                            top: Radius.circular(16)),
                                        child: Image.file(
                                          File(product.imagePath),
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                          : const Icon(Icons.fastfood,
                                          size: 50,
                                          color: Colors.orange),
                                    ),
                                    if (product.isSpicy)
                                      const Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Text('🌶️',
                                            style: TextStyle(fontSize: 16)),
                                      ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (isFav) {
                                              globalFavorites.removeWhere(
                                                      (f) => f.name == product.name);
                                            } else {
                                              globalFavorites.add(product);
                                            }
                                          });
                                        },
                                        child: Container(
                                          width: 30,
                                          height: 30,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            isFav
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: isFav
                                                ? Colors.red
                                                : Colors.grey,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: globalDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time,
                                          color: Colors.grey, size: 11),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${product.deliveryMinutes} min',
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  // ── FIXED ROW ──
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          product.sizePrices.isEmpty
                                              ? 'PKR ${product.price.toStringAsFixed(2)}'
                                              : 'From PKR ${product.startingPrice.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Colors.orange,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.add,
                                            color: Colors.white, size: 18),
                                      ),
                                    ],
                                  ),
                                  // ── END FIX ──

                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}