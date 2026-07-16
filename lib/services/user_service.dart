// Service class handling user service operations.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/models/address_model.dart';
import 'package:app/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {

  UserService._privateConstructor();
  static final UserService instance = UserService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _db.collection(AppConstants.colUsers).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<UserModel?> streamUser(String uid) {
    return _db.collection(AppConstants.colUsers).doc(uid).snapshots().map((
      doc,
    ) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  Future<void> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    final Map<String, dynamic> data = {
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };

    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (photoUrl != null) data['photoUrl'] = photoUrl;

    await _db.collection(AppConstants.colUsers).doc(uid).update(data);
  }

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _db
        .collection(AppConstants.colUsers)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
  }

  Future<List<AddressModel>> getAddresses(String uid) async {
    final snapshot = await _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .collection(AppConstants.colAddresses)
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => AddressModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> addAddress(String uid, AddressModel address) async {
    final docRef = _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .collection(AppConstants.colAddresses)
        .doc(address.id.isEmpty ? null : address.id);

    await docRef.set(address.toMap());
  }

  Future<void> updateAddress(String uid, AddressModel address) async {
    await _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .collection(AppConstants.colAddresses)
        .doc(address.id)
        .update(address.toMap());
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    await _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .collection(AppConstants.colAddresses)
        .doc(addressId)
        .delete();
  }

  Future<void> setDefaultAddress(String uid, String addressId) async {
    final snapshot = await _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .collection(AppConstants.colAddresses)
        .get();

    final batch = _db.batch();

    for (final doc in snapshot.docs) {
      final isDefault = doc.id == addressId;
      batch.update(doc.reference, {'isDefault': isDefault});
    }

    await batch.commit();
  }
}
