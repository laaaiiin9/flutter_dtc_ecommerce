// Data model representing cart item entity.
class CartItemModel {
  final String productId;
  final String productName;
  final double productPrice;
  final String productImage;
  int quantity;
  final int stockAvailable;

  CartItemModel({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.productImage,
    required this.quantity,
    required this.stockAvailable,
  });

  double get total => productPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productPrice': productPrice,
      'productImage': productImage,
      'quantity': quantity,
      'stockAvailable': stockAvailable,
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productPrice: (map['productPrice'] ?? 0.0).toDouble(),
      productImage: map['productImage'] ?? '',
      quantity: (map['quantity'] ?? 1).toInt(),
      stockAvailable: (map['stockAvailable'] ?? 0).toInt(),
    );
  }
}
