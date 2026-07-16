// UI screen for the wishlist feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/core/widgets/product_card.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/wishlist_service.dart';
import 'package:flutter/material.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Wishlist"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: WishlistService.instance,
        builder: (context, _) {
          final wishlistedIds = WishlistService.instance.wishlistedIds;

          if (wishlistedIds.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: "Wishlist is Empty",
              subtitle: "Save your favorite premium items here for later.",
            );
          }

          return FutureBuilder<List<ProductModel>>(
            future: ProductService.instance.getProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingIndicator();
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return const Center(
                  child: Text("Error loading wishlist items."),
                );
              }

              final products = snapshot.data!
                  .where((p) => wishlistedIds.contains(p.id))
                  .toList();

              if (products.isEmpty) {
                return const EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: "Wishlist is Empty",
                  subtitle: "Save your favorite premium items here for later.",
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(AppConstants.spacing16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: AppConstants.productGridColumns,
                  crossAxisSpacing: AppConstants.spacing12,
                  mainAxisSpacing: AppConstants.spacing12,
                  childAspectRatio: AppConstants.productCardAspectRatio,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final prod = products[index];
                  return ProductCard(
                    product: prod,
                    isWishlisted: true,
                    onWishlistTap: () {
                      WishlistService.instance.toggleWishlist(prod.id);
                    },
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.productDetails,
                        arguments: prod,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
