// UI screen for the admin reports feature.
import 'dart:io';

import 'package:app/core/constants/app_constants.dart';
import 'package:app/models/inventory_model.dart';
import 'package:app/services/inventory_log_service.dart';
import 'package:app/services/order_service.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/inventory_service.dart';
import 'package:app/services/purchase_order_service.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  bool _loading = true;
  bool _exporting = false;
  String _exportLabel = '';

  double _todaySales = 0.0;
  double _monthlySales = 0.0;
  double _totalInventoryVal = 0.0;
  int _lowStockItemsCount = 0;
  int _outOfStockItemsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    try {
      final orders = await OrderService.instance.streamAllOrders().first;
      final products = await ProductService.instance.getProducts();
      final inventory = await InventoryService.instance.getAllInventory();

      final now = DateTime.now();
      double todaySum = 0.0;
      double monthlySum = 0.0;

      for (var o in orders) {
        if (o.status == 'cancelled') continue;
        if (o.createdAt.year == now.year && o.createdAt.month == now.month) {
          monthlySum += o.totalAmount;
          if (o.createdAt.day == now.day) {
            todaySum += o.totalAmount;
          }
        }
      }

      double inventoryVal = 0.0;
      int lowStock = 0;
      int outOfStock = 0;

      for (var p in products) {
        final inv = inventory.firstWhere(
          (element) => element.productId == p.id,
          orElse: () => InventoryModel(
            productId: p.id,
            currentStock: 0,
            minimumStock: 5,
            maximumStock: 100,
            reorderLevel: 8,
            lastUpdated: DateTime.now(),
          ),
        );

        inventoryVal += (inv.currentStock * p.price);
        if (inv.currentStock <= 0) {
          outOfStock++;
        } else if (inv.currentStock <= inv.minimumStock) {
          lowStock++;
        }
      }

      if (mounted) {
        setState(() {
          _todaySales = todaySum;
          _monthlySales = monthlySum;
          _totalInventoryVal = inventoryVal;
          _lowStockItemsCount = lowStock;
          _outOfStockItemsCount = outOfStock;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _csvCell(dynamic value) {
    final str = value?.toString() ?? '';
    if (str.contains(',') || str.contains('\n') || str.contains('"')) {
      return '"${str.replaceAll('"', '""')}"';
    }
    return str;
  }

  /// Writes CSV rows to a temp file and opens the OS share sheet
  Future<void> _shareCsv({
    required String fileName,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln(headers.map(_csvCell).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(_csvCell).join(','));
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles([
      XFile(file.path, mimeType: 'text/csv'),
    ], subject: fileName);
  }

  // ===========================================================================
  // Export: Stock In Summary
  // ===========================================================================
  Future<void> _exportStockIn() async {
    setState(() {
      _exporting = true;
      _exportLabel = 'Exporting Stock In…';
    });
    try {
      final logs = await InventoryLogService.instance.streamAllLogs().first;
      final stockInLogs = logs
          .where((l) => l.movementType == 'Stock In')
          .toList();

      await _shareCsv(
        fileName: 'stock_in_summary_${_dateStamp()}.csv',
        headers: [
          'Date',
          'Product ID',
          'Quantity',
          'Previous Stock',
          'New Stock',
          'Reference (PO ID)',
          'Supplier ID',
          'Admin ID',
        ],
        rows: stockInLogs
            .map(
              (l) => [
                _formatDate(l.createdAt),
                l.productId,
                l.quantity,
                l.previousStock,
                l.newStock,
                l.referenceNumber,
                l.supplierId ?? '',
                l.adminId ?? '',
              ],
            )
            .toList(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  // ===========================================================================
  // Export: Stock Out Summary
  // ===========================================================================
  Future<void> _exportStockOut() async {
    setState(() {
      _exporting = true;
      _exportLabel = 'Exporting Stock Out…';
    });
    try {
      final logs = await InventoryLogService.instance.streamAllLogs().first;
      final stockOutLogs = logs
          .where((l) => l.movementType == 'Stock Out')
          .toList();

      await _shareCsv(
        fileName: 'stock_out_summary_${_dateStamp()}.csv',
        headers: [
          'Date',
          'Product ID',
          'Quantity',
          'Previous Stock',
          'New Stock',
          'Reason',
          'Reference (Order ID)',
          'Order ID',
          'Admin ID',
        ],
        rows: stockOutLogs
            .map(
              (l) => [
                _formatDate(l.createdAt),
                l.productId,
                l.quantity,
                l.previousStock,
                l.newStock,
                l.reason,
                l.referenceNumber,
                l.orderId ?? '',
                l.adminId ?? '',
              ],
            )
            .toList(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  // ===========================================================================
  // Export: Supplier Deliveries Log (Purchase Orders)
  // ===========================================================================
  Future<void> _exportSupplierDeliveries() async {
    setState(() {
      _exporting = true;
      _exportLabel = 'Exporting Supplier Deliveries…';
    });
    try {
      final orders = await PurchaseOrderService.instance
          .streamPurchaseOrders()
          .first;

      // One row per PO item for full detail
      final List<List<dynamic>> rows = [];
      for (final po in orders) {
        for (final item in po.items) {
          rows.add([
            _formatDate(po.createdAt),
            po.id,
            po.supplierName,
            po.status.toUpperCase(),
            item.productName,
            item.sku,
            item.quantityRequested,
            item.quantityReceived,
            _formatDate(po.updatedAt),
          ]);
        }
        // If PO has no items, still log PO-level info
        if (po.items.isEmpty) {
          rows.add([
            _formatDate(po.createdAt),
            po.id,
            po.supplierName,
            po.status.toUpperCase(),
            '',
            '',
            0,
            0,
            _formatDate(po.updatedAt),
          ]);
        }
      }

      await _shareCsv(
        fileName: 'supplier_deliveries_${_dateStamp()}.csv',
        headers: [
          'Created Date',
          'PO ID',
          'Supplier',
          'Status',
          'Product Name',
          'SKU',
          'Qty Requested',
          'Qty Received',
          'Updated Date',
        ],
        rows: rows,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _dateStamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadReportData,
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacing24),
              children: [
                Text(
                  "Business Metrics & Reports",
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppConstants.spacing16),

                // Sales Metric Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: "Today's Sales",
                        value:
                            "${AppConstants.currencySymbol}${_todaySales.toStringAsFixed(2)}",
                        icon: Icons.monetization_on_rounded,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMetricCard(
                        title: "Monthly Sales",
                        value:
                            "${AppConstants.currencySymbol}${_monthlySales.toStringAsFixed(2)}",
                        icon: Icons.calendar_month_rounded,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Inventory Valuation Metric Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: "Inventory Value",
                        value:
                            "${AppConstants.currencySymbol}${_totalInventoryVal.toStringAsFixed(2)}",
                        icon: Icons.account_balance_wallet_rounded,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMetricCard(
                        title: "Low / Out of Stock",
                        value:
                            "$_lowStockItemsCount / $_outOfStockItemsCount Items",
                        icon: Icons.warning_rounded,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing32),

                Text("Export Reports", style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  "Tap an export to download a CSV file via the system share sheet.",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 12),

                _buildExportTile(
                  icon: Icons.download_rounded,
                  color: Colors.blue,
                  title: "Export Stock In Summary",
                  subtitle:
                      "Purchase delivery logs — quantities added to inventory",
                  onTap: _exporting ? null : _exportStockIn,
                ),
                const Divider(),
                _buildExportTile(
                  icon: Icons.upload_rounded,
                  color: Colors.orange,
                  title: "Export Stock Out Summary",
                  subtitle: "Customer checkout deduction logs from inventory",
                  onTap: _exporting ? null : _exportStockOut,
                ),
                const Divider(),
                _buildExportTile(
                  icon: Icons.handshake_rounded,
                  color: Colors.purple,
                  title: "Supplier Deliveries Log",
                  subtitle: "Full purchase order history per supplier",
                  onTap: _exporting ? null : _exportSupplierDeliveries,
                ),
              ],
            ),
          ),

          // Export overlay
          if (_exporting)
            Container(
              color: Colors.black26,
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusMedium,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(_exportLabel, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExportTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: onTap == null ? Colors.grey : color),
      title: Text(
        title,
        style: TextStyle(color: onTap == null ? Colors.grey : null),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.ios_share_rounded,
        size: 18,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
