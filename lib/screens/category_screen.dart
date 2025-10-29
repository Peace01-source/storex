import 'package:flutter/material.dart';

class CategoryScreen extends StatelessWidget {
  static const routeName = '/categories';
  const CategoryScreen({Key? key}) : super(key: key);

  static const categories = [
    'All',
    'Food & Groceries',
    'Fashion',
    'Electronics',
    'Stationery',
    'Automotive',
    'Others',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: GridView.builder(
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3),
          itemBuilder: (context, i) {
            final c = categories[i];
            return GestureDetector(
              onTap: () => Navigator.pop(context, c),
              child: Card(
                child: Center(child: Text(c)),
              ),
            );
          },
        ),
      ),
    );
  }
}
