// Reusable UI widget for displaying product section.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/core/widgets/product_card.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/product_service.dart';
import 'package:flutter/material.dart';

class ProductSection extends StatelessWidget {
  final bool isFeaturedOnly;
  final bool isBestSellerOnly;

  const ProductSection({
    super.key,
    this.isFeaturedOnly = false,
    this.isBestSellerOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProductModel>>(
      future: ProductService.instance.getProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppConstants.spacing24),
            child: LoadingIndicator(),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(
            child: Text(
              "Failed to load catalog products.",
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          );
        }

        var products = snapshot.data!;
        if (isFeaturedOnly) {
          products = products.where((p) => p.isFeatured).toList();
        } else if (isBestSellerOnly) {
          products = products.where((p) => p.isBestSeller).toList();
        }

        if (products.isEmpty) {
          return const Center(
            child: Text(
              "No products available in this section.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
  }
}
