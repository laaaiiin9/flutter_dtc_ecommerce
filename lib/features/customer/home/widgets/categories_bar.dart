// Reusable UI widget for displaying categories bar.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/category_model.dart';
import 'package:app/services/category_service.dart';
import 'package:flutter/material.dart';

class CategoriesBar extends StatelessWidget {
  const CategoriesBar({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CategoryModel>>(
      future: CategoryService.instance.getCategories(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 90, child: LoadingIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox(
            height: 40,
            child: Center(
              child: Text(
                "Failed to load categories.",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          );
        }

        final categories = snapshot.data!;

        return SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppConstants.spacing16),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.categoryProducts,
                    arguments: cat,
                  );
                },
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                          ),
                        ],
                        image: DecorationImage(
                          image: NetworkImage(
                            cat.imageUrl.isNotEmpty
                                ? cat.imageUrl
                                : AppConstants.placeholderImage,
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      cat.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
