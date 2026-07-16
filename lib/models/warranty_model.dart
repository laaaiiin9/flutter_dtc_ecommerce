// Data model representing warranty entity.
import 'package:cloud_firestore/cloud_firestore.dart';

class WarrantyModel {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final String userId;
  final String customerName;
  final DateTime purchaseDate;
  final int warrantyPeriodMonths;
  final DateTime expirationDate;
  final String status;

  WarrantyModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.userId,
    required this.customerName,
    required this.purchaseDate,
    required this.warrantyPeriodMonths,
    required this.expirationDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'productName': productName,
      'userId': userId,
      'customerName': customerName,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'warrantyPeriodMonths': warrantyPeriodMonths,
      'expirationDate': Timestamp.fromDate(expirationDate),
      'status': status,
    };
  }

  factory WarrantyModel.fromMap(Map<String, dynamic> map, String docId) {
    return WarrantyModel(
      id: docId,
      orderId: map['orderId'] ?? '',
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      userId: map['userId'] ?? '',
      customerName: map['customerName'] ?? '',
      purchaseDate:
          (map['purchaseDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      warrantyPeriodMonths: (map['warrantyPeriodMonths'] ?? 12).toInt(),
      expirationDate:
          (map['expirationDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'active',
    );
  }
}
