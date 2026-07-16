// UI screen for the admin products feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/brand_model.dart';
import 'package:app/models/category_model.dart';
import 'package:app/models/product_model.dart';
import 'package:app/services/brand_service.dart';
import 'package:app/services/category_service.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  List<ProductModel> _products = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await ProductService.instance.getProducts();
      if (mounted) {
        setState(() {
          _products = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load products: $e')));
      }
    }
  }

  Future<void> _saveProductToFirestore(ProductModel product) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.colProducts)
        .doc(product.id)
        .set(product.toMap());
  }

  Future<void> _deleteProduct(String id) async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.colProducts)
          .doc(id)
          .delete();
      await _loadProducts();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete product: $e')));
      }
    }
  }

  void _showProductForm([ProductModel? product]) {
    final isEditing = product != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: product?.name ?? '');
    final descController = TextEditingController(
      text: product?.description ?? '',
    );
    final priceController = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    final modelController = TextEditingController(text: product?.model ?? '');
    final warrantyController = TextEditingController(
      text: product != null ? product.warrantyPeriodMonths.toString() : '12',
    );

    String? selectedCategoryId = product?.categoryId;
    String? selectedBrandId = product?.brandId;
    List<CategoryModel> categories = [];
    List<BrandModel> brands = [];
    bool isFeatured = product?.isFeatured ?? false;
    bool isBestSeller = product?.isBestSeller ?? false;
    String status = product?.status ?? 'active';

    List<Map<String, dynamic>> productSpecs = List.from(product?.specs ?? []);

    void showAddSpecDialog(
      BuildContext context,
      Function(Map<String, dynamic>) onAdded,
    ) {
      final nameCtrl = TextEditingController();
      final valCtrl = TextEditingController();
      final unitCtrl = TextEditingController();
      final orderCtrl = TextEditingController(
        text: (productSpecs.length + 1).toString(),
      );

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Add Specification'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Spec Name (e.g. Capacity)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: valCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Spec Value (e.g. 10)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: unitCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Unit (optional, e.g. Liters, Watts)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: orderCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Display Order',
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
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final value = valCtrl.text.trim();
                  final unit = unitCtrl.text.trim();
                  final order = int.tryParse(orderCtrl.text.trim()) ?? 0;

                  if (name.isEmpty || value.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Name and Value are required.'),
                      ),
                    );
                    return;
                  }

                  if (productSpecs.any(
                    (s) =>
                        s['name'].toString().toLowerCase() ==
                        name.toLowerCase(),
                  )) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'A specification with this name already exists.',
                        ),
                      ),
                    );
                    return;
                  }

                  if (productSpecs.length >= 15) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Maximum limit of 15 specifications reached.',
                        ),
                      ),
                    );
                    return;
                  }

                  onAdded({
                    'name': name,
                    'value': value,
                    'unit': unit,
                    'displayOrder': order,
                  });
                  Navigator.pop(context);
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      );
    }

    Uint8List? pickedImageBytes;
    final String? currentImageUrl = (product?.images.isNotEmpty ?? false)
        ? product!.images[0]
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXLarge),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: AppConstants.spacing24,
                left: AppConstants.spacing24,
                right: AppConstants.spacing24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Edit Product' : 'Create Product',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      Center(
                        child: GestureDetector(
                          onTap: () async {
                            final picker = ImagePicker();
                            final image = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (image != null) {
                              final bytes = await image.readAsBytes();
                              setModalState(() => pickedImageBytes = bytes);
                            }
                          },
                          child: Container(
                            height: 100,
                            width: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMedium,
                              ),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: pickedImageBytes != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusMedium,
                                    ),
                                    child: Image.memory(
                                      pickedImageBytes!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : (currentImageUrl != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.radiusMedium,
                                          ),
                                          child: Image.network(
                                            currentImageUrl,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 28,
                                          color: Colors.grey,
                                        )),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                        ),
                        validator: Validators.name,
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        validator: Validators.required('Description'),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Price',
                              ),
                              validator: Validators.price,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacing12),
                          Expanded(
                            child: TextFormField(
                              controller: warrantyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Warranty (Months)',
                              ),
                              validator: Validators.required('Warranty period'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: modelController,
                        decoration: const InputDecoration(labelText: 'Model'),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      FutureBuilder<List<BrandModel>>(
                        future: BrandService.instance.getBrands(),
                        builder: (context, brandSnapshot) {
                          if (!brandSnapshot.hasData)
                            return const LinearProgressIndicator();
                          brands = brandSnapshot.data!
                              .where((b) => b.isActive)
                              .toList();

                          if (selectedBrandId != null &&
                              !brands.any((b) => b.id == selectedBrandId)) {
                            selectedBrandId = null;
                          }
                          final effectiveBrandId =
                              selectedBrandId ??
                              (brands.isNotEmpty ? brands.first.id : null);

                          if (brands.isEmpty) {
                            return const Text(
                              'No brands found. Create brands first in the Brands section.',
                              style: TextStyle(color: Colors.orange),
                            );
                          }

                          return DropdownButtonFormField<String>(
                            value: effectiveBrandId,
                            decoration: const InputDecoration(
                              labelText: 'Brand',
                            ),
                            items: brands
                                .map(
                                  (b) => DropdownMenuItem<String>(
                                    value: b.id,
                                    child: Text(b.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setModalState(() => selectedBrandId = val),
                            validator: (v) =>
                                v == null ? 'Select a brand' : null,
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      FutureBuilder<List<CategoryModel>>(
                        future: CategoryService.instance.getCategories(),
                        builder: (context, catSnapshot) {
                          if (!catSnapshot.hasData)
                            return const LinearProgressIndicator();
                          categories = catSnapshot.data!;
                          if (selectedCategoryId != null &&
                              !categories.any(
                                (c) => c.id == selectedCategoryId,
                              )) {
                            selectedCategoryId = null;
                          }
                          final effectiveId =
                              selectedCategoryId ??
                              (categories.isNotEmpty
                                  ? categories.first.id
                                  : null);

                          return DropdownButtonFormField<String>(
                            value: effectiveId,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: categories
                                .map(
                                  (cat) => DropdownMenuItem<String>(
                                    value: cat.id,
                                    child: Text(cat.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setModalState(() => selectedCategoryId = val),
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      DropdownButtonFormField<String>(
                        value: status,
                        decoration: const InputDecoration(
                          labelText: 'Catalog Status',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Active Listing'),
                          ),
                          DropdownMenuItem(
                            value: 'inactive',
                            child: Text('Inactive / Hidden'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => status = val);
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Specifications (${productSpecs.length}/15)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add Spec'),
                            onPressed: () =>
                                showAddSpecDialog(context, (newSpec) {
                                  setModalState(() {
                                    productSpecs.add(newSpec);
                                    productSpecs.sort(
                                      (a, b) => (a['displayOrder'] as int)
                                          .compareTo(b['displayOrder'] as int),
                                    );
                                  });
                                }),
                          ),
                        ],
                      ),
                      if (productSpecs.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'No specifications added yet.',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        )
                      else
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSmall,
                            ),
                          ),
                          child: Column(
                            children: productSpecs.map((spec) {
                              final unitStr = (spec['unit'] ?? '')
                                  .toString()
                                  .trim();
                              return ListTile(
                                dense: true,
                                title: Text(
                                  "${spec['name']}: ${spec['value']}${unitStr.isNotEmpty ? ' $unitStr' : ''}",
                                ),
                                subtitle: Text(
                                  "Display Order: ${spec['displayOrder']}",
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setModalState(() {
                                      productSpecs.remove(spec);
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      const Divider(height: 24),

                      CheckboxListTile(
                        title: const Text('Featured Product'),
                        value: isFeatured,
                        activeColor: Theme.of(context).colorScheme.primary,
                        onChanged: (val) =>
                            setModalState(() => isFeatured = val ?? false),
                      ),
                      CheckboxListTile(
                        title: const Text('Best Seller'),
                        value: isBestSeller,
                        activeColor: Theme.of(context).colorScheme.primary,
                        onChanged: (val) =>
                            setModalState(() => isBestSeller = val ?? false),
                      ),
                      const SizedBox(height: AppConstants.spacing24),

                      AppButton(
                        label: isEditing ? 'Save Changes' : 'Create Product',
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          if (brands.isEmpty) return;
                          Navigator.pop(context);

                          setState(() => _isLoading = true);
                          try {
                            final tempId = isEditing
                                ? product.id
                                : 'prod_${DateTime.now().millisecondsSinceEpoch}';
                            String imageUrl =
                                currentImageUrl ??
                                AppConstants.placeholderImage;
                            if (pickedImageBytes != null) {
                              imageUrl = await StorageService.instance
                                  .uploadProductImage(
                                    bytes: pickedImageBytes!,
                                    productId: tempId,
                                  );
                            }

                            final chosenBrandId =
                                selectedBrandId ??
                                (brands.isNotEmpty ? brands.first.id : '');
                            final chosenBrandName = brands
                                .firstWhere(
                                  (b) => b.id == chosenBrandId,
                                  orElse: () => brands.first,
                                )
                                .name;

                            final productModel = ProductModel(
                              id: tempId,
                              name: nameController.text.trim(),
                              description: descController.text.trim(),
                              price: double.parse(priceController.text.trim()),
                              categoryId:
                                  selectedCategoryId ??
                                  (categories.isNotEmpty
                                      ? categories.first.id
                                      : 'general'),
                              brandId: chosenBrandId,
                              brand: chosenBrandName,
                              model: modelController.text.trim(),
                              images: [imageUrl],
                              warrantyPeriodMonths: int.parse(
                                warrantyController.text.trim(),
                              ),
                              status: status,
                              rating: product?.rating ?? 4.5,
                              isFeatured: isFeatured,
                              isBestSeller: isBestSeller,
                              createdAt: product?.createdAt ?? DateTime.now(),
                              specs: productSpecs,
                            );

                            await _saveProductToFirestore(productModel);
                            await _loadProducts();
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to save: $e')),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showProductForm(),
          ),
        ],
      ),
      body: Stack(
        children: [
          _products.isEmpty && !_isLoading
              ? const EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'No Products Found',
                  subtitle:
                      'Create your first product to display on the storefront.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: _products.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spacing12),
                  itemBuilder: (context, index) {
                    final prod = _products[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacing16,
                          vertical: AppConstants.spacing8,
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                          child: Image.network(
                            prod.images.isNotEmpty
                                ? prod.images[0]
                                : AppConstants.placeholderImage,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          prod.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${AppConstants.currencySymbol}${prod.price.toStringAsFixed(2)}'
                          '${prod.brand.isNotEmpty ? '  •  ${prod.brand}' : ''}'
                          '${prod.model.isNotEmpty ? '  •  ${prod.model}' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_rounded,
                                color: Colors.blue,
                                size: 20,
                              ),
                              onPressed: () => _showProductForm(prod),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () => _deleteProduct(prod.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          if (_isLoading) const LoadingOverlay(message: 'Saving product...'),
        ],
      ),
    );
  }
}
