// UI screen for the product details feature.
import 'package:app/app/theme.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/models/product_model.dart';
import 'package:app/models/inventory_model.dart';
import 'package:app/models/review_model.dart';
import 'package:app/services/cart_service.dart';
import 'package:app/services/inventory_service.dart';
import 'package:app/services/review_service.dart';
import 'package:app/services/wishlist_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  int _activeImageIndex = 0;

  void _showReviewFormDialog(
    BuildContext context,
    String productId, {
    ReviewModel? existingReview,
  }) {
    final commentCtrl = TextEditingController(
      text: existingReview?.comment ?? '',
    );
    double selectedRating = existingReview?.rating ?? 5.0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existingReview != null ? 'Edit Review' : 'Write a Review',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starValue = index + 1.0;
                        return IconButton(
                          icon: Icon(
                            selectedRating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 32,
                          ),
                          onPressed: () {
                            setDialogState(() {
                              selectedRating = starValue;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentCtrl,
                      maxLines: 4,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Your Comment',
                        hintText: 'Share your feedback about the product...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final comment = commentCtrl.text.trim();
                    if (comment.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Comment cannot be empty.'),
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context);

                    final outerMessenger = ScaffoldMessenger.of(this.context);
                    try {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;

                      if (existingReview != null) {
                        final updated = ReviewModel(
                          id: existingReview.id,
                          productId: productId,
                          userId: user.uid,
                          userName: user.displayName ?? 'Anonymous User',
                          rating: selectedRating,
                          comment: comment,
                          createdAt: existingReview.createdAt,
                          updatedAt: DateTime.now(),
                        );
                        await ReviewService.instance.editReview(updated);
                      } else {
                        final added = ReviewModel(
                          id: '',
                          productId: productId,
                          userId: user.uid,
                          userName: user.displayName ?? 'Anonymous User',
                          rating: selectedRating,
                          comment: comment,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );
                        await ReviewService.instance.addReview(added);
                      }

                      if (mounted) {
                        outerMessenger.showSnackBar(
                          const SnackBar(
                            content: Text('Review saved successfully.'),
                          ),
                        );
                        setState(() {});
                      }
                    } catch (e) {
                      if (mounted) {
                        outerMessenger.showSnackBar(
                          SnackBar(content: Text('Failed: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleDeleteReview(String reviewId, String productId) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ReviewService.instance.deleteReview(reviewId, productId);
      messenger.showSnackBar(
        const SnackBar(content: Text('Review deleted successfully.')),
      );
      setState(() {});
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to delete review: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ProductModel? product =
        ModalRoute.of(context)?.settings.arguments as ProductModel?;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Product Details")),
        body: const Center(child: Text("Product details not found.")),
      );
    }

    final hasImages = product.images.isNotEmpty;

    return StreamBuilder<InventoryModel?>(
      stream: InventoryService.instance.streamInventory(product.id),
      builder: (context, snapshot) {
        final inventory = snapshot.data;

        final int currentStock = inventory?.currentStock ?? 0;
        final isOutOfStock = currentStock <= 0;

        if (_quantity > currentStock && currentStock > 0) {
          _quantity = currentStock;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(product.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              ListenableBuilder(
                listenable: WishlistService.instance,
                builder: (context, _) {
                  final wishlisted = WishlistService.instance.isWishlisted(
                    product.id,
                  );
                  return IconButton(
                    icon: Icon(
                      wishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: wishlisted ? Colors.red : null,
                    ),
                    onPressed: () {
                      if (FirebaseAuth.instance.currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Log in to add items to your wishlist.",
                            ),
                          ),
                        );
                        return;
                      }
                      WishlistService.instance.toggleWishlist(product.id);
                    },
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Stack(
                        children: [
                          Container(
                            height: 300,
                            width: double.infinity,
                            color: Colors.grey.shade100,
                            child: hasImages
                                ? PageView.builder(
                                    itemCount: product.images.length,
                                    onPageChanged: (index) {
                                      setState(() {
                                        _activeImageIndex = index;
                                      });
                                    },
                                    itemBuilder: (context, index) {
                                      return Image.network(
                                        product.images[index],
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  )
                                : Image.network(
                                    AppConstants.placeholderImage,
                                    fit: BoxFit.cover,
                                  ),
                          ),

                          if (hasImages && product.images.length > 1)
                            Positioned(
                              bottom: AppConstants.spacing16,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  product.images.length,
                                  (index) => Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _activeImageIndex == index
                                          ? theme.colorScheme.primary
                                          : Colors.white.withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.all(AppConstants.spacing20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spacing8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        product.rating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.amber,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppConstants.spacing8),

                            Row(
                              children: [
                                Text(
                                  "${AppConstants.currencySymbol}${product.price.toStringAsFixed(2)}",
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: theme.colorScheme.tertiary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isOutOfStock
                                        ? Colors.red.shade50
                                        : Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusSmall,
                                    ),
                                  ),
                                  child: Text(
                                    isOutOfStock
                                        ? "Out of Stock"
                                        : "In Stock ($currentStock)",
                                    style: TextStyle(
                                      color: isOutOfStock
                                          ? Colors.red
                                          : Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: AppConstants.spacing24),

                            Row(
                              children: [
                                if (product.brand.isNotEmpty) ...[
                                  Chip(
                                    label: Text("Brand: ${product.brand}"),
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (product.model.isNotEmpty) ...[
                                  Chip(
                                    label: Text("Model: ${product.model}"),
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppConstants.spacing8),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    color: theme.colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Warranty Coverage: ${product.warrantyPeriodMonths} Months",
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: AppConstants.spacing32),

                            Text(
                              "Description",
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppConstants.spacing8),
                            Text(
                              product.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: AppConstants.spacing24),

                            if (!isOutOfStock) ...[
                              Text(
                                "Quantity",
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppConstants.spacing12),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      if (_quantity > 1) {
                                        setState(() {
                                          _quantity--;
                                        });
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.remove, size: 20),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppConstants.spacing24,
                                    ),
                                    child: Text(
                                      _quantity.toString(),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      if (_quantity < currentStock) {
                                        setState(() {
                                          _quantity++;
                                        });
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.add, size: 20),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: AppConstants.spacing24),

                            if (product.specs.isNotEmpty) ...[
                              const Divider(height: 32),
                              Text(
                                "Specifications",
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              Table(
                                border: TableBorder.all(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(2),
                                },
                                children: product.specs.map((spec) {
                                  final unitStr = (spec['unit'] ?? '')
                                      .toString()
                                      .trim();
                                  return TableRow(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Text(
                                          spec['name'] ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Text(
                                          "${spec['value']}${unitStr.isNotEmpty ? ' $unitStr' : ''}",
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 24),
                            ],

                            const Divider(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Customer Reviews",
                                  style: theme.textTheme.titleMedium,
                                ),
                                FutureBuilder<bool>(
                                  future:
                                      FirebaseAuth.instance.currentUser == null
                                      ? Future.value(false)
                                      : ReviewService.instance.canUserReview(
                                          FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid,
                                          product.id,
                                        ),
                                  builder: (context, reviewSnap) {
                                    final canReview = reviewSnap.data ?? false;
                                    if (canReview) {
                                      return TextButton.icon(
                                        icon: const Icon(
                                          Icons.rate_review_rounded,
                                          size: 16,
                                        ),
                                        label: const Text("Write Review"),
                                        onPressed: () => _showReviewFormDialog(
                                          context,
                                          product.id,
                                        ),
                                      );
                                    }
                                    return const SizedBox();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            StreamBuilder<List<ReviewModel>>(
                              stream: ReviewService.instance
                                  .streamReviewsForProduct(product.id),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                final reviews = snapshot.data ?? [];
                                if (reviews.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 12.0,
                                    ),
                                    child: Text(
                                      "No reviews yet. Be the first to purchase and review this product!",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                  );
                                }
                                return ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: reviews.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final review = reviews[index];
                                    final isOwnReview =
                                        review.userId ==
                                        FirebaseAuth.instance.currentUser?.uid;
                                    return Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade200,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                review.userName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.star_rounded,
                                                    color: Colors.amber,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    review.rating
                                                        .toStringAsFixed(1),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            review.comment,
                                            style: const TextStyle(
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "${review.createdAt.year}-${review.createdAt.month.toString().padLeft(2, '0')}-${review.createdAt.day.toString().padLeft(2, '0')}",
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11,
                                                ),
                                              ),
                                              if (isOwnReview) ...[
                                                Row(
                                                  children: [
                                                    TextButton(
                                                      child: const Text(
                                                        "Edit",
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      onPressed: () =>
                                                          _showReviewFormDialog(
                                                            context,
                                                            product.id,
                                                            existingReview:
                                                                review,
                                                          ),
                                                    ),
                                                    TextButton(
                                                      child: const Text(
                                                        "Delete",
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      onPressed: () =>
                                                          _handleDeleteReview(
                                                            review.id,
                                                            product.id,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(AppConstants.spacing20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppConstants.radiusXLarge),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: AppButton(
                    label: isOutOfStock ? "Out of Stock" : "Add to Cart",
                    icon: Icons.shopping_cart_checkout_rounded,
                    onPressed: isOutOfStock
                        ? null
                        : () {

                            CartService.instance.addToCart(
                              product,
                              quantity: _quantity,
                              stockAvailable: currentStock,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Added $_quantity × ${product.name} to cart!",
                                ),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppTheme.primaryColor,
                              ),
                            );
                          },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
