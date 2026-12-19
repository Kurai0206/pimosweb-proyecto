class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category; // 'Alitas', 'Hamburguesas', 'Boneless', 'Combos'
  final String? imageUrl;
  final bool isAvailable;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl,
    this.isAvailable = true,
  });

  ProductModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'image_url': imageUrl,
      'is_available': isAvailable,
    };
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final dynamic categoryData = json['category'];
    final String categoryName = categoryData is Map<String, dynamic>
        ? (categoryData['name'] ?? 'Combos').toString()
        : (json['category_name'] ?? json['category'] ?? 'Combos').toString();

    final dynamic rawId = json['id'];
    final int parsedId = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    final dynamic rawPrice = json['price'];
    final double parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    final dynamic rawAvailable = json['is_available'];
    final bool parsedAvailable = rawAvailable == null
        ? true
        : (rawAvailable == true || rawAvailable == 1 || rawAvailable == '1');

    final dynamic rawImage = json['image_url'];
    final String? parsedImage =
        rawImage == null || rawImage.toString().trim().isEmpty
            ? null
            : rawImage.toString();

    return ProductModel(
      id: parsedId,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: parsedPrice,
      category: categoryName,
      imageUrl: parsedImage,
      isAvailable: parsedAvailable,
    );
  }
}