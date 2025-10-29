import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:storex/helpers/db_helper.dart';
import 'package:storex/models/product.dart';

class ProductProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper.instance;
  List<Product> _products = [];

  List<Product> get products => _products;

  Future<void> loadProducts() async {
    _products = await _db.fetchProducts();
    notifyListeners();
  }

  Future<void> addProduct(Product p) async {
    // If image exists and path is from temporary, copy it
    if (p.imagePath != null &&
        p.imagePath!.isNotEmpty &&
        !p.imagePath!.contains('storex')) {
      final file = File(p.imagePath!);
      if (await file.exists()) {
        final filename =
            'img_${DateTime.now().millisecondsSinceEpoch}${p.extension()}';
        p.imagePath = await _db.saveImageFile(file, filename);
      }
    }
    await _db.insertProduct(p);
    await loadProducts();
  }

  Future<void> updateProduct(Product p) async {
    // Handle copying image if needed
    if (p.imagePath != null &&
        p.imagePath!.isNotEmpty &&
        !p.imagePath!.contains('storex')) {
      final file = File(p.imagePath!);
      if (await file.exists()) {
        final filename =
            'img_${DateTime.now().millisecondsSinceEpoch}${p.extension()}';
        p.imagePath = await _db.saveImageFile(file, filename);
      }
    }
    await _db.updateProduct(p);
    await loadProducts();
  }

  Future<void> deleteProduct(int id) async {
    // Optionally delete image file from storage
    final prod = _products.firstWhere(
      (p) => p.id == id,
      orElse: () => Product(name: '', quantity: 0, price: 0),
    );

    if (prod.imagePath != null && prod.imagePath!.isNotEmpty) {
      final file = File(prod.imagePath!);
      if (await file.exists()) await file.delete();
    }

    await _db.deleteProduct(id);
    await loadProducts();
  }

  Future<void> addFromPicker({
    required String name,
    required int quantity,
    required double price,
    required String category,
    XFile? image,
  }) async {
    String? path;
    if (image != null) path = image.path;

    final pModel = Product(
      name: name,
      quantity: quantity,
      price: price,
      imagePath: path,
      category: category,
    );

    await addProduct(pModel);
  }

  Future<void> pickImageFromSource(ImageSource source) async {
    // Helper not used directly in provider screens; picking happens there
  }

  Future<List<Product>> productsByCategory(String category) async {
    return await _db.fetchProductsByCategory(category);
  }
}

extension _Ext on Product {
  String extension() {
    if (imagePath == null) return '';
    return '.' + imagePath!.split('.').last;
  }
}
