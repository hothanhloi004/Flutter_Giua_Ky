import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ─── Models ──────────────────────────────────────────────────────────────────

class FoodCategory {
  final String id;
  final String name;
  final String emoji;

  FoodCategory({required this.id, required this.name, required this.emoji});
}

class FoodItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String restaurant;

  FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.restaurant,
  });
}

class CartItem {
  final FoodItem food;
  int quantity;

  CartItem({required this.food, this.quantity = 1});
}

// ─── AppState ─────────────────────────────────────────────────────────────────

class AppState extends ChangeNotifier {
  // ── Auth state ──
  User? userLogin;

  AppState() {
    // Tự động lấy user đang đăng nhập khi khởi tạo App
    userLogin = FirebaseAuth.instance.currentUser;
  }

  // ── Error message ──
  String? errorMessage;

  // ── Categories (hardcoded) ──
  final List<FoodCategory> categories = [
    FoodCategory(id: 'chinese', name: 'Chinese', emoji: '🍜'),
    FoodCategory(id: 'south_indian', name: 'South Indian', emoji: '🍛'),
    FoodCategory(id: 'beverages', name: 'Beverages', emoji: '🥤'),
    FoodCategory(id: 'north_indian', name: 'North Indian', emoji: '🍲'),
  ];

  // ── Foods (hardcoded) ──
  final List<FoodItem> foods = [
    // Chinese
    FoodItem(
      id: 'c1',
      name: 'Kung Pao Chicken',
      category: 'chinese',
      price: 120000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4e/Kung-pao-shanghai.jpg/640px-Kung-pao-shanghai.jpg',
      restaurant: 'Dragon Palace',
    ),
    FoodItem(
      id: 'c2',
      name: 'Fried Rice',
      category: 'chinese',
      price: 90000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/42/Fried_rice_-_Evan_Swigart.jpg/640px-Fried_rice_-_Evan_Swigart.jpg',
      restaurant: 'Dragon Palace',
    ),
    FoodItem(
      id: 'c3',
      name: 'Spring Rolls',
      category: 'chinese',
      price: 70000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/55/Spring_roll_2.jpg/640px-Spring_roll_2.jpg',
      restaurant: 'Dragon Palace',
    ),
    // South Indian
    FoodItem(
      id: 's1',
      name: 'Masala Dosa',
      category: 'south_indian',
      price: 80000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8a/Plain_dosa_with_chutney.jpg/640px-Plain_dosa_with_chutney.jpg',
      restaurant: 'Spice Garden',
    ),
    FoodItem(
      id: 's2',
      name: 'Idli Sambar',
      category: 'south_indian',
      price: 60000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d4/Idli_sambar%2C_Adyar_Ananda_Bhavan.jpg/640px-Idli_sambar%2C_Adyar_Ananda_Bhavan.jpg',
      restaurant: 'Spice Garden',
    ),
    FoodItem(
      id: 's3',
      name: 'Vada',
      category: 'south_indian',
      price: 50000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7f/Medhu_Vadai.jpg/640px-Medhu_Vadai.jpg',
      restaurant: 'Spice Garden',
    ),
    // Beverages
    FoodItem(
      id: 'b1',
      name: 'Mango Lassi',
      category: 'beverages',
      price: 55000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d0/Mango_lassi_in_a_glass%2C_July_2023.jpg/640px-Mango_lassi_in_a_glass%2C_July_2023.jpg',
      restaurant: 'Fresh Sips',
    ),
    FoodItem(
      id: 'b2',
      name: 'Cold Coffee',
      category: 'beverages',
      price: 65000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/45/A_small_cup_of_coffee.JPG/640px-A_small_cup_of_coffee.JPG',
      restaurant: 'Fresh Sips',
    ),
    FoodItem(
      id: 'b3',
      name: 'Fresh Lime Soda',
      category: 'beverages',
      price: 40000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/81/Lemon_soda.jpg/640px-Lemon_soda.jpg',
      restaurant: 'Fresh Sips',
    ),
    // North Indian
    FoodItem(
      id: 'n1',
      name: 'Butter Chicken',
      category: 'north_indian',
      price: 150000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/94/Chicken_makhani.jpg/640px-Chicken_makhani.jpg',
      restaurant: 'Punjabi Dhaba',
    ),
    FoodItem(
      id: 'n2',
      name: 'Dal Makhani',
      category: 'north_indian',
      price: 100000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Dal_makhani_at_Moti_Mahal.jpg/640px-Dal_makhani_at_Moti_Mahal.jpg',
      restaurant: 'Punjabi Dhaba',
    ),
    FoodItem(
      id: 'n3',
      name: 'Paneer Tikka',
      category: 'north_indian',
      price: 130000.0,
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f5/Paneer_tikka.jpg/640px-Paneer_tikka.jpg',
      restaurant: 'Punjabi Dhaba',
    ),
  ];

  // ── Cart ──
  final List<CartItem> cart = [];

  // ────────────────────────────── Cart helpers ──────────────────────────────

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);

  double get itemsTotal =>
      cart.fold(0.0, (sum, item) => sum + item.food.price * item.quantity);

  double get discount => cart.isEmpty ? 0 : 18000.0;

  double get taxes => (itemsTotal - discount) * 0.08;

  double get deliveryCharges => cart.isEmpty ? 0 : 30000.0;

  double get totalPay => itemsTotal - discount + taxes + deliveryCharges;

  // ────────────────────────────── Cart actions ──────────────────────────────

  void addToCart(FoodItem food) {
    final index = cart.indexWhere((item) => item.food.id == food.id);
    if (index >= 0) {
      cart[index].quantity++;
    } else {
      cart.add(CartItem(food: food));
    }
    notifyListeners();
  }

  void updateCart(FoodItem food, int quantity) {
    final index = cart.indexWhere((item) => item.food.id == food.id);
    if (index >= 0) {
      if (quantity <= 0) {
        cart.removeAt(index);
      } else {
        cart[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  // ────────────────────────────── Auth actions ──────────────────────────────

  Future<bool> createAccount(
      String email, String password, String fullName) async {
    try {
      errorMessage = null;
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      // Save user profile to Firestore (with 5s timeout)
      try {
        await FirebaseFirestore.instance
            .collection('USERS')
            .doc(credential.user!.uid)
            .set({
          'email': email.trim(),
          'fullName': fullName.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint("Firestore Error: $e");
        // Vẫn tiếp tục nếu chỉ lỗi Firestore lưu profile
      }
      userLogin = credential.user;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = "Error occurred: $e";
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      errorMessage = null;
      final credential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      userLogin = credential.user;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
    userLogin = null;
    clearCart();
    notifyListeners();
  }

  Future<bool> loginWithGoogle() async {
    try {
      errorMessage = null;
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        // User cancelled
        return false;
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      // Save to Firestore if new user
      final doc = await FirebaseFirestore.instance
          .collection('USERS')
          .doc(userCredential.user!.uid)
          .get();
      if (!doc.exists) {
        await FirebaseFirestore.instance
            .collection('USERS')
            .doc(userCredential.user!.uid)
            .set({
          'email': userCredential.user!.email ?? '',
          'fullName': userCredential.user!.displayName ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      userLogin = userCredential.user;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
