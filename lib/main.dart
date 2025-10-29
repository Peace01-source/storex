import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storex/providers/product_provider.dart';
import 'package:storex/screens/add_product_screen.dart';
import 'package:storex/screens/category_screen.dart';
import 'package:storex/screens/edit_product_screen.dart';
import 'package:storex/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StoreXApp());
}

class StoreXApp extends StatelessWidget {
  const StoreXApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductProvider()..loadProducts(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'StoreX',
        theme: ThemeData.dark().copyWith(
          colorScheme: ThemeData.dark().colorScheme.copyWith(
                primary: const Color(0xFF00C6A6),
                secondary: const Color(0xFF00C6A6),
              ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          AddProductScreen.routeName: (_) => const AddProductScreen(),
          EditProductScreen.routeName: (_) => const EditProductScreen(),
          CategoryScreen.routeName: (_) => const CategoryScreen(),
        },
      ),
    );
  }
}
