// UI screen for the admin purchase orders feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/purchase_order_model.dart';
import 'package:app/models/product_model.dart';
import 'package:app/models/supplier_model.dart';
import 'package:app/services/purchase_order_service.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/supplier_service.dart';
import 'package:flutter/material.dart';

class AdminPurchaseOrdersScreen extends StatefulWidget {
  const AdminPurchaseOrdersScreen({super.key});

  @override
  State<AdminPurchaseOrdersScreen> createState() =>
      _AdminPurchaseOrdersScreenState();
}

class _AdminPurchaseOrdersScreenState extends State<AdminPurchaseOrdersScreen> {
  bool _isLoading = false;

  void _showCreatePOForm() async {
    setState(() => _isLoading = true);
    List<SupplierModel> suppliers = [];
    List<ProductModel> products = [];
    try {
      suppliers = await SupplierService.instance.streamSuppliers().first;
      products = await ProductService.instance.getProducts();
    } catch (_) {}
    setState(() => _isLoading = false);

    if (suppliers.isEmpty || products.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Ensure you have created suppliers and products first",
            ),
          ),
        );
      }
      return;
    }

    SupplierModel selectedSupplier = suppliers.first;
    final List<Map<String, dynamic>> selectedItems = [];

    if (!mounted) return;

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Create Purchase Order",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    DropdownButtonFormField<SupplierModel>(
                      initialValue: selectedSupplier,
                      decoration: const InputDecoration(labelText: "Supplier"),
                      items: suppliers
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.companyName),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null)
                          setModalState(() => selectedSupplier = val);
                      },
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Text(
                      "Purchase Items",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),

                    ...selectedItems.map((item) {
                      final prod = item['product'] as ProductModel;
                      final qty = item['qty'] as int;
                      return ListTile(
                        title: Text(prod.name),
                        subtitle: Text("Model: ${prod.model}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                setModalState(() {
                                  if (qty > 1) {
                                    item['qty'] = qty - 1;
                                  } else {
                                    selectedItems.remove(item);
                                  }
                                });
                              },
                            ),
                            Text(
                              "$qty",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                setModalState(() {
                                  item['qty'] = qty + 1;
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }),

                    OutlinedButton.icon(
                      icon: const Icon(Icons.add_rounded),
                      label: const Text("Add Product"),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return SimpleDialog(
                              title: const Text("Select Product"),
                              children: products.map((p) {
                                return SimpleDialogOption(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    setModalState(() {
                                      final exists = selectedItems.any(
                                        (item) =>
                                            (item['product'] as ProductModel)
                                                .id ==
                                            p.id,
                                      );
                                      if (!exists) {
                                        selectedItems.add({
                                          'product': p,
                                          'qty': 1,
                                        });
                                      }
                                    });
                                  },
                                  child: Text(p.name),
                                );
                              }).toList(),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppConstants.spacing24),

                    AppButton(
                      label: "Submit Purchase Order",
                      onPressed: selectedItems.isEmpty
                          ? null
                          : () async {
                              Navigator.pop(context);
                              setState(() => _isLoading = true);
                              try {
                                final poId =
                                    'po_${DateTime.now().millisecondsSinceEpoch}';
                                final itemsList = selectedItems.map((item) {
                                  final p = item['product'] as ProductModel;
                                  final q = item['qty'] as int;
                                  return PurchaseOrderItem(
                                    productId: p.id,
                                    productName: p.name,
                                    sku: p.model,
                                    quantityRequested: q,
                                    quantityReceived: 0,
                                  );
                                }).toList();

                                final po = PurchaseOrderModel(
                                  id: poId,
                                  supplierId: selectedSupplier.id,
                                  supplierName: selectedSupplier.companyName,
                                  items: itemsList,
                                  status: 'ordered',
                                  createdAt: DateTime.now(),
                                  updatedAt: DateTime.now(),
                                );

                                await PurchaseOrderModelService.createPO(po);
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Failed to submit PO: $e"),
                                  ),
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<PurchaseOrderModel>>(
        stream: PurchaseOrderService.instance.streamPurchaseOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: "No Purchase Orders",
              subtitle: "Issue purchase orders to restock inventory.",
            );
          }

          final poList = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            itemCount: poList.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final po = poList[index];
              final isDelivered = po.status == 'received';
              final isCancelled = po.status == 'cancelled';

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "PO Reference: #${po.id.toUpperCase().substring(0, 8)}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          _buildStatusBadge(po.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text("Supplier: ${po.supplierName}"),
                      const Divider(),
                      ...po.items.map(
                        (i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("${i.quantityRequested}x ${i.productName}"),
                              Text("SKU: ${i.sku}"),
                            ],
                          ),
                        ),
                      ),
                      if (!isDelivered && !isCancelled) ...[
                        const Divider(),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                PurchaseOrderService.instance
                                    .cancelPurchaseOrder(po.id);
                              },
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                setState(() => _isLoading = true);

                                try {
                                  await PurchaseOrderService.instance
                                      .receiveDelivery(po.id);

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Delivery received! Inventory updated.",
                                      ),
                                    ),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _isLoading = false);
                                  }
                                }
                              },
                              child: const Text("Receive Delivery"),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showCreatePOForm(),
      ),
      bottomNavigationBar: _isLoading
          ? const LoadingOverlay(message: "Processing...")
          : null,
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.grey;
    if (status == 'received') color = Colors.green;
    if (status == 'cancelled') color = Colors.red;
    if (status == 'ordered') color = Colors.blue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}

class PurchaseOrderModelService {
  static Future<void> createPO(PurchaseOrderModel po) async {
    await PurchaseOrderService.instance.createPurchaseOrder(po);
  }
}
