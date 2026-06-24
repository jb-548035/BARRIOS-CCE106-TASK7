import '../models/product_model.dart';

// Simple product descriptions keyed by product name
const Map<String, String> productDescriptions = {
  'Classic Tote':
      'A spacious classic tote made from pebbled leather — ideal for everyday use.',
  'Mini Kelly':
      'Structured mini bag with top handle and gold hardware for a refined look.',
  'Straw Top Handle':
      'Lightweight straw weave bag, perfect for sunny outings and casual looks.',
  'City Clutch':
      'Slim city clutch with a secure clasp — great for evenings out.',
  'Grey Satchel':
      'Neutral grey satchel with removable strap and polished finish.',
};

const List<Product> sampleProducts = [
  Product(
    name: 'Classic Tote',
    price: 249.0,
    status: 'In stock',
    image: 'assets/15144009-mpnjtyhfrgnixnwwnjemnz-1280-80_cover_1210x1210.png',
    category: 'Totes',
  ),
  Product(
    name: 'Mini Kelly',
    price: 1299.0,
    status: 'Limited',
    image: 'assets/hermes-kelly-28-epsom-gris-misty-pbhw-front-view.png',
    category: 'Top-Handle',
  ),
  Product(
    name: 'Straw Top Handle',
    price: 89.0,
    status: 'In stock',
    image: 'assets/MabelRaffiaFront.png',
    category: 'Summer',
  ),
  Product(
    name: 'City Clutch',
    price: 179.0,
    status: 'Out of stock',
    image: 'assets/DSC06277_e40575b6-4e33-48fa-902e-6f9fdff67cc2_1200x.png',
    category: 'Clutches',
  ),
  Product(
    name: 'Grey Satchel',
    price: 499.0,
    status: 'In stock',
    image:
        'assets/kelly-25-gris-mouette-madame-leather-in-gold-hardware-stamp-b-2023-pursemaison-luxury-bags-shop-2.png',
    category: 'Satchels',
  ),
];
