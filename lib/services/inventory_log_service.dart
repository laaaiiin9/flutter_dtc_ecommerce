// Service class handling inventory log service operations.
import 'package:app/models/inventory_log_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryLogService {
  InventoryLogService._privateConstructor();
  static final InventoryLogService instance =
      InventoryLogService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'inventory_logs';

  Stream<List<InventoryLogModel>> streamLogsForProduct(String productId) {
    return _db
        .collection(_collection)
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => InventoryLogModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<InventoryLogModel>> streamAllLogs() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => InventoryLogModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> logMovement({
    required String productId,
    required String movementType,
    required int quantity,
    required int previousStock,
    required int newStock,
    required String reason,
    required String referenceNumber,
    String? supplierId,
    String? orderId,
    String? adminId,
  }) async {
    final docRef = _db.collection(_collection).doc();
    final log = InventoryLogModel(
      id: docRef.id,
      productId: productId,
      movementType: movementType,
      quantity: quantity,
      previousStock: previousStock,
      newStock: newStock,
      reason: reason,
      referenceNumber: referenceNumber,
      supplierId: supplierId,
      orderId: orderId,
      adminId: adminId,
      createdAt: DateTime.now(),
    );
    await docRef.set(log.toMap());
  }
}
