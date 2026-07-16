// Service class handling wishlist service operations.
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class WishlistService extends ChangeNotifier {
  WishlistService._privateConstructor() {

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _loadWishlistFromFirestore(user.uid);
      } else {
        _clearLocalWishlist();
      }
    });
  }

  static final WishlistService instance = WishlistService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<String> _wishlistedIds = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _wishlistSubscription;

  List<String> get wishlistedIds => List.unmodifiable(_wishlistedIds);

  void _loadWishlistFromFirestore(String uid) {
    _wishlistSubscription?.cancel();
    _wishlistSubscription = _db
        .collection('wishlists')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists && snapshot.data() != null) {
            final List<dynamic> ids = snapshot.data()!['productIds'] ?? [];
            _wishlistedIds.clear();
            _wishlistedIds.addAll(ids.cast<String>());
            notifyListeners();
          }
        });
  }

  void _clearLocalWishlist() {
    _wishlistSubscription?.cancel();
    _wishlistedIds.clear();
    notifyListeners();
  }

  Future<void> _saveWishlistToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _db.collection('wishlists').doc(user.uid).set({
        'productIds': _wishlistedIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error saving wishlist: $e");
    }
  }

  bool isWishlisted(String productId) {
    return _wishlistedIds.contains(productId);
  }

  void toggleWishlist(String productId) {
    if (_wishlistedIds.contains(productId)) {
      _wishlistedIds.remove(productId);
    } else {
      _wishlistedIds.add(productId);
    }
    notifyListeners();
    _saveWishlistToFirestore();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _wishlistSubscription?.cancel();
    super.dispose();
  }
}
