// Data model representing inventory log entity.
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryLogModel {
  final String id;
  final String productId;
  final String
  movementType;
  final int quantity;
  final int previousStock;
  final int newStock;
  final String reason;
  final String referenceNumber;
  final String? supplierId;
  final String? orderId;
  final String? adminId;
  final DateTime createdAt;

  InventoryLogModel({
    required this.id,
    required this.productId,
    required this.movementType,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.reason,
    required this.referenceNumber,
    this.supplierId,
    this.orderId,
    this.adminId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'movementType': movementType,
      'quantity': quantity,
      'previousStock': previousStock,
      'newStock': newStock,
      'reason': reason,
      'referenceNumber': referenceNumber,
      'supplierId': supplierId,
      'orderId': orderId,
      'adminId': adminId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory InventoryLogModel.fromMap(Map<String, dynamic> map, String docId) {
    return InventoryLogModel(
      id: docId,
      productId: map['productId'] ?? '',
      movementType: map['movementType'] ?? 'Adjustment',
      quantity: (map['quantity'] ?? 0).toInt(),
      previousStock: (map['previousStock'] ?? 0).toInt(),
      newStock: (map['newStock'] ?? 0).toInt(),
      reason: map['reason'] ?? '',
      referenceNumber: map['referenceNumber'] ?? '',
      supplierId: map['supplierId'],
      orderId: map['orderId'],
      adminId: map['adminId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
