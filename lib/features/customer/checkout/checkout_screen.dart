// UI screen for the checkout feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/address_model.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/services/cart_service.dart';
import 'package:app/services/order_service.dart';
import 'package:app/services/user_service.dart';
import 'package:flutter/material.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  List<AddressModel> _savedAddresses = [];
  AddressModel? _selectedAddress;
  bool _loadingAddresses = true;

  @override
  void initState() {
    super.initState();

    final user = AuthService.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName ?? '';
      _phoneController.text = user.phoneNumber ?? '';
      _loadSavedAddresses(user.uid);
    } else {
      _loadingAddresses = false;
    }
  }

  Future<void> _loadSavedAddresses(String uid) async {
    try {
      final addresses = await UserService.instance.getAddresses(uid);
      if (mounted) {
        setState(() {
          _savedAddresses = addresses;
          _loadingAddresses = false;

          if (addresses.isNotEmpty) {
            _selectedAddress = addresses.firstWhere(
              (addr) => addr.isDefault,
              orElse: () => addresses.first,
            );
            _updateFieldsWithAddress(_selectedAddress!);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingAddresses = false);
      }
    }
  }

  void _updateFieldsWithAddress(AddressModel address) {
    _nameController.text = address.fullName;
    _phoneController.text = address.phone;
    _addressController.text = address.fullAddress;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String _paymentMethod = 'Card';

  Future<void> _handlePlaceOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final cart = CartService.instance;
      final subtotal = cart.totalAmount;
      final isFreeShipping = subtotal >= AppConstants.freeShippingThreshold;
      final shippingCost = isFreeShipping ? 0.0 : AppConstants.shippingFee;
      final total = subtotal + shippingCost;

      final orderId = await OrderService.instance.placeOrder(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        items: cart.items,
        totalAmount: total,
        paymentMethod: _paymentMethod,
      );

      if (mounted) {
        _showSuccessDialog(orderId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to place order: $e"),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
              SizedBox(width: 10),
              Text("Order Placed!"),
            ],
          ),
          content: Text(
            "Thank you for shopping with ${AppConstants.appName}!\n\nYour order has been recorded successfully.\nOrder Reference: $orderId",
            style: const TextStyle(height: 1.4),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.home,
                  (route) => false,
                );
              },
              child: const Text("Continue Shopping"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = CartService.instance;
    final subtotal = cart.totalAmount;
    final isFreeShipping = subtotal >= AppConstants.freeShippingThreshold;
    final shippingCost = isFreeShipping ? 0.0 : AppConstants.shippingFee;
    final total = subtotal + shippingCost;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spacing24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    if (!_loadingAddresses && _savedAddresses.isNotEmpty) ...[
                      Text(
                        "Select Shipping Address",
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppConstants.spacing12),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMedium,
                          ),
                        ),
                        child: Column(
                          children: _savedAddresses.map((addr) {
                            return RadioListTile<AddressModel>(
                              title: Text(
                                addr.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "${addr.fullName}\n${addr.fullAddress}\n${addr.phone}",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              isThreeLine: true,
                              value: addr,
                              groupValue: _selectedAddress,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedAddress = val;
                                    _updateFieldsWithAddress(val);
                                  });
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      const Divider(height: AppConstants.spacing40),
                    ],

                    Text(
                      "Shipping Information",
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Text("Recipient Name", style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spacing8),
                    TextFormField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: "Recipient Full Name",
                      ),
                      validator: Validators.name,
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Text("Contact Phone", style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spacing8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: "+1 (555) 000-0000",
                      ),
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Text(
                      "Delivery Address",
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    TextFormField(
                      controller: _addressController,
                      keyboardType: TextInputType.streetAddress,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            "Street name, Apartment/Suite, City, State, ZIP, Country",
                      ),
                      validator: Validators.required("Shipping address"),
                    ),

                    const Divider(
                      height: AppConstants.spacing40,
                      thickness: 1.2,
                    ),

                    Text(
                      "Payment Method (Test Mode)",
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppConstants.spacing16),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                      ),
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            title: const Text("Credit/Debit Card"),
                            subtitle: const Text(
                              "Pay securely with credit or debit card",
                            ),
                            value: 'Card',
                            groupValue: _paymentMethod,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _paymentMethod = val;
                                });
                              }
                            },
                          ),
                          const Divider(height: 1),
                          RadioListTile<String>(
                            title: const Text("GCash"),
                            subtitle: const Text("Pay using GCash e-wallet"),
                            value: 'GCash',
                            groupValue: _paymentMethod,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _paymentMethod = val;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const Divider(
                      height: AppConstants.spacing40,
                      thickness: 1.2,
                    ),

                    Text("Order Summary", style: theme.textTheme.titleLarge),
                    const SizedBox(height: AppConstants.spacing16),
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacing16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLarge,
                        ),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Items Subtotal",
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                "${AppConstants.currencySymbol}${subtotal.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Shipping Delivery",
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                isFreeShipping
                                    ? "Free"
                                    : "${AppConstants.currencySymbol}${shippingCost.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: AppConstants.spacing24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Payable",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                "${AppConstants.currencySymbol}${total.toStringAsFixed(2)}",
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing16),

                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacing12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        border: Border.all(color: Colors.amber.shade200),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.gavel_rounded,
                            color: Colors.amber,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Purchase includes manufacturer warranty starting on today's date. Check your Order Details after checkout to view active coverages.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing24),

                    AppButton(
                      label: "Confirm & Place Order",
                      isLoading: _isLoading,
                      onPressed: _handlePlaceOrder,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading) const LoadingOverlay(message: "Processing Order..."),
        ],
      ),
    );
  }
}
