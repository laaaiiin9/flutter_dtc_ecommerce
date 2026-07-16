// UI screen for the home feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/core/widgets/product_card.dart';
import 'package:app/core/widgets/section_header.dart';
import 'package:app/features/customer/home/widgets/categories_bar.dart';
import 'package:app/features/customer/home/widgets/product_section.dart';
import 'package:app/features/customer/home/widgets/promo_banner.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/services/product_service.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == 1) {
      Navigator.pushNamed(
        context,
        AppRoutes.categoryProducts,
        arguments: 'all',
      );
      return;
    }
    if (index == 2) {
      Navigator.pushNamed(context, AppRoutes.cart);
      return;
    }
    if (index == 3) {
      Navigator.pushNamed(context, AppRoutes.profile);
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildHomeTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey.shade400,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'All Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_rounded),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final theme = Theme.of(context);
    final user = AuthService.instance.currentUser;
    final userName = user?.displayName ?? 'Valued Customer';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hello, $userName",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "Find Modern Living",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        icon: Container(
                          padding: const EdgeInsets.all(AppConstants.spacing8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusMedium,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.cart),
                        icon: Container(
                          padding: const EdgeInsets.all(AppConstants.spacing8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusMedium,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacing20),

              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search furniture, appliances...",
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacing24),

              if (_searchQuery.isNotEmpty) ...[
                Text("Search Results", style: theme.textTheme.titleMedium),
                const SizedBox(height: AppConstants.spacing12),
                _buildProductSearchGrid(_searchQuery),
              ] else ...[

                const PromoBanner(),
                const SizedBox(height: AppConstants.spacing28),

                SectionHeader(
                  title: "Browse Categories",
                  onSeeAll: () => Navigator.pushNamed(
                    context,
                    AppRoutes.categoryProducts,
                    arguments: 'all',
                  ),
                ),
                const SizedBox(height: AppConstants.spacing16),
                const CategoriesBar(),
                const SizedBox(height: AppConstants.spacing28),

                const SectionHeader(title: "Featured Collections"),
                const SizedBox(height: AppConstants.spacing16),
                const ProductSection(isFeaturedOnly: true),
                const SizedBox(height: AppConstants.spacing28),

                const SectionHeader(title: "Best Sellers"),
                const SizedBox(height: AppConstants.spacing16),
                const ProductSection(isBestSellerOnly: true),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductSearchGrid(String query) {
    return FutureBuilder<List<ProductModel>>(
      future: ProductService.instance.searchProducts(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingIndicator();
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text("Search encountered an error."));
        }

        final products = snapshot.data!;
        if (products.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40.0),
              child: Text("No items match your search."),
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
