// Service class handling purchase order service operations.
import 'package:app/models/purchase_order_model.dart';
import 'package:app/models/inventory_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PurchaseOrderService {
  PurchaseOrderService._privateConstructor();
  static final PurchaseOrderService instance =
      PurchaseOrderService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'purchase_orders';

  Stream<List<PurchaseOrderModel>> streamPurchaseOrders() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PurchaseOrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createPurchaseOrder(PurchaseOrderModel po) async {
    await _db.collection(_collection).doc(po.id).set(po.toMap());
  }

  Future<void> cancelPurchaseOrder(String poId) async {
    await _db.collection(_collection).doc(poId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> receiveDelivery(String poId) async {
    final docRef = _db.collection(_collection).doc(poId);

    try {
      await _db.runTransaction((transaction) async {
        try {

          final poSnapshot = await transaction.get(docRef);
          if (!poSnapshot.exists) throw Exception("Purchase Order not found");

          final po = PurchaseOrderModel.fromMap(
            poSnapshot.data()!,
            poSnapshot.id,
          );
          if (po.status == 'received')
            throw Exception("Order already received");

          final adminId = FirebaseAuth.instance.currentUser?.uid;

          final Map<String, DocumentSnapshot<Map<String, dynamic>>>
          inventorySnapshots = {};
          for (var item in po.items) {
            final invRef = _db.collection('inventory').doc(item.productId);
            inventorySnapshots[item.productId] = await transaction.get(invRef);
          }

          transaction.update(docRef, {
            'status': 'received',
            'updatedAt': FieldValue.serverTimestamp(),
          });

          for (var item in po.items) {
            final invSnapshot = inventorySnapshots[item.productId]!;
            final invRef = _db.collection('inventory').doc(item.productId);

            int prevStock = 0;
            int minStock = 5;
            int maxStock = 100;
            int reorderLvl = 8;

            if (invSnapshot.exists && invSnapshot.data() != null) {
              final inv = InventoryModel.fromMap(
                invSnapshot.data()!,
                invSnapshot.id,
              );
              prevStock = inv.currentStock;
              minStock = inv.minimumStock;
              maxStock = inv.maximumStock;
              reorderLvl = inv.reorderLevel;
            }

            final int newStock = prevStock + item.quantityRequested;

            transaction.set(invRef, {
              'productId': item.productId,
              'currentStock': newStock,
              'minimumStock': minStock,
              'maximumStock': maxStock,
              'reorderLevel': reorderLvl,
              'lastUpdated': FieldValue.serverTimestamp(),
            });

            final logRef = _db.collection('inventory_logs').doc();
            transaction.set(logRef, {
              'id': logRef.id,
              'productId': item.productId,
              'movementType': 'Stock In',
              'quantity': item.quantityRequested,
              'previousStock': prevStock,
              'newStock': newStock,
              'reason': 'Purchase Order Delivery Fulfill',
              'referenceNumber': po.id,
              'supplierId': po.supplierId,
              'adminId': adminId,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        } catch (innerError) {
          rethrow;
        }
      });
    } catch (outerError) {
      rethrow;
    }
  }
}
