import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:storex/models/product.dart';
import 'package:storex/providers/product_provider.dart';

class AddProductScreen extends StatefulWidget {
  static const routeName = '/add';
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _qtyCtl = TextEditingController();
  final _priceCtl = TextEditingController();
  String _category = 'Others';
  XFile? _pickedImage;

  Future<void> _pick(ImageSource src) async {
    final img = await ImagePicker()
        .pickImage(source: src, maxWidth: 1000, imageQuality: 85);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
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
                            onTap: () => Navigator.pop(context, ImageSource.camera),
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
                child: _pickedImage == null
                    ? Container(
                        height: 180,
                        color: Colors.grey[850],
                        child: const Center(child: Text('Tap to add image')),
                      )
                    : Image.file(
                        File(_pickedImage!.path),
                        height: 180,
                        fit: BoxFit.cover,
                      ),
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

                  final name = _nameCtl.text.trim();
                  final qty = int.parse(_qtyCtl.text.trim());
                  final price = double.parse(_priceCtl.text.trim());
                  final image = _pickedImage;

                  await provider.addFromPicker(
                    name: name,
                    quantity: qty,
                    price: price,
                    category: _category,
                    image: image,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product added')),
                  );
                  Navigator.pop(context);
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Add Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
