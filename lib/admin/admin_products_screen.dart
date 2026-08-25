import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/app_service.dart';
import '../product_model.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState
    extends State<AdminProductsScreen> {

  final List<String> _categories = [
    'Burger', 'Pizza', 'Drink', 'Dessert',
    'Fries', 'Sushi', 'Pasta', 'Sandwich',
    'Shawarma', 'Biryani', 'Other',
  ];

  String _filterCategory = 'All';

  List<ProductModel> get _filtered {
    if (_filterCategory == 'All') return globalProducts;
    return globalProducts
        .where((p) => p.category == _filterCategory)
        .toList();
  }

  Future<String?> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 75);
    return image?.path;
  }

  void _showAddProductDialog({int? editIndex}) {
    final ProductModel? existing =
    editIndex != null ? globalProducts[editIndex] : null;

    final nameCtrl =
    TextEditingController(text: existing?.name ?? '');
    final descCtrl =
    TextEditingController(text: existing?.description ?? '');
    final basePriceCtrl = TextEditingController(
        text: existing?.price.toStringAsFixed(2) ?? '');
    final deliveryCtrl = TextEditingController(
        text: existing?.deliveryMinutes.toString() ?? '30');
    final flavorsCtrl = TextEditingController(
        text: existing?.flavors.join(', ') ?? '');

    String selectedCategory = existing?.category ?? 'Burger';
    bool isSpicy = existing?.isSpicy ?? false;
    String imagePath = existing?.imagePath ?? '';

    List<Map<String, TextEditingController>> sizeEntries = [];
    if (existing != null && existing.sizePrices.isNotEmpty) {
      existing.sizePrices.forEach((size, price) {
        sizeEntries.add({
          'size': TextEditingController(text: size),
          'price': TextEditingController(
              text: price.toStringAsFixed(2)),
        });
      });
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setS) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.fastfood,
                                color: Colors.orange, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            editIndex != null
                                ? 'Edit Product'
                                : 'Add New Product',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      GestureDetector(
                        onTap: () async {
                          String? path = await _pickImage();
                          if (path != null) {
                            setS(() => imagePath = path);
                          }
                        },
                        child: Container(
                          height: 140,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.orange
                                .withValues(alpha: 0.06),
                            borderRadius:
                            BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.orange
                                  .withValues(alpha: 0.3),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: imagePath.isNotEmpty
                              ? ClipRRect(
                            borderRadius:
                            BorderRadius.circular(14),
                            child: Image.file(
                              File(imagePath),
                              fit: BoxFit.cover,
                            ),
                          )
                              : Column(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 36,
                                color: Colors.orange[300],
                              ),
                              const SizedBox(height: 8),
                              const Text('Tap to add image',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: 13,
                                      fontWeight:
                                      FontWeight.w500)),
                              const Text('(Optional)',
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                      ),

                      if (imagePath.isNotEmpty)
                        TextButton.icon(
                          onPressed: () =>
                              setS(() => imagePath = ''),
                          icon: const Icon(Icons.delete,
                              color: Colors.red, size: 16),
                          label: const Text('Remove image',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12)),
                        ),

                      const SizedBox(height: 12),

                      _sectionLabel('Basic Information'),
                      const SizedBox(height: 10),

                      _inputField(nameCtrl, 'Product Name *',
                          Icons.fastfood),
                      const SizedBox(height: 10),

                      TextField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: _inputDecoration(
                          'Description (optional)',
                          Icons.description_outlined,
                        ),
                      ),
                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: _inputDecoration(
                            'Category', Icons.category),
                        items: _categories.map((c) {
                          return DropdownMenuItem(
                              value: c, child: Text(c));
                        }).toList(),
                        onChanged: (val) =>
                            setS(() => selectedCategory = val!),
                      ),
                      const SizedBox(height: 10),

                      _inputField(
                        basePriceCtrl,
                        'Base Price (Rs) *',
                        Icons.attach_money,
                        keyboardType: TextInputType.number,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 4, top: 4, bottom: 10),
                        child: Text(
                          'Base price is used when no size is selected.',
                          style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 11),
                        ),
                      ),

                      _sectionLabel('Sizes & Prices'),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 4, bottom: 10),
                        child: Text(
                          'Each size can have its own price. Leave empty if no sizes.',
                          style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 11),
                        ),
                      ),

                      ...sizeEntries.asMap().entries.map((entry) {
                        int i = entry.key;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: Colors.grey[200]!),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller:
                                  sizeEntries[i]['size'],
                                  decoration: InputDecoration(
                                    labelText: 'Size',
                                    hintText: 'e.g. Small',
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                      borderSide:
                                      BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller:
                                  sizeEntries[i]['price'],
                                  keyboardType:
                                  TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Price (Rs)',
                                    hintText: '0',
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                      borderSide:
                                      BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => setS(
                                        () => sizeEntries.removeAt(i)),
                                icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                    size: 22),
                              ),
                            ],
                          ),
                        );
                      }).toList(),

                      OutlinedButton.icon(
                        onPressed: () => setS(() {
                          sizeEntries.add({
                            'size': TextEditingController(),
                            'price': TextEditingController(),
                          });
                        }),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Colors.orange),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.add,
                            color: Colors.orange, size: 18),
                        label: const Text('Add Size',
                            style: TextStyle(
                                color: Colors.orange)),
                      ),

                      const SizedBox(height: 14),

                      _sectionLabel('Flavors (optional)'),
                      const SizedBox(height: 8),
                      _inputField(
                          flavorsCtrl,
                          'Flavors (comma separated)',
                          Icons.local_dining),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 4, top: 4, bottom: 10),
                        child: Text(
                          'e.g. Spicy, BBQ, Classic, Original',
                          style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 11),
                        ),
                      ),

                      _sectionLabel('Delivery Settings'),
                      const SizedBox(height: 8),
                      _inputField(
                        deliveryCtrl,
                        'Estimated Delivery (minutes)',
                        Icons.delivery_dining,
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 14),

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSpicy
                              ? Colors.red[50]
                              : Colors.grey[100],
                          borderRadius:
                          BorderRadius.circular(12),
                          border: isSpicy
                              ? Border.all(
                              color: Colors.red[200]!)
                              : null,
                        ),
                        child: Row(
                          children: [
                            const Text('🌶️',
                                style:
                                TextStyle(fontSize: 22)),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text('Spicy Item',
                                      style: TextStyle(
                                          fontWeight:
                                          FontWeight.w600,
                                          fontSize: 14,
                                          color:
                                          Colors.black87)),
                                  Text(
                                      'Spicy badge will be shown to users',
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11)),
                                ],
                              ),
                            ),
                            Switch(
                              value: isSpicy,
                              activeTrackColor: Colors.red,
                              activeThumbColor: Colors.white,
                              onChanged: (val) =>
                                  setS(() => isSpicy = val),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (nameCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Product name is required'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            double? basePrice = double.tryParse(
                                basePriceCtrl.text.trim());
                            if (basePrice == null) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Enter a valid base price'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            Map<String, double> sizePrices = {};
                            for (var entry in sizeEntries) {
                              String sizeName =
                              entry['size']!.text.trim();
                              double? sizePrice =
                              double.tryParse(
                                  entry['price']!.text.trim());
                              if (sizeName.isNotEmpty &&
                                  sizePrice != null) {
                                sizePrices[sizeName] = sizePrice;
                              }
                            }

                            List<String> flavors = flavorsCtrl
                                .text
                                .trim()
                                .isEmpty
                                ? []
                                : flavorsCtrl.text
                                .split(',')
                                .map((s) => s.trim())
                                .where((s) => s.isNotEmpty)
                                .toList();

                            int deliveryMins = int.tryParse(
                                deliveryCtrl.text.trim()) ??
                                30;

                            ProductModel product = ProductModel(
                              name: nameCtrl.text.trim(),
                              description:
                              descCtrl.text.trim(),
                              price: basePrice,
                              category: selectedCategory,
                              isSpicy: isSpicy,
                              sizePrices: sizePrices,
                              flavors: flavors,
                              deliveryMinutes: deliveryMins,
                              imagePath: imagePath, sizes: [],
                            );

                            setState(() {
                              if (editIndex != null) {
                                globalProducts[editIndex] =
                                    product;
                              } else {
                                globalProducts.add(product);
                              }
                            });

                            Navigator.pop(context);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                    editIndex != null
                                        ? '${product.name} updated!'
                                        : '${product.name} added successfully!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding:
                            const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            editIndex != null
                                ? 'Update Product'
                                : 'Add Product',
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
              ),
            );
          },
        );
      },
    );
  }

  void _deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 30),
              ),
              const SizedBox(height: 12),
              const Text('Delete Product?',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                '"${globalProducts[index].name}" will be permanently deleted.',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() =>
                            globalProducts.removeAt(index));
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text('Product deleted'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red),
                      child: const Text('Delete',
                          style: TextStyle(
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 13,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.orange),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _inputField(
      TextEditingController ctrl,
      String label,
      IconData icon, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: _inputDecoration(label, icon),
    );
  }

  Widget _productImage(ProductModel product) {
    if (product.imagePath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(product.imagePath),
          width: 66,
          height: 66,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: 66, height: 66,
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.fastfood,
          color: Colors.orange, size: 30),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> allCats = ['All', ..._categories];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back,
              color: Colors.black87),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Products & Menu',
                style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            Text('${globalProducts.length} products',
                style: const TextStyle(
                    color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showAddProductDialog(),
            icon: const Icon(Icons.add,
                color: Colors.orange, size: 28),
          ),
        ],
      ),
      body: Column(
        children: [

          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: allCats.map((cat) {
                  bool isSel = _filterCategory == cat;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _filterCategory = cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSel
                            ? Colors.orange
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                              color: isSel
                                  ? Colors.white
                                  : Colors.grey,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: globalProducts.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.fastfood,
                      size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No Products Yet',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  const SizedBox(height: 8),
                  const Text('Add your first product',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        _showAddProductDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.add,
                        color: Colors.white),
                    label: const Text('Add Product',
                        style: TextStyle(
                            color: Colors.white)),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final product = _filtered[index];
                final realIndex =
                globalProducts.indexOf(product);

                return Container(
                  margin:
                  const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [

                      _productImage(product),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontWeight:
                                      FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                if (product.isSpicy)
                                  const Text('🌶️',
                                      style: TextStyle(
                                          fontSize: 14)),
                              ],
                            ),
                            if (product
                                .description.isNotEmpty)
                              Text(product.description,
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow
                                      .ellipsis),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _chip(product.category,
                                    Colors.orange),
                                _chip(
                                    product.sizePrices.isEmpty
                                        ? 'Rs ${product.price.toStringAsFixed(2)}'
                                        : 'From Rs ${product.startingPrice.toStringAsFixed(2)}',
                                    Colors.green),
                                if (product.sizePrices.isNotEmpty)
                                  _chip(
                                      '${product.sizePrices.length} sizes',
                                      Colors.blue),
                                if (product.flavors.isNotEmpty)
                                  _chip(
                                      '${product.flavors.length} flavors',
                                      Colors.purple),
                                _chip(
                                    '${product.deliveryMinutes} min',
                                    Colors.teal),
                              ],
                            ),
                            if (product.sizePrices.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: product.sizePrices
                                    .entries
                                    .map((e) => Container(
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 8,
                                      vertical: 2),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    Colors.grey[100],
                                    borderRadius:
                                    BorderRadius
                                        .circular(6),
                                    border: Border.all(
                                        color: Colors
                                            .grey[300]!),
                                  ),
                                  child: Text(
                                    '${e.key}: Rs ${e.value.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color:
                                        Colors.black87),
                                  ),
                                ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),

                      Column(
                        children: [
                          IconButton(
                            onPressed: () =>
                                _showAddProductDialog(
                                    editIndex: realIndex),
                            icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.blue,
                                size: 20),
                          ),
                          IconButton(
                            onPressed: () =>
                                _deleteProduct(realIndex),
                            icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}