// UI screen for the addresses feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/utils/validators.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/core/widgets/loading_overlay.dart';
import 'package:app/models/address_model.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/services/user_service.dart';
import 'package:flutter/material.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  bool _isLoading = false;
  List<AddressModel> _addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final addresses = await UserService.instance.getAddresses(user.uid);
      if (mounted) {
        setState(() {
          _addresses = addresses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to load addresses: $e")));
      }
    }
  }

  Future<void> _handleDeleteAddress(String addressId) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await UserService.instance.deleteAddress(user.uid, addressId);
      await _loadAddresses();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to delete address: $e")));
      }
    }
  }

  Future<void> _handleSetDefaultAddress(String addressId) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await UserService.instance.setDefaultAddress(user.uid, addressId);
      await _loadAddresses();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update default address: $e")),
        );
      }
    }
  }

  void _showAddressDialog([AddressModel? address]) {
    final isEditing = address != null;
    final formKey = GlobalKey<FormState>();
    final labelController = TextEditingController(text: address?.label ?? '');
    final nameController = TextEditingController(text: address?.fullName ?? '');
    final phoneController = TextEditingController(text: address?.phone ?? '');
    final streetController = TextEditingController(text: address?.street ?? '');
    final cityController = TextEditingController(text: address?.city ?? '');
    final stateController = TextEditingController(text: address?.state ?? '');
    final zipController = TextEditingController(text: address?.zipCode ?? '');
    final countryController = TextEditingController(
      text: address?.country ?? 'USA',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXLarge),
        ),
      ),
      builder: (context) {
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
                    isEditing ? "Edit Address" : "Add New Address",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing16),

                  TextFormField(
                    controller: labelController,
                    decoration: const InputDecoration(
                      labelText: "Address Label (e.g., Home, Office)",
                    ),
                    validator: Validators.required("Address label"),
                  ),
                  const SizedBox(height: AppConstants.spacing12),

                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Recipient Full Name",
                    ),
                    validator: Validators.name,
                  ),
                  const SizedBox(height: AppConstants.spacing12),

                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Contact Phone",
                    ),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: AppConstants.spacing12),

                  TextFormField(
                    controller: streetController,
                    decoration: const InputDecoration(
                      labelText: "Street Address",
                    ),
                    validator: Validators.required("Street address"),
                  ),
                  const SizedBox(height: AppConstants.spacing12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: cityController,
                          decoration: const InputDecoration(labelText: "City"),
                          validator: Validators.required("City"),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: TextFormField(
                          controller: stateController,
                          decoration: const InputDecoration(labelText: "State"),
                          validator: Validators.required("State"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: zipController,
                          decoration: const InputDecoration(
                            labelText: "ZIP / Postal Code",
                          ),
                          validator: Validators.required("ZIP code"),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: TextFormField(
                          controller: countryController,
                          decoration: const InputDecoration(
                            labelText: "Country",
                          ),
                          validator: Validators.required("Country"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing24),

                  AppButton(
                    label: isEditing ? "Save Changes" : "Save Address",
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(context);

                      final user = AuthService.instance.currentUser;
                      if (user == null) return;

                      final addressData = AddressModel(
                        id: isEditing
                            ? address.id
                            : DateTime.now().millisecondsSinceEpoch.toString(),
                        userId: user.uid,
                        label: labelController.text.trim(),
                        fullName: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                        street: streetController.text.trim(),
                        city: cityController.text.trim(),
                        state: stateController.text.trim(),
                        zipCode: zipController.text.trim(),
                        country: countryController.text.trim(),
                        isDefault: isEditing
                            ? address.isDefault
                            : _addresses.isEmpty,
                        createdAt: isEditing
                            ? address.createdAt
                            : DateTime.now(),
                      );

                      setState(() => _isLoading = true);
                      try {
                        if (isEditing) {
                          await UserService.instance.updateAddress(
                            user.uid,
                            addressData,
                          );
                        } else {
                          await UserService.instance.addAddress(
                            user.uid,
                            addressData,
                          );
                        }
                        await _loadAddresses();
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Failed to save address: $e"),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Addresses"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddressDialog(),
          ),
        ],
      ),
      body: Stack(
        children: [
          _addresses.isEmpty && !_isLoading
              ? EmptyState(
                  icon: Icons.location_on_outlined,
                  title: "No Saved Addresses",
                  subtitle:
                      "Add shipping addresses to speed up your checkout process.",
                  action: SizedBox(
                    width: 200,
                    child: AppButton(
                      label: "Add Address",
                      onPressed: () => _showAddressDialog(),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: _addresses.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spacing16),
                  itemBuilder: (context, index) {
                    final addr = _addresses[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        side: BorderSide(
                          color: addr.isDefault
                              ? theme.colorScheme.primary
                              : Colors.grey.shade200,
                          width: addr.isDefault ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstants.spacing16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      addr.label,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          "DEFAULT",
                                          style: TextStyle(
                                            color: theme.colorScheme.primary,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        size: 18,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () => _showAddressDialog(addr),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          _handleDeleteAddress(addr.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: AppConstants.spacing8),
                            Text(
                              addr.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              addr.fullAddress,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              addr.phone,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                            if (!addr.isDefault) ...[
                              const SizedBox(height: AppConstants.spacing12),
                              OutlinedButton(
                                onPressed: () =>
                                    _handleSetDefaultAddress(addr.id),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 36),
                                  padding: EdgeInsets.zero,
                                ),
                                child: const Text(
                                  "Set as Default",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
          if (_isLoading) const LoadingOverlay(message: "Saving address..."),
        ],
      ),
    );
  }
}
