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
      title: 'Bags Shop | BARRIOS',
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
  bool _showCheckout = false;
  final Map<String, int> _cart = {};

  void incrementCartItem(String name) {
    setState(() {
      _cart[name] = (_cart[name] ?? 0) + 1;
    });
  }

  void decrementCartItem(String name) {
    setState(() {
      final cur = (_cart[name] ?? 0) - 1;
      if (cur <= 0) {
        _cart.remove(name);
      } else {
        _cart[name] = cur;
      }
    });
  }

  final List<Product> _favorites = [];

  void addToCart(Product p) {
    setState(() {
      _cart[p.name] = (_cart[p.name] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${p.name} has been added to cart.')),
    );
  }

  void toggleFavorite(Product p) {
    final exists = _favorites.any((f) => f.name == p.name);
    setState(() {
      if (exists) {
        _favorites.removeWhere((f) => f.name == p.name);
      } else {
        _favorites.add(p);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          exists
              ? '${p.name} has been removed from favorites.'
              : '${p.name} has been added to favorites.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ProductPage(
        onAddToCart: addToCart,
        onToggleFavorite: toggleFavorite,
        favorites: _favorites,
        cartItems: _cart.keys.toSet(),
      ),
      FavoritesPage(
        favorites: _favorites,
        cartItems: _cart.keys.toSet(),
        onAddItems: () => setState(() => _index = 0),
        onToggleFavorite: toggleFavorite,
        onAddToCart: addToCart,
      ),
      CartPage(
        cart: _cart,
        onIncrement: (name) => incrementCartItem(name),
        onDecrement: (name) => decrementCartItem(name),
        onProceedToCheckout: () => setState(() => _showCheckout = true),
        onBackFromCheckout: () => setState(() => _showCheckout = false),
        showCheckout: _showCheckout,
        onOrderSuccess: () => setState(() {
          _cart.clear();
          _showCheckout = false;
          _index = 0;
        }),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bags Shop | BARRIOS'),
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20),
        backgroundColor: Colors.white,
        leading: _index == 0
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (_showCheckout) {
                    setState(() => _showCheckout = false);
                  } else if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else if (_index != 0) {
                    setState(() => _index = 0);
                  }
                },
              ),
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        onTap: (i) {
          setState(() {
            _index = i;
            if (i != 2) {
              _showCheckout = false;
            }
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  final Map<String, int> cart;
  final void Function(String) onIncrement;
  final void Function(String) onDecrement;
  final VoidCallback onProceedToCheckout;
  final VoidCallback onBackFromCheckout;
  final VoidCallback onOrderSuccess;
  final bool showCheckout;

  const CartPage({
    Key? key,
    required this.cart,
    required this.onIncrement,
    required this.onDecrement,
    required this.onProceedToCheckout,
    required this.onBackFromCheckout,
    required this.onOrderSuccess,
    this.showCheckout = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (showCheckout) {
      return _buildCheckoutView(context);
    }
    return _buildCartView(context);
  }

  Widget _buildCartView(BuildContext context) {
    if (cart.isEmpty) return const Center(child: Text('No items in cart'));

    double total = 0.0;
    final entries = cart.entries.toList();
    for (final e in entries) {
      final prod = sampleProducts.firstWhere((p) => p.name == e.key);
      total += prod.price * e.value;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: entries.length,
              itemBuilder: (ctx, i) {
                final name = entries[i].key;
                final qty = entries[i].value;
                final it = sampleProducts.firstWhere((p) => p.name == name);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: SizedBox(
                      width: 64,
                      height: 64,
                      child: it.image.startsWith('assets/')
                          ? Image.asset(
                              it.image,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.broken_image),
                            )
                          : Image.network(
                              it.image,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.broken_image),
                            ),
                    ),
                    title: Text(it.name),
                    subtitle: Text(
                      '${it.status}\n\$${it.price.toStringAsFixed(2)}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => onDecrement(name),
                        ),
                        Text('$qty'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => onIncrement(name),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onProceedToCheckout,
              child: const Text('Proceed to Checkout'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutView(BuildContext context) {
    if (cart.isEmpty) return const Center(child: Text('No items in cart'));

    double total = 0.0;
    final entries = cart.entries.toList();
    for (final e in entries) {
      final prod = sampleProducts.firstWhere((p) => p.name == e.key);
      total += prod.price * e.value;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: entries.length,
              itemBuilder: (ctx, i) {
                final name = entries[i].key;
                final qty = entries[i].value;
                final it = sampleProducts.firstWhere((p) => p.name == name);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: SizedBox(
                      width: 64,
                      height: 64,
                      child: it.image.startsWith('assets/')
                          ? Image.asset(
                              it.image,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.broken_image),
                            )
                          : Image.network(
                              it.image,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.broken_image),
                            ),
                    ),
                    title: Text(it.name),
                    subtitle: Text(
                      '${it.status}\n\$${it.price.toStringAsFixed(2)}',
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      'x$qty',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Order',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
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
                        onOrderSuccess();
                      },
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
              child: const Text('Order Now'),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final List<Product> favorites;
  final Set<String> cartItems;
  final void Function(Product) onToggleFavorite;
  final void Function(Product) onAddToCart;
  final VoidCallback onAddItems;

  const FavoritesPage({
    Key? key,
    required this.favorites,
    this.cartItems = const {},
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
            const Text('You have not added any item as your favorites.'),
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
              isInCart: cartItems.contains(p.name),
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
