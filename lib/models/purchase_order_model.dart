// Data model representing purchase order entity.
import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseOrderItem {
  final String productId;
  final String productName;
  final String sku;
  final int quantityRequested;
  final int quantityReceived;

  PurchaseOrderItem({
    required this.productId,
    required this.productName,
    required this.sku,
    required this.quantityRequested,
    required this.quantityReceived,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'sku': sku,
      'quantityRequested': quantityRequested,
      'quantityReceived': quantityReceived,
    };
  }

  factory PurchaseOrderItem.fromMap(Map<String, dynamic> map) {
    return PurchaseOrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      sku: map['sku'] ?? '',
      quantityRequested: (map['quantityRequested'] ?? 0).toInt(),
      quantityReceived: (map['quantityReceived'] ?? 0).toInt(),
    );
  }
}

class PurchaseOrderModel {
  final String id;
  final String supplierId;
  final String supplierName;
  final List<PurchaseOrderItem> items;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  PurchaseOrderModel({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.items,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'items': items.map((e) => e.toMap()).toList(),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory PurchaseOrderModel.fromMap(Map<String, dynamic> map, String docId) {
    return PurchaseOrderModel(
      id: docId,
      supplierId: map['supplierId'] ?? '',
      supplierName: map['supplierName'] ?? '',
      items:
          (map['items'] as List<dynamic>?)
              ?.map(
                (e) => PurchaseOrderItem.fromMap(Map<String, dynamic>.from(e)),
              )
              .toList() ??
          [],
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
