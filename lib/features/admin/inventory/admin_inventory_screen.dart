// UI screen for the admin inventory feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/product_model.dart';
import 'package:app/models/inventory_model.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/inventory_service.dart';
import 'package:app/services/inventory_log_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminInventoryScreen extends StatefulWidget {
  const AdminInventoryScreen({super.key});

  @override
  State<AdminInventoryScreen> createState() => _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends State<AdminInventoryScreen> {
  List<ProductModel> _products = [];
  Map<String, InventoryModel> _inventoryMap = {};
  bool _isLoading = false;
  bool _showLowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  Future<void> _loadInventory() async {
    setState(() => _isLoading = true);
    try {
      final productsList = await ProductService.instance.getProducts();
      final invList = await InventoryService.instance.getAllInventory();

      final Map<String, InventoryModel> map = {};
      for (var inv in invList) {
        map[inv.productId] = inv;
      }

      if (mounted) {
        setState(() {
          _products = productsList;
          _inventoryMap = map;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _performManualAdjustment({
    required ProductModel product,
    required int previousStock,
    required int adjustmentAmount,
    required String movementType,
    required String reason,
  }) async {
    setState(() => _isLoading = true);
    try {
      final newStock = previousStock + adjustmentAmount;
      if (newStock < 0) throw Exception("Stock cannot go below 0");

      final adminId = FirebaseAuth.instance.currentUser?.uid;

      final invRef = FirebaseFirestore.instance
          .collection('inventory')
          .doc(product.id);
      final currentInv = _inventoryMap[product.id];

      await invRef.set({
        'productId': product.id,
        'currentStock': newStock,
        'minimumStock': currentInv?.minimumStock ?? 5,
        'maximumStock': currentInv?.maximumStock ?? 100,
        'reorderLevel': currentInv?.reorderLevel ?? 8,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      await InventoryLogService.instance.logMovement(
        productId: product.id,
        movementType: movementType,
        quantity: adjustmentAmount.abs(),
        previousStock: previousStock,
        newStock: newStock,
        reason: reason,
        referenceNumber: 'MAN_${DateTime.now().millisecondsSinceEpoch}',
        adminId: adminId,
      );

      await _loadInventory();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAdjustStockDialog(ProductModel product, int currentStock) {
    final qtyController = TextEditingController();
    final reasonController = TextEditingController();
    String type = "Adjustment";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Adjust: ${product.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Current Stock: $currentStock",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: "Movement Type"),
                items: const [
                  DropdownMenuItem(
                    value: "Adjustment",
                    child: Text("Adjustment / Count"),
                  ),
                  DropdownMenuItem(
                    value: "Damaged",
                    child: Text("Damaged / Scrap"),
                  ),
                  DropdownMenuItem(
                    value: "Return",
                    child: Text("Return / Restock"),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) type = val;
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: qtyController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Quantity Offset (e.g. +10, -5)",
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: "Reason for Adjustment",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = int.tryParse(qtyController.text.trim());
                if (amount == null || amount == 0) return;
                Navigator.pop(context);
                _performManualAdjustment(
                  product: product,
                  previousStock: currentStock,
                  adjustmentAmount: amount,
                  movementType: type,
                  reason: reasonController.text.trim(),
                );
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  void _showEditThresholdsDialog(ProductModel product, InventoryModel inv) {
    final minController = TextEditingController(
      text: inv.minimumStock.toString(),
    );
    final reorderController = TextEditingController(
      text: inv.reorderLevel.toString(),
    );
    final maxController = TextEditingController(
      text: inv.maximumStock.toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Thresholds: ${product.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: minController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Minimum Alert Stock",
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reorderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Reorder Trigger Level",
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Maximum Inventory Capacity",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  await InventoryService.instance.updateThresholds(
                    productId: product.id,
                    minimumStock: int.parse(minController.text.trim()),
                    maximumStock: int.parse(maxController.text.trim()),
                    reorderLevel: int.parse(reorderController.text.trim()),
                  );
                  await _loadInventory();
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Error: $e")));
                } finally {
                  setState(() => _isLoading = false);
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var displayProducts = _products;

    if (_showLowStockOnly) {
      displayProducts = displayProducts.where((p) {
        final inv = _inventoryMap[p.id];
        final stock = inv?.currentStock ?? 0;
        final min = inv?.minimumStock ?? 5;
        return stock <= min;
      }).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventory Management"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadInventory,
          ),
        ],
      ),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Card(
              elevation: 0,
              color: Colors.amber.shade50.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                side: BorderSide(color: Colors.amber.shade100),
              ),
              child: SwitchListTile(
                title: const Text(
                  "Show Low / Out of Stock Alert Items",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                value: _showLowStockOnly,
                activeThumbColor: Colors.orange,
                onChanged: (val) {
                  setState(() {
                    _showLowStockOnly = val;
                  });
                },
              ),
            ),
          ),

          Expanded(
            child: Stack(
              children: [
                displayProducts.isEmpty && !_isLoading
                    ? const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: "No Matching Items",
                        subtitle:
                            "Everything is fully stocked or matches filter criteria.",
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppConstants.spacing16),
                        itemCount: displayProducts.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppConstants.spacing16),
                        itemBuilder: (context, index) {
                          final prod = displayProducts[index];
                          final inv =
                              _inventoryMap[prod.id] ??
                              InventoryModel(
                                productId: prod.id,
                                currentStock: 0,
                                minimumStock: 5,
                                maximumStock: 100,
                                reorderLevel: 8,
                                lastUpdated: DateTime.now(),
                              );

                          final isOutOfStock = inv.currentStock <= 0;
                          final isLowStock =
                              inv.currentStock <= inv.minimumStock;

                          return Container(
                            padding: const EdgeInsets.all(
                              AppConstants.spacing16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMedium,
                              ),
                              border: Border.all(
                                color: isOutOfStock
                                    ? Colors.red.shade200
                                    : (isLowStock
                                          ? Colors.orange.shade200
                                          : Colors.grey.shade200),
                                width: (isOutOfStock || isLowStock) ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            prod.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "Model: ${prod.model.isEmpty ? 'N/A' : prod.model}",
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isOutOfStock
                                            ? Colors.red.shade50
                                            : (isLowStock
                                                  ? Colors.orange.shade50
                                                  : Colors.green.shade50),
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.radiusSmall,
                                        ),
                                      ),
                                      child: Text(
                                        "Stock: ${inv.currentStock}",
                                        style: TextStyle(
                                          color: isOutOfStock
                                              ? Colors.red
                                              : (isLowStock
                                                    ? Colors.orange
                                                    : Colors.green.shade700),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Min Alert: ${inv.minimumStock} | Reorder: ${inv.reorderLevel}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        TextButton.icon(
                                          onPressed: () =>
                                              _showEditThresholdsDialog(
                                                prod,
                                                inv,
                                              ),
                                          icon: const Icon(
                                            Icons.edit_road_rounded,
                                            size: 16,
                                          ),
                                          label: const Text("Alerts"),
                                        ),

                                        ElevatedButton.icon(
                                          onPressed: () =>
                                              _showAdjustStockDialog(
                                                prod,
                                                inv.currentStock,
                                              ),
                                          icon: const Icon(
                                            Icons.settings_suggest_rounded,
                                            size: 16,
                                          ),
                                          label: const Text("Adjust"),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                if (_isLoading)
                  const LoadingOverlay(message: "Processing inventory data..."),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
