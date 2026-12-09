class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.image,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final int price;
  final int stock;
  final String category;
  final String image;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'].toString(),
        name: json['name'] as String? ?? 'Chocolate',
        tagline: json['tagline'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num?)?.round() ?? 0,
        stock: (json['stock'] as num?)?.round() ?? 0,
        category: json['category'] as String? ?? 'Classic',
        image: json['image'] as String? ?? 'assets/images/wonka_bar.png',
      );

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as String,
        name: map['name'] as String,
        tagline: map['tagline'] as String,
        description: map['description'] as String,
        price: map['price'] as int,
        stock: map['stock'] as int,
        category: map['category'] as String,
        image: map['image'] as String,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'tagline': tagline,
        'description': description,
        'price': price,
        'stock': stock,
        'category': category,
        'image': image,
      };

  Product copyWith({int? stock}) => Product(
        id: id,
        name: name,
        tagline: tagline,
        description: description,
        price: price,
        stock: stock ?? this.stock,
        category: category,
        image: image,
      );
}
