import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:storex/models/product.dart';
import 'package:storex/providers/product_provider.dart';

class EditProductScreen extends StatefulWidget {
  static const routeName = '/edit';
  const EditProductScreen({Key? key}) : super(key: key);

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtl;
  late TextEditingController _qtyCtl;
  late TextEditingController _priceCtl;
  late String _category;
  XFile? _pickedImage;
  Product? _product;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is Product && _product == null) {
      _product = arg;
      _nameCtl = TextEditingController(text: _product!.name);
      _qtyCtl = TextEditingController(text: _product!.quantity.toString());
      _priceCtl = TextEditingController(text: _product!.price.toString());
      _category = _product!.category;
    }
  }

  Future<void> _pick(ImageSource src) async {
    final img = await ImagePicker().pickImage(
      source: src,
      maxWidth: 1000,
      imageQuality: 85,
    );
    if (img != null) setState(() => _pickedImage = img);
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _qtyCtl.dispose();
    _priceCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (_product == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: () async {
                  final choice = await showModalBottomSheet<ImageSource>(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Wrap(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.camera_alt),
                            title: const Text('Camera'),
                            onTap: () =>
                                Navigator.pop(context, ImageSource.camera),
                          ),
                          ListTile(
                            leading: const Icon(Icons.photo_library),
                            title: const Text('Gallery'),
                            onTap: () =>
                                Navigator.pop(context, ImageSource.gallery),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (choice != null) await _pick(choice);
                },
                child: _pickedImage != null
                    ? Image.file(
                        File(_pickedImage!.path),
                        height: 180,
                        fit: BoxFit.cover,
                      )
                    : (_product!.imagePath != null
                        ? Image.file(
                            File(_product!.imagePath!),
                            height: 180,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 180,
                            color: Colors.grey[850],
                            child: const Center(
                              child: Text('Tap to add image'),
                            ),
                          )),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtl,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _qtyCtl,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (int.tryParse(v) == null) return 'Enter integer';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceCtl,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Enter number';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(
                      value: 'Food & Groceries', child: Text('Food & Groceries')),
                  DropdownMenuItem(value: 'Fashion', child: Text('Fashion')),
                  DropdownMenuItem(
                      value: 'Electronics', child: Text('Electronics')),
                  DropdownMenuItem(
                      value: 'Stationery', child: Text('Stationery')),
                  DropdownMenuItem(value: 'Automotive', child: Text('Automotive')),
                  DropdownMenuItem(value: 'Others', child: Text('Others')),
                ],
                onChanged: (v) => setState(() => _category = v ?? 'Others'),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  _product!
                    ..name = _nameCtl.text.trim()
                    ..quantity = int.parse(_qtyCtl.text.trim())
                    ..price = double.parse(_priceCtl.text.trim())
                    ..category = _category;

                  if (_pickedImage != null) {
                    _product!.imagePath = _pickedImage!.path;
                  }

                  await provider.updateProduct(_product!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product updated')),
                  );
                  Navigator.pop(context);
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Update Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
