// Service class handling category service operations.
import 'package:app/models/category_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryService {
  CategoryService._privateConstructor();
  static final CategoryService instance = CategoryService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'categories';

  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await _db.collection(_collection).get();

    if (snapshot.docs.isEmpty) {
      await seedCategories();
      final freshSnapshot = await _db.collection(_collection).get();
      return freshSnapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
    }

    return snapshot.docs
        .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> seedCategories() async {
    final List<CategoryModel> defaultCategories = [
      CategoryModel(
        id: 'appliances',
        name: 'Home Appliances',
        imageUrl:
            'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?q=80&w=600&auto=format&fit=crop',
        slug: 'home-appliances',
      ),
      CategoryModel(
        id: 'furniture',
        name: 'Premium Furniture',
        imageUrl:
            'https://images.unsplash.com/photo-1524758631624-e2822e304c36?q=80&w=600&auto=format&fit=crop',
        slug: 'premium-furniture',
      ),
      CategoryModel(
        id: 'smarthome',
        name: 'Smart Home IoT',
        imageUrl:
            'https://images.unsplash.com/photo-1558002038-1055907df827?q=80&w=600&auto=format&fit=crop',
        slug: 'smart-home',
      ),
      CategoryModel(
        id: 'decor',
        name: 'Decor & Lighting',
        imageUrl:
            'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?q=80&w=600&auto=format&fit=crop',
        slug: 'decor-lighting',
      ),
    ];

    final WriteBatch batch = _db.batch();
    for (var cat in defaultCategories) {
      final docRef = _db.collection(_collection).doc(cat.id);
      batch.set(docRef, cat.toMap());
    }
    await batch.commit();
  }
}
