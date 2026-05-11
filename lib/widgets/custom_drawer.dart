import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store/app_state.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.userLogin;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE65100), Color(0xFFFF8F00)],
              ),
            ),
            accountName: Text(
              user?.displayName ?? user?.email?.split('@').first ?? 'User',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user?.email?.isNotEmpty == true
                        ? user!.email![0].toUpperCase()
                        : 'U'),
                style: const TextStyle(
                    fontSize: 28,
                    color: Color(0xFFE65100),
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          // Drawer items
          ListTile(
            leading: const Icon(Icons.home_outlined, color: Color(0xFFE65100)),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              context.go('/cuisine');
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.shopping_cart_outlined, color: Color(0xFFE65100)),
            title: const Text('Cart'),
            trailing: appState.cartCount > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE65100),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${appState.cartCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  )
                : null,
            onTap: () {
              Navigator.pop(context);
              context.push('/cart');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              await context.read<AppState>().logout();
              if (context.mounted) context.go('/login');
            },
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Food Order App v1.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
