import 'package:flutter/material.dart';
import 'services/app_service.dart';
import 'product_model.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState
    extends State<FavoritesScreen> {

  void _removeFromFavorites(ProductModel product) {
    setState(() {
      globalFavorites
          .removeWhere((f) => f.name == product.name);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${product.name} favorites se remove ho gaya'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _addToCart(ProductModel product) {
    String key = '${product.name}__';
    bool exists = false;
    for (var item in globalCart) {
      if (item['key'] == key) {
        item['quantity']++;
        exists = true;
        break;
      }
    }
    if (!exists) {
      globalCart.add({
        'key': key,
        'name': product.name,
        'price': product.price,
        'quantity': 1,
        'size': '',
        'flavor': '',
        'isSpicy': product.isSpicy,
        'category': product.category,
        'deliveryMinutes': product.deliveryMinutes,
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
        Text('${product.name} cart mein add ho gaya!'),
        backgroundColor: Colors.green,
      ),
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
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back,
              color: globalDarkMode
                  ? Colors.white
                  : Colors.black87),
        ),
        title: Text(
          'Favorites',
          style: TextStyle(
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: globalFavorites.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border,
                size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Koi favorite nahi hai',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: globalDarkMode
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Items pe dil lagao ❤️',
              style: TextStyle(
                  color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: globalFavorites.length,
        itemBuilder: (context, index) {
          final product = globalFavorites[index];
          return Dismissible(
            key: Key(product.name),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius:
                BorderRadius.circular(16),
              ),
              child: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 26),
            ),
            onDismissed: (_) =>
                _removeFromFavorites(product),
            child: Container(
              margin:
              const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: globalDarkMode
                    ? Colors.grey[850]
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.orange
                          .withValues(alpha: 0.1),
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(Icons.fastfood,
                              color: Colors.orange,
                              size: 32),
                        ),
                        if (product.isSpicy)
                          const Positioned(
                            top: 4,
                            right: 4,
                            child: Text('🌶️',
                                style: TextStyle(
                                    fontSize: 12)),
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
                        Text(
                          product.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: globalDarkMode
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                        if (product
                            .description.isNotEmpty)
                          Text(
                            product.description,
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12),
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                  horizontal: 8,
                                  vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange
                                    .withValues(
                                    alpha: 0.1),
                                borderRadius:
                                BorderRadius
                                    .circular(6),
                              ),
                              child: Text(
                                  product.category,
                                  style: const TextStyle(
                                      color:
                                      Colors.orange,
                                      fontSize: 11)),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.orange,
                                fontWeight:
                                FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () =>
                            _removeFromFavorites(
                                product),
                        child: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 22),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () =>
                            _addToCart(product),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius:
                            BorderRadius.circular(
                                8),
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white,
                              size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}