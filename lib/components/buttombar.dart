import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../Drwaer/profile.dart';
import '../home/Cart.dart';
import '../home/FavoritesPage.dart';
import '../home/orederhistory.dart';

class BottomBar extends StatefulWidget {
  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  int cartItemCount = 0;
  int selectedIndex = -1; // No item selected initially

  void _listenToCartChanges() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final cart = snapshot.data()?['cart'] as List<dynamic>? ?? [];
        setState(() {
          cartItemCount = cart.fold(0, (sum, item) => sum + (item['quantity'] as int? ?? 1));
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _listenToCartChanges();
  }

  Widget buildNavIcon({
    required int index,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool showBadge = false,
  }) {
    final bool isSelected = selectedIndex == index;
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.all(isSelected ? 6 : 4),
      child: Tooltip(
        message: tooltip,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: AnimatedScale(
                scale: isSelected ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  icon,
                  color: isSelected
                      ? theme.colorScheme.secondary
                      : theme.iconTheme.color?.withOpacity(0.8),
                ),
              ),
              onPressed: () {
                setState(() => selectedIndex = index);
                onTap();
              },
            ),
            if (showBadge && cartItemCount > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.cardColor,
                      width: 1.5,
                    ),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Center(
                    child: Text(
                      cartItemCount > 9 ? '9+' : '$cartItemCount',
                      style: TextStyle(
                        color: theme.colorScheme.onError,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(45)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.bottomAppBarTheme.color ?? theme.cardColor,
              theme.colorScheme.surfaceVariant,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: BottomAppBar(
          color: Colors.transparent,
          elevation: 0,
          height: 70,
          notchMargin: 8,
          shape: const CircularNotchedRectangle(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildNavIcon(
                  index: 0,
                  icon: Icons.person_outlined,
                  tooltip: 'Profile',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) =>  ProfilePage()));
                  },
                ),
                buildNavIcon(
                  index: 1,
                  icon: Icons.receipt_long_outlined,
                  tooltip: 'Orders',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryPage()));
                  },
                ),
                const SizedBox(width: 24), // Space for center button
                buildNavIcon(
                  index: 2,
                  icon: Icons.shopping_cart_outlined,
                  tooltip: 'Cart',
                  showBadge: true,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()));
                  },
                ),
                buildNavIcon(
                  index: 3,
                  icon: Icons.favorite_outline,
                  tooltip: 'Favorites',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}