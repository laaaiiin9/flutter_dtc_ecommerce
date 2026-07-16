// Service class handling inventory service operations.
import 'package:app/models/inventory_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryService {
  InventoryService._privateConstructor();
  static final InventoryService instance =
      InventoryService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'inventory';

  Stream<InventoryModel?> streamInventory(String productId) {
    return _db.collection(_collection).doc(productId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return InventoryModel.fromMap(doc.data()!, doc.id);
    });
  }

  Future<InventoryModel> getInventory(String productId) async {
    final doc = await _db.collection(_collection).doc(productId).get();
    if (!doc.exists || doc.data() == null) {

      final defaultInv = InventoryModel(
        productId: productId,
        currentStock: 0,
        minimumStock: 5,
        maximumStock: 100,
        reorderLevel: 8,
        lastUpdated: DateTime.now(),
      );
      await _db.collection(_collection).doc(productId).set(defaultInv.toMap());
      return defaultInv;
    }
    return InventoryModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<InventoryModel>> getAllInventory() async {
    final snapshot = await _db.collection(_collection).get();
    return snapshot.docs
        .map((doc) => InventoryModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> updateThresholds({
    required String productId,
    required int minimumStock,
    required int maximumStock,
    required int reorderLevel,
  }) async {
    await _db.collection(_collection).doc(productId).update({
      'minimumStock': minimumStock,
      'maximumStock': maximumStock,
      'reorderLevel': reorderLevel,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }
}
