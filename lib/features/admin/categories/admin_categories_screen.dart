// UI screen for the admin categories feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/category_model.dart';
import 'package:app/services/category_service.dart';
import 'package:app/services/storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final categories = await CategoryService.instance.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load categories: $e")),
        );
      }
    }
  }

  Future<void> _handleDeleteCategory(String id) async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('categories')
          .doc(id)
          .delete();
      await _loadCategories();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showCategoryForm([CategoryModel? category]) {
    final isEditing = category != null;
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category?.name ?? '');
    final slugController = TextEditingController(text: category?.slug ?? '');

    Uint8List? pickedImageBytes;
    String? currentImageUrl = category?.imageUrl;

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
                        isEditing ? "Edit Category" : "Create Category",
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
                              setModalState(() {
                                pickedImageBytes = bytes;
                              });
                            }
                          },
                          child: Container(
                            height: 120,
                            width: 120,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMedium,
                              ),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: pickedImageBytes != null
                                ? Image.memory(
                                    pickedImageBytes!,
                                    fit: BoxFit.cover,
                                  )
                                : (currentImageUrl != null
                                      ? Image.network(
                                          currentImageUrl,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 32,
                                          color: Colors.grey,
                                        )),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "Category Name",
                        ),
                        validator: Validators.name,
                        onChanged: (val) {

                          if (!isEditing) {
                            slugController.text = val
                                .trim()
                                .toLowerCase()
                                .replaceAll(' ', '-');
                          }
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: slugController,
                        decoration: const InputDecoration(
                          labelText: "Slug (URL path element)",
                        ),
                        validator: Validators.required("Slug"),
                      ),
                      const SizedBox(height: AppConstants.spacing24),

                      AppButton(
                        label: isEditing ? "Save Changes" : "Create Category",
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.pop(context);

                          setState(() => _isLoading = true);

                          try {
                            String imageUrl =
                                currentImageUrl ??
                                AppConstants.placeholderImage;
                            final tempId = isEditing
                                ? category.id
                                : nameController.text
                                      .trim()
                                      .toLowerCase()
                                      .replaceAll(' ', '_');

                            if (pickedImageBytes != null) {
                              imageUrl = await StorageService.instance
                                  .uploadCategoryImage(
                                    bytes: pickedImageBytes!,
                                    categoryId: tempId,
                                  );
                            }

                            final categoryModel = CategoryModel(
                              id: tempId,
                              name: nameController.text.trim(),
                              imageUrl: imageUrl,
                              slug: slugController.text.trim(),
                            );

                            await FirebaseFirestore.instance
                                .collection('categories')
                                .doc(categoryModel.id)
                                .set(categoryModel.toMap());

                            await _loadCategories();
                          } catch (e) {
                            if (mounted) {
                              setState(() => _isLoading = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Failed to save category: $e"),
                                ),
                              );
                            }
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
        title: const Text("Manage Categories"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showCategoryForm(),
          ),
        ],
      ),
      body: Stack(
        children: [
          _categories.isEmpty && !_isLoading
              ? Center(
                  child: Text(
                    "No categories found. Tap the + button to add one.",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spacing16),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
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
                      title: Text(
                        cat.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text("Slug: /categories/${cat.slug}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: Colors.blue,
                            ),
                            onPressed: () => _showCategoryForm(cat),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                            ),
                            onPressed: () => _handleDeleteCategory(cat.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          if (_isLoading)
            const LoadingOverlay(message: "Saving category catalog..."),
        ],
      ),
    );
  }
}
