import 'package:flutter/material.dart';
import 'models/product_model.dart';
import 'data/product_data.dart';
import 'pages/product_page.dart';
import 'widgets/product_card.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bags Shop',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeNavigator(),
    );
  }
}

class HomeNavigator extends StatefulWidget {
  const HomeNavigator({Key? key}) : super(key: key);

  @override
  State<HomeNavigator> createState() => _HomeNavigatorState();
}

class _HomeNavigatorState extends State<HomeNavigator> {
  int _index = 0;
  final List<Product> _cart = [];
  final List<Product> _favorites = [];

  void addToCart(Product p) {
    setState(() {
      _cart.clear();
      _cart.add(p);
    });
    // navigate to checkout
    setState(() => _index = 2);
  }

  void toggleFavorite(Product p) {
    setState(() {
      final exists = _favorites.any((f) => f.name == p.name);
      if (exists) {
        _favorites.removeWhere((f) => f.name == p.name);
      } else {
        _favorites.add(p);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ProductPage(
        onAddToCart: addToCart,
        onToggleFavorite: toggleFavorite,
        favorites: _favorites,
      ),
      FavoritesPage(
        favorites: _favorites,
        onAddItems: () => setState(() => _index = 0),
        onToggleFavorite: toggleFavorite,
        onAddToCart: addToCart,
      ),
      CheckoutPage(
        cart: _cart,
        onOrderSuccess: () => setState(() => _index = 0),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Bags Shop')),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Checkout',
          ),
        ],
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final List<Product> favorites;
  final void Function(Product) onToggleFavorite;
  final void Function(Product) onAddToCart;
  final VoidCallback onAddItems;

  const FavoritesPage({
    Key? key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onAddItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You have not added any item as you favorites.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onAddItems,
              child: const Text('+Add Items'),
            ),
          ],
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 0.7,
      children: favorites
          .map(
            (p) => ProductCard(
              product: p,
              isFavorite: true,
              onFavoriteToggle: () => onToggleFavorite(p),
              onAddToCart: () => onAddToCart(p),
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
    );
  }
}

class CheckoutPage extends StatelessWidget {
  final List<Product> cart;
  final VoidCallback? onOrderSuccess;

  const CheckoutPage({Key? key, required this.cart, this.onOrderSuccess})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) return const Center(child: Text('No items in cart'));
    final p = cart.first;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 250,
            child: Image.network(
              p.image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (ctx, err, st) =>
                  const Center(child: Icon(Icons.broken_image, size: 48)),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            p.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text('\$${p.price.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          Text(p.status),
          const SizedBox(height: 16),
          Text(productDescriptions[p.name] ?? ''),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Order Successful'),
                content: const Icon(
                  Icons.check_circle,
                  size: 64,
                  color: Colors.green,
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (onOrderSuccess != null) onOrderSuccess!();
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
            child: const Text('Order Now'),
          ),
        ],
      ),
    );
  }
}
