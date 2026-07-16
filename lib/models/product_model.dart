// Data model representing product entity.
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String categoryId;
  final String brandId;
  final String brand;
  final String model;
  final List<String> images;
  final int warrantyPeriodMonths;
  final String status;
  final double
  rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isBestSeller;
  final DateTime createdAt;
  final List<Map<String, dynamic>>
  specs;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.brandId,
    required this.brand,
    required this.model,
    required this.images,
    required this.warrantyPeriodMonths,
    required this.status,
    required this.rating,
    this.reviewCount = 0,
    required this.isFeatured,
    required this.isBestSeller,
    required this.createdAt,
    this.specs = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'categoryId': categoryId,
      'brandId': brandId,
      'brand': brand,
      'model': model,
      'images': images,
      'warrantyPeriodMonths': warrantyPeriodMonths,
      'status': status,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFeatured': isFeatured,
      'isBestSeller': isBestSeller,
      'createdAt': Timestamp.fromDate(createdAt),
      'specs': specs,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      categoryId: map['categoryId'] ?? '',
      brandId: map['brandId'] ?? '',
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      warrantyPeriodMonths: (map['warrantyPeriodMonths'] ?? 12).toInt(),
      status: map['status'] ?? 'active',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0).toInt(),
      isFeatured: map['isFeatured'] ?? false,
      isBestSeller: map['isBestSeller'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      specs: List<Map<String, dynamic>>.from(
        (map['specs'] as List<dynamic>?)?.map(
              (x) => Map<String, dynamic>.from(x),
            ) ??
            [],
      ),
    );
  }
}
