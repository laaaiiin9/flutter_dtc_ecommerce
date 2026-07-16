// Service class handling supplier service operations.
import 'package:app/models/supplier_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SupplierService {
  SupplierService._privateConstructor();
  static final SupplierService instance = SupplierService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'suppliers';

  Stream<List<SupplierModel>> streamSuppliers() {
    return _db
        .collection(_collection)
        .orderBy('companyName')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SupplierModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addSupplier(SupplierModel supplier) async {
    await _db.collection(_collection).doc(supplier.id).set(supplier.toMap());
  }

  Future<void> updateSupplier(SupplierModel supplier) async {
    await _db.collection(_collection).doc(supplier.id).update(supplier.toMap());
  }

  Future<void> deleteSupplier(String supplierId) async {
    await _db.collection(_collection).doc(supplierId).delete();
  }
}
