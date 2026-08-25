import 'dart:io';
import 'package:flutter/material.dart';
import 'services/app_service.dart';
import 'product_model.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoCtrl =
  TextEditingController();
  bool _promoApplied = false;
  double _discount = 0;

  double get _subtotal {
    double t = 0;
    for (var item in globalCart) {
      t += (item['price'] as double) *
          (item['quantity'] as int);
    }
    return t;
  }

  double get _deliveryFee {
    if (!globalDeliveryEnabled) return 0;
    if (globalFreeDeliveryAbove > 0 &&
        _subtotal >= globalFreeDeliveryAbove) {
      return 0;
    }
    return globalDeliveryCharge;
  }

  double get _total => _subtotal + _deliveryFee - _discount;

  void _applyPromo() {
    String code = _promoCtrl.text.trim().toUpperCase();
    if (code == 'FOOD50') {
      setState(() {
        _promoApplied = true;
        _discount = 5.00;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promo applied! Rs.5.00 discount'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid promo code'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _itemImage(Map<String, dynamic> item) {
    ProductModel? product;
    try {
      product = globalProducts
          .firstWhere((p) => p.name == item['name']);
    } catch (_) {}

    if (product != null && product.imagePath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(product.imagePath),
          width: 56, height: 56,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.fastfood,
          color: Colors.orange, size: 26),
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Cart',
              style: TextStyle(
                color: globalDarkMode
                    ? Colors.white
                    : Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${globalCart.length} items',
              style: const TextStyle(
                  color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
      body: globalCart.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 18,
                color: globalDarkMode
                    ? Colors.white
                    : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Add items from Home',
                style:
                TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : SingleChildScrollView(
        child: Column(
          children: [

            const SizedBox(height: 12),

            // Cart Items
            Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: 16),
              decoration: BoxDecoration(
                color: globalDarkMode
                    ? Colors.grey[850]
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(16),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                itemCount: globalCart.length,
                separatorBuilder: (_, _) =>
                    Divider(
                        color: Colors.grey[100],
                        height: 1),
                itemBuilder: (context, index) {
                  final item = globalCart[index];
                  String variant = '';
                  if ((item['size'] ?? '').isNotEmpty) {
                    variant += item['size'];
                  }
                  if ((item['flavor'] ?? '').isNotEmpty) {
                    variant += variant.isNotEmpty
                        ? ' • ${item['flavor']}'
                        : item['flavor'];
                  }

                  return Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        _itemImage(item),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'],
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.w600,
                                  color: globalDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                              if (variant.isNotEmpty)
                                Text(variant,
                                    style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12)),
                              Text(
                                formatPKR(item['price'] as double),
                                style: const TextStyle(
                                    color: Colors.orange,
                                    fontWeight:
                                    FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() =>
                                  globalCart
                                      .removeAt(index)),
                              child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.grey,
                                  size: 20),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (item['quantity'] > 1) {
                                        item['quantity']--;
                                      }
                                    });
                                  },
                                  child: Container(
                                    width: 28, height: 28,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.remove, size: 16),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    '${item['quantity']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => item['quantity']++),
                                  child: Container(
                                    width: 28, height: 28,
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.add, size: 16, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Promo Code
            Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: globalDarkMode
                    ? Colors.grey[850]
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.discount_outlined,
                      color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _promoCtrl,
                      style: TextStyle(
                          color: globalDarkMode
                              ? Colors.white
                              : Colors.black87),
                      decoration:
                      const InputDecoration(
                        hintText:
                        'Enter promo code (try: FOOD50)',
                        hintStyle: TextStyle(
                            color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _promoApplied
                        ? null
                        : _applyPromo,
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8),
                      decoration: BoxDecoration(
                        color: _promoApplied
                            ? Colors.green
                            : Colors.orange,
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: Text(
                        _promoApplied
                            ? '✓ Applied'
                            : 'Apply',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bill Details
            Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: globalDarkMode
                    ? Colors.grey[850]
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bill Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: globalDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _billRow('Subtotal', formatPKR(_subtotal)),
                  _billRow(
                    'Delivery Fee',
                    _deliveryFee == 0
                        ? 'Free'
                        : formatPKR(_deliveryFee),
                    color: _deliveryFee == 0
                        ? Colors.green
                        : null,
                  ),
                  if (_promoApplied)
                    _billRow('Discount',
                        '-${formatPKR(_discount)}',
                        color: Colors.green),
                  const Divider(height: 18),
                  _billRow('Total', formatPKR(_total),
                      isBold: true),

                  if (_deliveryFee == 0)
                    Container(
                      margin: const EdgeInsets.only(
                          top: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius:
                        BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.local_shipping,
                              color: Colors.green,
                              size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Free delivery on orders above threshold!',
                            style: TextStyle(
                                color: Colors.green,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      bottomSheet: globalCart.isEmpty
          ? null
          : Container(
        padding: const EdgeInsets.all(16),
        color: globalDarkMode
            ? Colors.grey[850]
            : Colors.white,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CheckoutScreen(
                    subtotal: _subtotal,
                    discount: _discount,
                  ),
                ),
              ).then((_) => setState(() {}));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(
                  vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 16),
                const Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: Text(
                    formatPKR(_total),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _billRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: isBold
                      ? FontWeight.bold
                      : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  color: color ?? Colors.black87,
                  fontSize: 14,
                  fontWeight: isBold
                      ? FontWeight.bold
                      : FontWeight.normal)),
        ],
      ),
    );
  }
}