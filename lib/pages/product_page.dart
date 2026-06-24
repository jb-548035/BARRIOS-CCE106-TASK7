import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../data/product_data.dart';
import '../widgets/product_card.dart';
import '../widgets/category_button.dart';

class ProductPage extends StatefulWidget {
  final void Function(Product) onAddToCart;
  final void Function(Product) onToggleFavorite;
  final List<Product> favorites;
  final Set<String> cartItems;

  const ProductPage({
    Key? key,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.favorites,
    this.cartItems = const {},
  }) : super(key: key);

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String selectedCategory = 'All';

  List<String> get categories {
    final set = <String>{'All'};
    for (var p in sampleProducts) set.add(p.category);
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = selectedCategory == 'All'
        ? sampleProducts
        : sampleProducts.where((p) => p.category == selectedCategory).toList();

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories
                .map(
                  (c) => CategoryButton(
                    label: c,
                    selected: c == selectedCategory,
                    onTap: () => setState(() => selectedCategory = c),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            children: products
                .map(
                  (p) => ProductCard(
                    product: p,
                    isFavorite: widget.favorites.any((f) => f.name == p.name),
                    isInCart: widget.cartItems.contains(p.name),
                    onFavoriteToggle: () => widget.onToggleFavorite(p),
                    onAddToCart: () => widget.onAddToCart(p),
                    onTap: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(p.name),
                        content: Text(productDescriptions[p.name] ?? ''),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
