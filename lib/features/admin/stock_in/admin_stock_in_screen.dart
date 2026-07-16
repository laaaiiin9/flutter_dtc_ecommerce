// UI screen for the admin stock in feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/product_model.dart';
import 'package:app/models/inventory_log_model.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/inventory_service.dart';
import 'package:app/services/inventory_log_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminStockInScreen extends StatefulWidget {
  const AdminStockInScreen({super.key});

  @override
  State<AdminStockInScreen> createState() => _AdminStockInScreenState();
}

class _AdminStockInScreenState extends State<AdminStockInScreen> {
  bool _isLoading = false;

  void _showStockInForm() async {
    setState(() => _isLoading = true);
    List<ProductModel> products = [];
    try {
      products = await ProductService.instance.getProducts();
    } catch (_) {}
    setState(() => _isLoading = false);

    if (products.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Ensure you have created products first"),
          ),
        );
      }
      return;
    }

    final formKey = GlobalKey<FormState>();
    ProductModel selectedProduct = products.first;
    final qtyController = TextEditingController();
    final costController = TextEditingController();
    final refController = TextEditingController();
    final remarksController = TextEditingController();
    String reason =
        "Supplier Delivery";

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
                        "Stock In (Increase Inventory)",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacing16),

                      DropdownButtonFormField<ProductModel>(
                        initialValue: selectedProduct,
                        decoration: const InputDecoration(labelText: "Product"),
                        items: products
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null)
                            setModalState(() => selectedProduct = val);
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      DropdownButtonFormField<String>(
                        initialValue: reason,
                        decoration: const InputDecoration(labelText: "Reason"),
                        items: const [
                          DropdownMenuItem(
                            value: "Supplier Delivery",
                            child: Text("Supplier Delivery"),
                          ),
                          DropdownMenuItem(
                            value: "Manual Restock",
                            child: Text("Manual Restock"),
                          ),
                          DropdownMenuItem(
                            value: "Customer Return",
                            child: Text("Customer Return"),
                          ),
                          DropdownMenuItem(
                            value: "Inventory Correction",
                            child: Text("Inventory Correction"),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => reason = val);
                        },
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: qtyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "Quantity",
                              ),
                              validator: Validators.required("Quantity"),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacing12),
                          Expanded(
                            child: TextFormField(
                              controller: costController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: "Unit Cost (\$)",
                              ),
                              validator: Validators.required("Unit Cost"),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: refController,
                        decoration: const InputDecoration(
                          labelText: "Reference Number (e.g. Invoice #)",
                        ),
                        validator: Validators.required("Reference number"),
                      ),
                      const SizedBox(height: AppConstants.spacing12),

                      TextFormField(
                        controller: remarksController,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: "Remarks"),
                      ),
                      const SizedBox(height: AppConstants.spacing24),

                      AppButton(
                        label: "Complete Stock In",
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.pop(context);

                          setState(() => _isLoading = true);
                          try {
                            final qty = int.parse(qtyController.text.trim());
                            final inv = await InventoryService.instance
                                .getInventory(selectedProduct.id);
                            final int prevStock = inv.currentStock;
                            final int newStock = prevStock + qty;

                            final adminId =
                                FirebaseAuth.instance.currentUser?.uid;

                            await FirebaseFirestore.instance
                                .collection('inventory')
                                .doc(selectedProduct.id)
                                .set({
                                  'productId': selectedProduct.id,
                                  'currentStock': newStock,
                                  'minimumStock': inv.minimumStock,
                                  'maximumStock': inv.maximumStock,
                                  'reorderLevel': inv.reorderLevel,
                                  'lastUpdated': FieldValue.serverTimestamp(),
                                });

                            await InventoryLogService.instance.logMovement(
                              productId: selectedProduct.id,
                              movementType: 'Stock In',
                              quantity: qty,
                              previousStock: prevStock,
                              newStock: newStock,
                              reason:
                                  "$reason: ${remarksController.text.trim()}",
                              referenceNumber: refController.text.trim(),
                              adminId: adminId,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Stock In logged successfully."),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Failed: $e")),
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
      body: StreamBuilder<List<InventoryLogModel>>(
        stream: InventoryLogService.instance.streamAllLogs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final list =
              snapshot.data
                  ?.where((l) => l.movementType == 'Stock In')
                  .toList() ??
              [];
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.download_rounded,
              title: "No Stock In Logs",
              subtitle: "Log your first delivery or stock additions.",
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final log = list[index];
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.arrow_downward_rounded,
                    color: Colors.green,
                  ),
                  title: Text(
                    "Ref: ${log.referenceNumber}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Product ID: ${log.productId.toUpperCase().substring(0, 8)}\n"
                    "Qty Added: +${log.quantity} (New: ${log.newStock})\n"
                    "Reason: ${log.reason}",
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    "${log.createdAt.month}-${log.createdAt.day}",
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showStockInForm(),
      ),
      bottomNavigationBar: _isLoading
          ? const LoadingOverlay(message: "Processing...")
          : null,
    );
  }
}
