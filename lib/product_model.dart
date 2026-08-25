class ProductModel {
  final String name;
  final String description;
  final double price;
  final String category;
  final bool isSpicy;
  final Map<String, double> sizePrices;
  final List<String> flavors;
  final int deliveryMinutes;
  String imagePath;

  ProductModel({
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.isSpicy,
    this.sizePrices = const {},
    this.flavors = const [],
    this.deliveryMinutes = 30,
    this.imagePath = '', required List<dynamic> sizes,
  });

  // ─── Get all size names ───────────────────────────────────────
  List<String> get sizes => sizePrices.keys.toList();

  // ─── Get price for a specific size ───────────────────────────
  double priceForSize(String? size) {
    if (size == null || size.isEmpty) return price;
    return sizePrices[size] ?? price;
  }

  // ─── Starting price display (lowest size price) ───────────────
  double get startingPrice {
    if (sizePrices.isEmpty) return price;
    return sizePrices.values.reduce((a, b) => a < b ? a : b);
  }

  // ─── toMap (Firestore mein save karne ke liye) ────────────────
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'isSpicy': isSpicy,
      'sizePrices': sizePrices,
      'flavors': flavors,
      'deliveryMinutes': deliveryMinutes,
      'imagePath': imagePath,
    };
  }

  // ─── fromMap (Firestore se data read karne ke liye) ──────────
  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      isSpicy: map['isSpicy'] ?? false,
      sizePrices: Map<String, double>.from(
        (map['sizePrices'] as Map<dynamic, dynamic>? ?? {}).map(
              (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
      flavors: List<String>.from(map['flavors'] ?? []),
      deliveryMinutes: map['deliveryMinutes'] ?? 30,
      imagePath: map['imagePath'] ?? '', sizes: [],
    );
  }
}