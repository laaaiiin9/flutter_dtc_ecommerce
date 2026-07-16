// UI screen for the admin orders feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/order_model.dart';
import 'package:app/services/order_service.dart';
import 'package:flutter/material.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _searchQuery = '';
  String _selectedStatusFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Orders")),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacing16,
              vertical: AppConstants.spacing8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Search by customer name or Order ID...",
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim().toLowerCase();
                      });
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.spacing12),
                DropdownButton<String>(
                  value: _selectedStatusFilter,
                  items: ['ALL', ...AppConstants.orderStatuses].map((status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(status.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedStatusFilter = val;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),

          Expanded(
            child: StreamBuilder<List<OrderModel>>(
              stream: OrderService.instance.streamAllOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingIndicator();
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text("Error loading sales history."),
                  );
                }

                var orders = snapshot.data ?? [];

                if (_searchQuery.isNotEmpty) {
                  orders = orders.where((o) {
                    return o.id.toLowerCase().contains(_searchQuery) ||
                        o.customerName.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (_selectedStatusFilter != 'ALL') {
                  orders = orders
                      .where((o) => o.status == _selectedStatusFilter)
                      .toList();
                }

                if (orders.isEmpty) {
                  return const EmptyState(
                    icon: Icons.shopping_basket_outlined,
                    title: "No Orders Placed",
                    subtitle: "No transactions match your filter criteria.",
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spacing16),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Container(
                      padding: const EdgeInsets.all(AppConstants.spacing16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLarge,
                        ),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Order: #${order.id.substring(0, 8).toUpperCase()}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<String>(
                                value: order.status,
                                underline: const SizedBox(),
                                isDense: true,
                                items: AppConstants.orderStatuses
                                    .map(
                                      (status) => DropdownMenuItem(
                                        value: status,
                                        child: Text(status.toUpperCase()),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    OrderService.instance.updateOrderStatus(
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
                            "Customer: ${order.customerName} (${order.customerPhone})",
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Delivery to: ${order.shippingAddress}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Column(
                            children: order.items.map((item) {
                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${item.quantity}x ${item.productName}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "${AppConstants.currencySymbol}${item.total.toStringAsFixed(2)}",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Paid",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "${AppConstants.currencySymbol}${order.totalAmount.toStringAsFixed(2)}",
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
