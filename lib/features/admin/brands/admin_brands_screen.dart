// UI screen for the admin brands feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/brand_model.dart';
import 'package:app/services/brand_service.dart';
import 'package:flutter/material.dart';

class AdminBrandsScreen extends StatefulWidget {
  const AdminBrandsScreen({super.key});

  @override
  State<AdminBrandsScreen> createState() => _AdminBrandsScreenState();
}

class _AdminBrandsScreenState extends State<AdminBrandsScreen> {
  bool _isLoading = false;

  void _showBrandForm([BrandModel? brand]) {
    final isEditing = brand != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: brand?.name ?? '');
    final descController = TextEditingController(
      text: brand?.description ?? '',
    );
    final countryController = TextEditingController(text: brand?.country ?? '');
    bool isActive = brand?.isActive ?? true;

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
                        isEditing ? 'Edit Brand' : 'Add New Brand',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Brand Name',
                        ),
                        validator: Validators.required('Brand name'),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: countryController,
                        decoration: const InputDecoration(
                          labelText: 'Country of Origin',
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing8),

                      SwitchListTile(
                        title: const Text('Active Brand'),
                        subtitle: const Text(
                          'Visible in product brand selectors',
                        ),
                        value: isActive,
                        onChanged: (val) => setModalState(() => isActive = val),
                      ),
                      const SizedBox(height: AppConstants.spacing24),

                      AppButton(
                        label: isEditing ? 'Save Changes' : 'Create Brand',
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.pop(context);

                          setState(() => _isLoading = true);
                          try {
                            final newBrand = BrandModel(
                              id: isEditing
                                  ? brand.id
                                  : 'brand_${DateTime.now().millisecondsSinceEpoch}',
                              name: nameController.text.trim(),
                              description: descController.text.trim(),
                              logoUrl: '',
                              country: countryController.text.trim(),
                              isActive: isActive,
                              createdAt: isEditing
                                  ? brand.createdAt
                                  : DateTime.now(),
                            );
                            if (isEditing) {
                              await BrandService.instance.updateBrand(newBrand);
                            } else {
                              await BrandService.instance.createBrand(newBrand);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed: $e')),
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

  Future<void> _deleteBrand(String id) async {
    setState(() => _isLoading = true);
    try {
      await BrandService.instance.deleteBrand(id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          StreamBuilder<List<BrandModel>>(
            stream: BrandService.instance.streamBrands(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final brands = snapshot.data ?? [];
              if (brands.isEmpty) {
                return const EmptyState(
                  icon: Icons.branding_watermark_outlined,
                  title: 'No Brands Registered',
                  subtitle: 'Add your first brand to link with products.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppConstants.spacing16),
                itemCount: brands.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final b = brands[index];
                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMedium,
                      ),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.1,
                        ),
                        child: Text(
                          b.name.isNotEmpty ? b.name[0].toUpperCase() : '?',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        b.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        [
                          if (b.country.isNotEmpty) b.country,
                          if (b.description.isNotEmpty) b.description,
                        ].join(' • '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!b.isActive)
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Inactive',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: Colors.blue,
                              size: 20,
                            ),
                            onPressed: () => _showBrandForm(b),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                              size: 20,
                            ),
                            onPressed: () => _deleteBrand(b.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (_isLoading) const LoadingOverlay(message: 'Saving...'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showBrandForm(),
      ),
    );
  }
}
