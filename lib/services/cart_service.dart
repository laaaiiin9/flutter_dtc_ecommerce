// Service class handling cart service operations.
import 'dart:async';
import 'package:app/models/cart_item_model.dart';
import 'package:app/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class CartService extends ChangeNotifier {

  CartService._privateConstructor() {

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _loadCartFromFirestore(user.uid);
      } else {
        _clearLocalCart();
      }
    });
  }

  static final CartService instance = CartService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<CartItemModel> _items = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _cartSubscription;

  List<CartItemModel> get items => List.unmodifiable(_items);

  double get totalAmount => _items.fold(0.0, (acc, item) => acc + item.total);
  int get itemCount => _items.fold(0, (acc, item) => acc + item.quantity);

  void _loadCartFromFirestore(String uid) {
    _cartSubscription?.cancel();
    _cartSubscription = _db.collection('carts').doc(uid).snapshots().listen((
      snapshot,
    ) {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        final List<dynamic> itemsList = data['items'] ?? [];
        _items.clear();
        for (var itemMap in itemsList) {
          try {
            _items.add(
              CartItemModel.fromMap(Map<String, dynamic>.from(itemMap)),
            );
          } catch (e) {
            debugPrint("Error parsing cart item: $e");
          }
        }
        notifyListeners();
      }
    });
  }

  Future<void> _saveCartToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final cartData = {
        'items': _items.map((item) => item.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _db.collection('carts').doc(user.uid).set(cartData);
    } catch (e) {
      debugPrint("Error saving cart to Firestore: $e");
    }
  }

  void _clearLocalCart() {
    _cartSubscription?.cancel();
    _items.clear();
    notifyListeners();
  }

  void addToCart(
    ProductModel product, {
    int quantity = 1,
    required int stockAvailable,
  }) {
    final index = _items.indexWhere((item) => item.productId == product.id);
    if (index >= 0) {

      if (_items[index].quantity + quantity <= stockAvailable) {
        _items[index].quantity += quantity;
      }
    } else {
      _items.add(
        CartItemModel(
          productId: product.id,
          productName: product.name,
          productPrice: product.price,
          productImage: product.images.isNotEmpty ? product.images[0] : '',
          quantity: quantity,
          stockAvailable: stockAvailable,
        ),
      );
    }
    notifyListeners();
    _saveCartToFirestore();
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else if (quantity <= _items[index].stockAvailable) {
        _items[index].quantity = quantity;
      }
      notifyListeners();
      _saveCartToFirestore();
    }
  }

  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();
    _saveCartToFirestore();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCartToFirestore();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cartSubscription?.cancel();
    super.dispose();
  }
}
