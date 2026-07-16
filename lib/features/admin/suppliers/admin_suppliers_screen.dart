// UI screen for the admin suppliers feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/supplier_model.dart';
import 'package:app/services/supplier_service.dart';
import 'package:flutter/material.dart';

class AdminSuppliersScreen extends StatefulWidget {
  const AdminSuppliersScreen({super.key});

  @override
  State<AdminSuppliersScreen> createState() => _AdminSuppliersScreenState();
}

class _AdminSuppliersScreenState extends State<AdminSuppliersScreen> {
  String _searchQuery = "";
  bool _isLoading = false;

  void _showSupplierForm([SupplierModel? supplier]) {
    final isEditing = supplier != null;
    final formKey = GlobalKey<FormState>();

    final companyNameController = TextEditingController(
      text: supplier?.companyName ?? "",
    );
    final contactPersonController = TextEditingController(
      text: supplier?.contactPerson ?? "",
    );
    final phoneController = TextEditingController(text: supplier?.phone ?? "");
    final emailController = TextEditingController(text: supplier?.email ?? "");
    final addressController = TextEditingController(
      text: supplier?.address ?? "",
    );
    String status = supplier?.status ?? "active";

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
                        isEditing ? "Edit Supplier" : "Create Supplier",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      TextFormField(
                        controller: companyNameController,
                        decoration: const InputDecoration(
                          labelText: "Company Name",
                        ),
                        validator: Validators.required("Company name"),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: contactPersonController,
                        decoration: const InputDecoration(
                          labelText: "Contact Person",
                        ),
                        validator: Validators.required("Contact person"),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: "Phone Number",
                        ),
                        validator: Validators.phone,
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: "Email Address",
                        ),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: addressController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Full Address",
                        ),
                        validator: Validators.required("Address"),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(labelText: "Status"),
                        items: const [
                          DropdownMenuItem(
                            value: "active",
                            child: Text("Active"),
                          ),
                          DropdownMenuItem(
                            value: "inactive",
                            child: Text("Inactive"),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => status = val);
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing24),

                      AppButton(
                        label: isEditing ? "Save Changes" : "Create Supplier",
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.pop(context);

                          setState(() => _isLoading = true);
                          try {
                            final id = isEditing
                                ? supplier.id
                                : 'sup_${DateTime.now().millisecondsSinceEpoch}';
                            final model = SupplierModel(
                              id: id,
                              companyName: companyNameController.text.trim(),
                              contactPerson: contactPersonController.text
                                  .trim(),
                              phone: phoneController.text.trim(),
                              email: emailController.text.trim(),
                              address: addressController.text.trim(),
                              status: status,
                              createdAt: supplier?.createdAt ?? DateTime.now(),
                            );

                            if (isEditing) {
                              await SupplierService.instance.updateSupplier(
                                model,
                              );
                            } else {
                              await SupplierService.instance.addSupplier(model);
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Failed to save: $e")),
                            );
                          } finally {
                            setState(() => _isLoading = false);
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Search suppliers...",
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (val) =>
                        setState(() => _searchQuery = val.toLowerCase()),
                  ),
                ),
                const SizedBox(width: AppConstants.spacing12),
                FloatingActionButton.small(
                  child: const Icon(Icons.add_rounded),
                  onPressed: () => _showSupplierForm(),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SupplierModel>>(
              stream: SupplierService.instance.streamSuppliers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const EmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: "No Suppliers",
                    subtitle:
                        "Create your first supplier to place purchase orders.",
                  );
                }

                final list = snapshot.data!.where(
                  (s) =>
                      s.companyName.toLowerCase().contains(_searchQuery) ||
                      s.contactPerson.toLowerCase().contains(_searchQuery),
                );

                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: "No Match",
                    subtitle: "Try another query.",
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final sup = list.elementAt(index);
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        title: Text(
                          sup.companyName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Contact: ${sup.contactPerson}\nPhone: ${sup.phone} | Email: ${sup.email}",
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_rounded,
                                color: Colors.blue,
                              ),
                              onPressed: () => _showSupplierForm(sup),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red,
                              ),
                              onPressed: () => SupplierService.instance
                                  .deleteSupplier(sup.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _isLoading
          ? const LoadingOverlay(message: "Processing...")
          : null,
    );
  }
}
