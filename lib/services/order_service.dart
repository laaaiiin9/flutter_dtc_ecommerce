// Service class handling order service operations.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/models/cart_item_model.dart';
import 'package:app/models/inventory_model.dart';
import 'package:app/models/order_model.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/cart_service.dart';
import 'package:app/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService {
  OrderService._privateConstructor();
  static final OrderService instance = OrderService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = AppConstants.colOrders;

  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<OrderModel>> streamAllOrders() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final orderRef = _db.collection(_collection).doc(orderId);

    await _db.runTransaction((transaction) async {

      final orderSnapshot = await transaction.get(orderRef);
      if (!orderSnapshot.exists) throw Exception("Order not found");

      final order = OrderModel.fromMap(orderSnapshot.data()!, orderSnapshot.id);
      final prevStatus = order.status;

      if (prevStatus == newStatus) return;

      final Map<String, DocumentSnapshot<Map<String, dynamic>>>
      inventorySnapshots = {};
      final Map<String, DocumentSnapshot<Map<String, dynamic>>>
      productSnapshots = {};

      if ((newStatus == 'cancelled' && prevStatus != 'cancelled') ||
          (prevStatus == 'cancelled' && newStatus != 'cancelled')) {
        for (var item in order.items) {
          final invRef = _db.collection('inventory').doc(item.productId);
          inventorySnapshots[item.productId] = await transaction.get(invRef);
        }
      }

      if (newStatus == 'delivered' && prevStatus != 'delivered') {
        for (var item in order.items) {
          final prodRef = _db.collection('products').doc(item.productId);
          productSnapshots[item.productId] = await transaction.get(prodRef);
        }
      }

      transaction.update(orderRef, {
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (newStatus == 'cancelled' && prevStatus != 'cancelled') {
        for (var item in order.items) {
          final invRef = _db.collection('inventory').doc(item.productId);
          final invSnapshot = inventorySnapshots[item.productId]!;

          if (invSnapshot.exists && invSnapshot.data() != null) {
            final inv = InventoryModel.fromMap(
              invSnapshot.data()!,
              invSnapshot.id,
            );
            final int prevStock = inv.currentStock;
            final int newStock = prevStock + item.quantity;

            transaction.update(invRef, {
              'currentStock': newStock,
              'lastUpdated': FieldValue.serverTimestamp(),
            });

            final logRef = _db.collection('inventory_logs').doc();
            transaction.set(logRef, {
              'id': logRef.id,
              'productId': item.productId,
              'movementType': 'Return',
              'quantity': item.quantity,
              'previousStock': prevStock,
              'newStock': newStock,
              'reason': 'Order Cancelled - Restored Stock',
              'referenceNumber': order.id,
              'orderId': order.id,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }
      }

      if (prevStatus == 'cancelled' && newStatus != 'cancelled') {
        for (var item in order.items) {
          final invRef = _db.collection('inventory').doc(item.productId);
          final invSnapshot = inventorySnapshots[item.productId]!;

          if (invSnapshot.exists && invSnapshot.data() != null) {
            final inv = InventoryModel.fromMap(
              invSnapshot.data()!,
              invSnapshot.id,
            );
            final int prevStock = inv.currentStock;
            final int newStock = prevStock - item.quantity;

            transaction.update(invRef, {
              'currentStock': newStock,
              'lastUpdated': FieldValue.serverTimestamp(),
            });

            final logRef = _db.collection('inventory_logs').doc();
            transaction.set(logRef, {
              'id': logRef.id,
              'productId': item.productId,
              'movementType': 'Stock Out',
              'quantity': item.quantity,
              'previousStock': prevStock,
              'newStock': newStock,
              'reason': 'Order Reactivated',
              'referenceNumber': order.id,
              'orderId': order.id,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }
      }

      if (newStatus == 'delivered' && prevStatus != 'delivered') {
        for (var item in order.items) {
          final prodSnapshot = productSnapshots[item.productId]!;
          int warrantyPeriod = 12;

          if (prodSnapshot.exists && prodSnapshot.data() != null) {
            final prod = ProductModel.fromMap(
              prodSnapshot.data()!,
              prodSnapshot.id,
            );
            warrantyPeriod = prod.warrantyPeriodMonths;
          }

          final warrantyRef = _db.collection('warranties').doc();
          final now = DateTime.now();
          final expiration = now.add(Duration(days: warrantyPeriod * 30));

          transaction.set(warrantyRef, {
            'id': warrantyRef.id,
            'orderId': order.id,
            'productId': item.productId,
            'productName': item.productName,
            'userId': order.userId,
            'customerName': order.customerName,
            'purchaseDate': FieldValue.serverTimestamp(),
            'warrantyPeriodMonths': warrantyPeriod,
            'expirationDate': Timestamp.fromDate(expiration),
            'status': 'active',
          });
        }
      }
    });

    try {
      String title = "Order Update";
      String body =
          "Your order #${orderId.substring(0, 8).toUpperCase()} status is now: ${newStatus.toUpperCase()}.";

      if (newStatus == 'delivered') {
        body =
            "Your order #${orderId.substring(0, 8).toUpperCase()} has been delivered! Your warranty period is now active.";
      }

      final orderSnapshot = await orderRef.get();
      if (orderSnapshot.exists && orderSnapshot.data() != null) {
        final orderDetails = OrderModel.fromMap(
          orderSnapshot.data()!,
          orderSnapshot.id,
        );
        await NotificationService.instance.sendNotification(
          userId: orderDetails.userId,
          title: title,
          body: body,
          type: 'order_update',
        );
      }
    } catch (_) {}
  }

  Future<String> placeOrder({
    required String name,
    required String phone,
    required String address,
    required List<CartItemModel> items,
    required double totalAmount,
    required String paymentMethod,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User is not authenticated");

    final orderDocRef = _db.collection(_collection).doc();

    await _db.runTransaction((transaction) async {

      final Map<String, DocumentSnapshot<Map<String, dynamic>>>
      inventorySnapshots = {};
      for (var item in items) {
        final invRef = _db.collection('inventory').doc(item.productId);
        inventorySnapshots[item.productId] = await transaction.get(invRef);
      }

      final OrderModel order = OrderModel(
        id: orderDocRef.id,
        userId: user.uid,
        items: items,
        totalAmount: totalAmount,
        status: 'pending',
        shippingAddress: address,
        customerName: name,
        customerPhone: phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        paymentMethod: paymentMethod,
      );

      transaction.set(orderDocRef, order.toMap());

      for (var item in items) {
        final invRef = _db.collection('inventory').doc(item.productId);
        final invSnapshot = inventorySnapshots[item.productId]!;

        int prevStock = 0;
        int minStock = 5;
        int maxStock = 100;
        int reorderLvl = 8;

        if (invSnapshot.exists && invSnapshot.data() != null) {
          final inv = InventoryModel.fromMap(
            invSnapshot.data()!,
            invSnapshot.id,
          );
          prevStock = inv.currentStock;
          minStock = inv.minimumStock;
          maxStock = inv.maximumStock;
          reorderLvl = inv.reorderLevel;
        }

        final int newStock = prevStock - item.quantity;

        transaction.set(invRef, {
          'productId': item.productId,
          'currentStock': newStock,
          'minimumStock': minStock,
          'maximumStock': maxStock,
          'reorderLevel': reorderLvl,
          'lastUpdated': FieldValue.serverTimestamp(),
        });

        final logRef = _db.collection('inventory_logs').doc();
        transaction.set(logRef, {
          'id': logRef.id,
          'productId': item.productId,
          'movementType': 'Stock Out',
          'quantity': item.quantity,
          'previousStock': prevStock,
          'newStock': newStock,
          'reason': 'Customer Order Checkout',
          'referenceNumber': orderDocRef.id,
          'orderId': orderDocRef.id,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });

    CartService.instance.clearCart();

    return orderDocRef.id;
  }
}
