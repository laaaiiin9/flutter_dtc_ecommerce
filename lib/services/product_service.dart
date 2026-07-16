// Service class handling product service operations.
import 'package:app/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  ProductService._privateConstructor();
  static final ProductService instance = ProductService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'products';

  Future<List<ProductModel>> getProducts() async {
    final snapshot = await _db.collection(_collection).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Stream<List<ProductModel>> streamProducts() {
    return _db
        .collection(_collection)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    final snapshot = await _db
        .collection(_collection)
        .where('categoryId', isEqualTo: categoryId)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final List<ProductModel> allProducts = await getProducts();
    if (query.trim().isEmpty) return allProducts;

    final lowerQuery = query.toLowerCase();
    return allProducts.where((product) {
      return product.name.toLowerCase().contains(lowerQuery) ||
          product.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
