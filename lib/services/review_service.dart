// Service class handling review service operations.
import 'package:app/models/review_model.dart';
import 'package:app/models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewService {
  ReviewService._privateConstructor();
  static final ReviewService instance = ReviewService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'reviews';

  Stream<List<ReviewModel>> streamReviewsForProduct(String productId) {
    return _db
        .collection(_collection)
        .where('productId', isEqualTo: productId)

        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<ReviewModel?> getUserReviewForProduct(
    String userId,
    String productId,
  ) async {
    final snapshot = await _db
        .collection(_collection)
        .where('productId', isEqualTo: productId)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return ReviewModel.fromMap(
        snapshot.docs.first.data(),
        snapshot.docs.first.id,
      );
    }
    return null;
  }

  Future<bool> canUserReview(String userId, String productId) async {

    final existingReview = await getUserReviewForProduct(userId, productId);
    if (existingReview != null) return false;

    final ordersSnapshot = await _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'delivered')
        .get();

    for (var doc in ordersSnapshot.docs) {
      final order = OrderModel.fromMap(doc.data(), doc.id);
      final hasProduct = order.items.any((item) => item.productId == productId);
      if (hasProduct) return true;
    }

    return false;
  }

  Future<void> addReview(ReviewModel review) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid != review.userId) {
      throw Exception("Authentication required to review products.");
    }

    if (review.comment.trim().isEmpty) {
      throw Exception("Review comment cannot be empty.");
    }

    if (review.comment.length > 500) {
      throw Exception("Review comment cannot exceed 500 characters.");
    }

    if (review.rating < 1.0 || review.rating > 5.0) {
      throw Exception("Rating must be between 1.0 and 5.0.");
    }

    final existing = await getUserReviewForProduct(
      review.userId,
      review.productId,
    );
    if (existing != null) {
      throw Exception("You have already reviewed this product.");
    }

    final allowed = await canUserReview(review.userId, review.productId);
    if (!allowed) {
      throw Exception(
        "You must purchase and receive the product before leaving a review.",
      );
    }

    await _db.runTransaction((transaction) async {
      final reviewRef = _db.collection(_collection).doc();
      final productRef = _db.collection('products').doc(review.productId);

      final productSnap = await transaction.get(productRef);

      transaction.set(reviewRef, review.toMap());

      if (productSnap.exists) {
        final currentData = productSnap.data() ?? {};
        final double currentRating = (currentData['rating'] ?? 0.0).toDouble();
        final int currentCount = (currentData['reviewCount'] ?? 0).toInt();

        final int newCount = currentCount + 1;
        final double newAverage =
            (currentRating * currentCount + review.rating) / newCount;

        transaction.update(productRef, {
          'rating': double.parse(newAverage.toStringAsFixed(2)),
          'reviewCount': FieldValue.increment(1),
        });
      }
    });
  }

  Future<void> editReview(ReviewModel review) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid != review.userId) {
      throw Exception("Access denied: Ownership validation failed.");
    }

    if (review.comment.trim().isEmpty) {
      throw Exception("Review comment cannot be empty.");
    }

    if (review.comment.length > 500) {
      throw Exception("Review comment cannot exceed 500 characters.");
    }

    if (review.rating < 1.0 || review.rating > 5.0) {
      throw Exception("Rating must be between 1.0 and 5.0.");
    }

    final reviewRef = _db.collection(_collection).doc(review.id);

    await _db.runTransaction((transaction) async {
      final productRef = _db.collection('products').doc(review.productId);

      final oldReviewSnap = await transaction.get(reviewRef);
      if (!oldReviewSnap.exists) throw Exception("Review not found");
      final oldReview = ReviewModel.fromMap(
        oldReviewSnap.data()!,
        oldReviewSnap.id,
      );
      final productSnap = await transaction.get(productRef);

      transaction.update(reviewRef, {
        'comment': review.comment,
        'rating': review.rating,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (productSnap.exists) {
        final currentData = productSnap.data() ?? {};
        final double currentRating = (currentData['rating'] ?? 0.0).toDouble();
        final int currentCount = (currentData['reviewCount'] ?? 1).toInt();

        final double newAverage = currentCount > 1
            ? (currentRating * currentCount -
                      oldReview.rating +
                      review.rating) /
                  currentCount
            : review.rating;

        transaction.update(productRef, {
          'rating': double.parse(newAverage.toStringAsFixed(2)),

        });
      }
    });
  }

  Future<void> deleteReview(
    String reviewId,
    String productId, {
    bool isAdminAction = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("Authentication required.");

    final reviewRef = _db.collection(_collection).doc(reviewId);

    await _db.runTransaction((transaction) async {
      final productRef = _db.collection('products').doc(productId);

      final reviewSnap = await transaction.get(reviewRef);
      if (!reviewSnap.exists) return;

      final oldReview = ReviewModel.fromMap(reviewSnap.data()!, reviewSnap.id);
      if (!isAdminAction && oldReview.userId != user.uid) {
        throw Exception("Access denied: Cannot delete other users' reviews.");
      }
      final productSnap = await transaction.get(productRef);

      transaction.delete(reviewRef);

      if (productSnap.exists) {
        final currentData = productSnap.data() ?? {};
        final double currentRating = (currentData['rating'] ?? 0.0).toDouble();
        final int currentCount = (currentData['reviewCount'] ?? 1).toInt();

        final int newCount = (currentCount - 1).clamp(0, 999999);
        final double newAverage = newCount == 0
            ? 0.0
            : (currentRating * currentCount - oldReview.rating) / newCount;

        transaction.update(productRef, {
          'rating': double.parse(newAverage.toStringAsFixed(2)),
          'reviewCount': FieldValue.increment(-1),
        });
      }
    });
  }
}
