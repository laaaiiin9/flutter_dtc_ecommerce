// Service class handling warranty service operations.
import 'package:app/models/warranty_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WarrantyService {
  WarrantyService._privateConstructor();
  static final WarrantyService instance = WarrantyService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'warranties';

  Stream<List<WarrantyModel>> streamAllWarranties() {
    return _db
        .collection(_collection)
        .orderBy('expirationDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WarrantyModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<WarrantyModel>> streamUserWarranties(String userId) {
    return _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WarrantyModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> registerWarranty({
    required String orderId,
    required String productId,
    required String productName,
    required String userId,
    required String customerName,
    required int warrantyPeriodMonths,
  }) async {
    final docRef = _db.collection(_collection).doc();
    final now = DateTime.now();
    final expiration = now.add(Duration(days: warrantyPeriodMonths * 30));

    final warranty = WarrantyModel(
      id: docRef.id,
      orderId: orderId,
      productId: productId,
      productName: productName,
      userId: userId,
      customerName: customerName,
      purchaseDate: now,
      warrantyPeriodMonths: warrantyPeriodMonths,
      expirationDate: expiration,
      status: 'active',
    );

    await docRef.set(warranty.toMap());
  }
}
