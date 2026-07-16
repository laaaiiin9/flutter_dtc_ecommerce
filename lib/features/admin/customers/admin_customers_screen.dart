import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/user_model.dart';
import 'package:app/models/order_model.dart';
import 'package:app/models/address_model.dart';
import 'package:app/services/user_service.dart';
import 'package:app/services/order_service.dart';
import 'package:flutter/material.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  List<UserModel> _customers = [];
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    try {
      final users = await UserService.instance.getAllUsers();
      if (mounted) {
        setState(() {
          // Filter to only show customers
          _customers = users
              .where((u) => u.role == AppConstants.roleCustomer)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showCustomerDetail(UserModel customer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXLarge),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(AppConstants.spacing24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      child: Text(
                        customer.name.isNotEmpty
                            ? customer.name[0].toUpperCase()
                            : 'U',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing16),
                  Center(
                    child: Text(
                      customer.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      customer.email,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const Divider(height: AppConstants.spacing32),

                  // Addresses Section
                  const Text(
                    "Saved Addresses",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: AppConstants.spacing8),
                  FutureBuilder<List<AddressModel>>(
                    future: UserService.instance.getAddresses(customer.uid),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const LinearProgressIndicator();
                      }
                      final addresses = snapshot.data!;
                      if (addresses.isEmpty) {
                        return const Text("No saved addresses.");
                      }
                      return Column(
                        children: addresses.map((addr) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.orange,
                            ),
                            title: Text(
                              addr.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "${addr.fullName}\n${addr.fullAddress}",
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const Divider(height: AppConstants.spacing32),

                  // Orders Section
                  const Text(
                    "Order History",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: AppConstants.spacing8),
                  StreamBuilder<List<OrderModel>>(
                    stream: OrderService.instance.streamUserOrders(
                      customer.uid,
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const LinearProgressIndicator();
                      }
                      final orders = snapshot.data!;
                      if (orders.isEmpty) {
                        return const Text("No orders placed yet.");
                      }
                      return Column(
                        children: orders.map((order) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              "Order: #${order.id.substring(0, 8).toUpperCase()}",
                            ),
                            subtitle: Text(
                              "Placed on: ${order.createdAt.toString().substring(0, 10)}",
                            ),
                            trailing: Text(
                              "${AppConstants.currencySymbol}${order.totalAmount.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var filteredCustomers = _customers;
    if (_searchQuery.isNotEmpty) {
      filteredCustomers = filteredCustomers.where((c) {
        return c.name.toLowerCase().contains(_searchQuery) ||
            c.email.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Customers")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search customer by name or email...",
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.trim().toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                filteredCustomers.isEmpty && !_isLoading
                    ? const EmptyState(
                        icon: Icons.people_rounded,
                        title: "No Customers Registered",
                        subtitle:
                            "No customer accounts match your search filter.",
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppConstants.spacing16),
                        itemCount: filteredCustomers.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppConstants.spacing16),
                        itemBuilder: (context, index) {
                          final customer = filteredCustomers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                customer.name.isNotEmpty
                                    ? customer.name[0].toUpperCase()
                                    : 'U',
                              ),
                            ),
                            title: Text(
                              customer.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "${customer.email} | ${customer.phone}",
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                            ),
                            onTap: () => _showCustomerDetail(customer),
                          );
                        },
                      ),
                if (_isLoading) const LoadingIndicator(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
