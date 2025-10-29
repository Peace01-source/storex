class Product {
  int? id;
  String name;
  int quantity;
  double price;
  String? imagePath;
  String category;

  Product({
    this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.imagePath,
    this.category = 'Others',
  });

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'name': name,
      'quantity': quantity,
      'price': price,
      'imagePath': imagePath,
      'category': category,
    };
    if (id != null) m['id'] = id;
    return m;
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
      imagePath: map['imagePath'] as String?,
      category: map['category'] as String? ?? 'Others',
    );
  }
}
