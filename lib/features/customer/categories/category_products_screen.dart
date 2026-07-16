// UI screen for the category products feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/core/widgets/product_card.dart';
import 'package:app/models/category_model.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/category_service.dart';
import 'package:app/services/product_service.dart';
import 'package:flutter/material.dart';

class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({super.key});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String? _selectedCategoryId;
  List<CategoryModel> _categories = [];
  bool _loadingCategories = true;

  List<ProductModel> _allProducts = [];
  bool _loadingProducts = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadProducts();
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.trim().toLowerCase(),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await CategoryService.instance.getCategories();
      if (mounted) {
        setState(() {
          _categories = cats;
          _loadingCategories = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  Future<void> _loadProducts() async {
    try {
      final products = await ProductService.instance.getProducts();
      if (mounted) {
        setState(() {
          _allProducts = products;
          _loadingProducts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  List<ProductModel> get _filteredProducts {
    var list = _allProducts;

    if (_selectedCategoryId != null) {
      list = list.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((p) {
        return p.name.toLowerCase().contains(_searchQuery) ||
            p.brand.toLowerCase().contains(_searchQuery) ||
            p.model.toLowerCase().contains(_searchQuery) ||
            p.description.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {

    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is CategoryModel && _selectedCategoryId == null) {
      _selectedCategoryId = arg.id;
    }

    final theme = Theme.of(context);
    final products = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Products'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          if (!_loadingCategories && _categories.isNotEmpty)
            Container(
              height: 52,
              margin: const EdgeInsets.only(top: 10),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length + 1,
                itemBuilder: (context, index) {
                  final isAll = index == 0;
                  final cat = isAll ? null : _categories[index - 1];
                  final isSelected = isAll
                      ? _selectedCategoryId == null
                      : _selectedCategoryId == cat?.id;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(isAll ? 'All' : cat!.name),
                      onSelected: (_) {
                        setState(() {
                          _selectedCategoryId = isAll ? null : cat?.id;
                        });
                      },
                      selectedColor: theme.colorScheme.primary.withValues(
                        alpha: 0.15,
                      ),
                      checkmarkColor: theme.colorScheme.primary,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),

          if (!_loadingProducts)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${products.length} product${products.length == 1 ? '' : 's'}'
                  '${_searchQuery.isNotEmpty ? ' for "$_searchQuery"' : ''}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),

          Expanded(
            child: _loadingProducts
                ? const LoadingIndicator()
                : products.isEmpty
                ? EmptyState(
                    icon: _searchQuery.isNotEmpty
                        ? Icons.search_off_rounded
                        : Icons.category_outlined,
                    title: _searchQuery.isNotEmpty
                        ? 'No Results Found'
                        : 'No Products Found',
                    subtitle: _searchQuery.isNotEmpty
                        ? 'Try different keywords or clear the search.'
                        : "We couldn't find any products in this category.",
                  )
                : RefreshIndicator(
                    onRefresh: _loadProducts,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(AppConstants.spacing16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: AppConstants.productGridColumns,
                            crossAxisSpacing: AppConstants.spacing12,
                            mainAxisSpacing: AppConstants.spacing12,
                            childAspectRatio:
                                AppConstants.productCardAspectRatio,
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
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
