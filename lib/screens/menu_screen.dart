import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store/app_state.dart';

class MenuScreen extends StatelessWidget {
  final String category;
  const MenuScreen({super.key, required this.category});

  String get categoryName {
    const map = {
      'chinese': 'Chinese',
      'south_indian': 'South Indian',
      'beverages': 'Beverages',
      'north_indian': 'North Indian',
    };
    return map[category] ?? category;
  }

  String get restaurantName {
    const map = {
      'chinese': 'Dragon Palace',
      'south_indian': 'Spice Garden',
      'beverages': 'Fresh Sips',
      'north_indian': 'Punjabi Dhaba',
    };
    return map[category] ?? 'Our Restaurant';
  }

  String get restaurantAddress {
    const map = {
      'chinese': '12 Silk Road, Central District',
      'south_indian': '45 Coconut Lane, South Block',
      'beverages': '8 Refresh Avenue, West Wing',
      'north_indian': '78 Curry Street, North End',
    };
    return map[category] ?? '123 Main Street';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final foods =
        appState.foods.where((f) => f.category == category).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => context.push('/cart'),
              ),
              if (appState.cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${appState.cartCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Restaurant info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3E0),
              border: Border(bottom: BorderSide(color: Color(0xFFFFCC80))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE65100),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(restaurantAddress,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Food list
          Expanded(
            child: foods.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: foods.length,
                    itemBuilder: (context, index) {
                      final food = foods[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 3,
                        child: Row(
                          children: [
                            // Food image
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                              child: Image.network(
                                food.imageUrl,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 100,
                                  height: 100,
                                  color: const Color(0xFFFFCC80),
                                  child: const Icon(Icons.fastfood,
                                      size: 40, color: Color(0xFFE65100)),
                                ),
                              ),
                            ),
                            // Food info
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      food.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      categoryName,
                                      style: const TextStyle(
                                          color: Color(0xFFE65100),
                                          fontSize: 12),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${food.price.toStringAsFixed(0)}đ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF2E7D32)),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            context
                                                .read<AppState>()
                                                .addToCart(food);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                    '${food.name} added to cart!'),
                                                duration: const Duration(
                                                    seconds: 1),
                                                backgroundColor:
                                                    const Color(0xFFE65100),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFE65100),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                          ),
                                          child: const Text('ADD TO CART',
                                              style: TextStyle(fontSize: 11)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
