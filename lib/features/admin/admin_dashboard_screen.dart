// UI screen for the admin dashboard feature.
import 'dart:math' as math;

import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/order_model.dart';
import 'package:app/models/inventory_model.dart';
import 'package:app/services/order_service.dart';
import 'package:app/services/product_service.dart';
import 'package:app/services/user_service.dart';
import 'package:app/services/inventory_service.dart';
import 'package:flutter/material.dart';

class _OrderStatusDonut extends StatelessWidget {
  final Map<String, int> data;

  const _OrderStatusDonut({required this.data});

  static const _colors = {
    'pending': Color(0xFFFFA726),
    'processing': Color(0xFF42A5F5),
    'shipped': Color(0xFF7E57C2),
    'delivered': Color(0xFF66BB6A),
    'cancelled': Color(0xFFEF5350),
  };

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0, (a, b) => a + b);
    if (total == 0) {
      return const Center(
        child: Text('No orders yet', style: TextStyle(color: Colors.grey)),
      );
    }

    return Row(
      children: [

        SizedBox(
          width: 130,
          height: 130,
          child: CustomPaint(
            painter: _DonutPainter(data: data, colors: _colors, total: total),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Orders',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: _colors.entries.where((e) => data.containsKey(e.key)).map(
              (e) {
                final count = data[e.key] ?? 0;
                final pct = total > 0
                    ? (count / total * 100).toStringAsFixed(0)
                    : '0';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: e.value,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          e.key[0].toUpperCase() + e.key.substring(1),
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '$count ($pct%)',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final Map<String, int> data;
  final Map<String, Color> colors;
  final int total;

  _DonutPainter({
    required this.data,
    required this.colors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    double startAngle = -math.pi / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;

    for (final entry in colors.entries) {
      final count = data[entry.key] ?? 0;
      if (count == 0) continue;
      final sweep = (count / total) * 2 * math.pi;
      paint.color = entry.value;
      canvas.drawArc(rect.deflate(10), startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.data != data;
}

class _InventoryBarChart extends StatelessWidget {
  final List<InventoryModel> inventory;

  const _InventoryBarChart({required this.inventory});

  @override
  Widget build(BuildContext context) {
    if (inventory.isEmpty) {
      return const Center(
        child: Text('No inventory data', style: TextStyle(color: Colors.grey)),
      );
    }

    final items = inventory.take(6).toList();
    final maxStock = items.fold<int>(
      0,
      (m, inv) => inv.maximumStock > m ? inv.maximumStock : m,
    );

    return Column(
      children: items.map((inv) {
        final pct = maxStock > 0
            ? (inv.currentStock / maxStock).clamp(0.0, 1.0)
            : 0.0;
        final reorderPct = maxStock > 0
            ? (inv.reorderLevel / maxStock).clamp(0.0, 1.0)
            : 0.0;
        final isLow = inv.currentStock <= inv.reorderLevel;
        final barColor = inv.currentStock <= 0
            ? Colors.red
            : isLow
            ? Colors.orange
            : const Color(0xFF42A5F5);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    inv.productId.length > 14
                        ? '...${inv.productId.substring(inv.productId.length - 10)}'
                        : inv.productId,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Qty: ${inv.currentStock}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: barColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [

                      Container(
                        height: 10,
                        width: constraints.maxWidth,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),

                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        height: 10,
                        width: constraints.maxWidth * pct,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),

                      Positioned(
                        left: constraints.maxWidth * reorderPct - 1,
                        top: 0,
                        child: Container(
                          width: 2,
                          height: 10,
                          color: Colors.red.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _totalProducts = 0;
  int _lowStockCount = 0;
  int _outOfStockCount = 0;
  int _totalCustomers = 0;
  List<InventoryModel> _allInventory = [];
  bool _loadingStats = true;

  static const int _ordersPerPage = 5;
  int _ordersPage = 0;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final products = await ProductService.instance.getProducts();
      final customers = await UserService.instance.getAllUsers();
      final inventory = await InventoryService.instance.getAllInventory();

      int lowStock = 0;
      int outStock = 0;
      for (var inv in inventory) {
        if (inv.currentStock <= 0) {
          outStock++;
        } else if (inv.currentStock <= inv.minimumStock) {
          lowStock++;
        }
      }

      inventory.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));

      if (mounted) {
        setState(() {
          _totalProducts = products.length;
          _lowStockCount = lowStock;
          _outOfStockCount = outStock;
          _totalCustomers = customers
              .where((c) => c.role == AppConstants.roleCustomer)
              .length;
          _allInventory = inventory;
          _loadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  Widget _buildStatCard(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 8),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            val,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacing20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 16),
          chart,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Management Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _loadingStats = true);
              _fetchStats();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: OrderService.instance.streamAllOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              _loadingStats) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading analytics.'));
          }

          final orders = snapshot.data ?? [];
          final double totalRevenue = orders
              .where(
                (o) => o.status.toLowerCase() != AppConstants.statusCancelled,
              )
              .fold(0.0, (sum, o) => sum + o.totalAmount);
          final pendingOrders = orders
              .where((o) => o.status == AppConstants.statusPending)
              .length;

          final statusMap = <String, int>{};
          for (final o in orders) {
            statusMap[o.status] = (statusMap[o.status] ?? 0) + 1;
          }

          final isWide = MediaQuery.of(context).size.width > 700;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacing24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Performance & Inventory Overview',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacing16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: MediaQuery.of(context).size.width > 600
                      ? 4
                      : 2,
                  crossAxisSpacing: AppConstants.spacing16,
                  mainAxisSpacing: AppConstants.spacing16,
                  childAspectRatio: 1.3,
                  children: [
                    _buildStatCard(
                      'Total Revenue',
                      '${AppConstants.currencySymbol}${totalRevenue.toStringAsFixed(2)}',
                      Icons.monetization_on_rounded,
                      Colors.green,
                    ),
                    _buildStatCard(
                      'Total Orders',
                      '${orders.length}',
                      Icons.shopping_basket_rounded,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      'Pending Orders',
                      '$pendingOrders',
                      Icons.hourglass_empty_rounded,
                      Colors.orange,
                    ),
                    _buildStatCard(
                      'Total Products',
                      '$_totalProducts',
                      Icons.shopping_bag_rounded,
                      Colors.indigo,
                    ),
                    _buildStatCard(
                      'Low Stock Alerts',
                      '$_lowStockCount',
                      Icons.warning_amber_rounded,
                      _lowStockCount > 0 ? Colors.orange : Colors.grey,
                    ),
                    _buildStatCard(
                      'Out of Stock',
                      '$_outOfStockCount',
                      Icons.error_outline_rounded,
                      _outOfStockCount > 0 ? Colors.red : Colors.grey,
                    ),
                    _buildStatCard(
                      'Customers',
                      '$_totalCustomers',
                      Icons.people_rounded,
                      Colors.purple,
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing32),

                Text('Analytics', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppConstants.spacing16),

                isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildChartCard(
                              'Order Status Distribution',
                              SizedBox(
                                height: 150,
                                child: _OrderStatusDonut(data: statusMap),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacing16),
                          Expanded(
                            child: _buildChartCard(
                              'Inventory Stock Health',
                              _InventoryBarChart(inventory: _allInventory),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildChartCard(
                            'Order Status Distribution',
                            SizedBox(
                              height: 150,
                              child: _OrderStatusDonut(data: statusMap),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacing16),
                          _buildChartCard(
                            'Inventory Stock Health',
                            _InventoryBarChart(inventory: _allInventory),
                          ),
                        ],
                      ),
                const SizedBox(height: AppConstants.spacing32),

                Text(
                  'Recent Customer Orders',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacing16),

                if (orders.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Text('No customer orders placed yet.'),
                    ),
                  )
                else
                  Builder(
                    builder: (context) {
                      final totalPages = (orders.length / _ordersPerPage)
                          .ceil();

                      if (_ordersPage >= totalPages) {
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => setState(() => _ordersPage = totalPages - 1),
                        );
                      }
                      final startIdx = _ordersPage * _ordersPerPage;
                      final endIdx = (startIdx + _ordersPerPage).clamp(
                        0,
                        orders.length,
                      );
                      final pageOrders = orders.sublist(startIdx, endIdx);

                      return Column(
                        children: [
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: pageOrders.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spacing16),
                            itemBuilder: (context, index) {
                              final order = pageOrders[index];
                              return Container(
                                padding: const EdgeInsets.all(
                                  AppConstants.spacing16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusLarge,
                                  ),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Order: #${order.id.substring(0, 8).toUpperCase()}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        DropdownButton<String>(
                                          value: order.status,
                                          underline: Container(),
                                          style: TextStyle(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          items: AppConstants.orderStatuses
                                              .map(
                                                (status) => DropdownMenuItem(
                                                  value: status,
                                                  child: Text(
                                                    status.toUpperCase(),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              OrderService.instance
                                                  .updateOrderStatus(
                                                    order.id,
                                                    val,
                                                  );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 20),
                                    Text(
                                      'Customer: ${order.customerName} (${order.customerPhone})',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Delivery to: ${order.shippingAddress}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Column(
                                      children: order.items.map((item) {
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${item.quantity}x ${item.productName}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              '${AppConstants.currencySymbol}${item.total.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                    const Divider(height: 20),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Total Paid',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${AppConstants.currencySymbol}${order.totalAmount.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: AppConstants.spacing16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [

                              IconButton(
                                onPressed: _ordersPage > 0
                                    ? () => setState(() => _ordersPage--)
                                    : null,
                                icon: const Icon(Icons.chevron_left_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor: _ordersPage > 0
                                      ? theme.colorScheme.primary.withValues(
                                          alpha: 0.1,
                                        )
                                      : Colors.grey.shade100,
                                ),
                              ),
                              const SizedBox(width: 12),

                              ...List.generate(totalPages, (i) {
                                final isActive = i == _ordersPage;
                                return GestureDetector(
                                  onTap: () => setState(() => _ordersPage = i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: isActive ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? theme.colorScheme.primary
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(width: 12),

                              IconButton(
                                onPressed: _ordersPage < totalPages - 1
                                    ? () => setState(() => _ordersPage++)
                                    : null,
                                icon: const Icon(Icons.chevron_right_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor: _ordersPage < totalPages - 1
                                      ? theme.colorScheme.primary.withValues(
                                          alpha: 0.1,
                                        )
                                      : Colors.grey.shade100,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          Text(
                            'Showing ${startIdx + 1}–$endIdx of ${orders.length} orders',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
