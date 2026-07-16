// Service class handling brand service operations.
import 'package:app/models/brand_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BrandService {
  BrandService._privateConstructor();
  static final BrandService instance = BrandService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'brands';

  Stream<List<BrandModel>> streamBrands() {
    return _db
        .collection(_collection)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BrandModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<List<BrandModel>> getBrands() async {
    final snapshot = await _db.collection(_collection).orderBy('name').get();
    return snapshot.docs
        .map((doc) => BrandModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> createBrand(BrandModel brand) async {
    final docRef = _db.collection(_collection).doc(brand.id);
    await docRef.set(brand.toMap());
  }

  Future<void> updateBrand(BrandModel brand) async {
    await _db.collection(_collection).doc(brand.id).update(brand.toMap());
  }

  Future<void> deleteBrand(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}
