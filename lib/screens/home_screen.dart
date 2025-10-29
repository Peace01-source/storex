import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storex/providers/product_provider.dart';
import 'package:storex/screens/add_product_screen.dart';
import 'package:storex/screens/category_screen.dart';
import 'package:storex/screens/edit_product_screen.dart';
import 'package:storex/widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _filterCategory;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    final products = _filterCategory == null
        ? provider.products
        : provider.products
            .where((p) => p.category == _filterCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final selected = await Navigator.pushNamed(
                context,
                CategoryScreen.routeName,
              ) as String?;
              if (selected != null) {
                setState(() {
                  _filterCategory = selected == 'All' ? null : selected;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.loadProducts,
          ),
        ],
      ),
      body: products.isEmpty
          ? Center(
              child: Text(
                'No products yet\nTap + to add',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              itemBuilder: (context, i) => ProductCard(
                product: products[i],
                onEdit: () {
                  Navigator.pushNamed(
                    context,
                    EditProductScreen.routeName,
                    arguments: products[i],
                  );
                },
                onDelete: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete product?'),
                      content: const Text(
                        'Are you sure you want to delete this product?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Yes'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await provider.deleteProduct(products[i].id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Deleted')),
                    );
                  }
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, AddProductScreen.routeName),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: const [
              Icon(Icons.home),
              SizedBox(width: 12),
              Text('Home'),
            ],
          ),
        ),
      ),
    );
  }
}
