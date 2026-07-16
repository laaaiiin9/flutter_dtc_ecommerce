// Data model representing inventory entity.
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryModel {
  final String productId;
  final int currentStock;
  final int minimumStock;
  final int maximumStock;
  final int reorderLevel;
  final DateTime lastUpdated;

  InventoryModel({
    required this.productId,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    required this.reorderLevel,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'currentStock': currentStock,
      'minimumStock': minimumStock,
      'maximumStock': maximumStock,
      'reorderLevel': reorderLevel,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  factory InventoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return InventoryModel(
      productId: docId,
      currentStock: (map['currentStock'] ?? 0).toInt(),
      minimumStock: (map['minimumStock'] ?? 0).toInt(),
      maximumStock: (map['maximumStock'] ?? 100).toInt(),
      reorderLevel: (map['reorderLevel'] ?? 5).toInt(),
      lastUpdated:
          (map['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
