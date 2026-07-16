// UI screen for the admin warranty feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/models/warranty_model.dart';
import 'package:app/services/warranty_service.dart';
import 'package:flutter/material.dart';

class AdminWarrantyScreen extends StatefulWidget {
  const AdminWarrantyScreen({super.key});

  @override
  State<AdminWarrantyScreen> createState() => _AdminWarrantyScreenState();
}

class _AdminWarrantyScreenState extends State<AdminWarrantyScreen> {
  String _filter = "all";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Warranty Registrations"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text("All"),
                  selected: _filter == "all",
                  onSelected: (_) => setState(() => _filter = "all"),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text("Active Only"),
                  selected: _filter == "active",
                  onSelected: (_) => setState(() => _filter = "active"),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text("Expired Only"),
                  selected: _filter == "expired",
                  onSelected: (_) => setState(() => _filter = "expired"),
                ),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<WarrantyModel>>(
        stream: WarrantyService.instance.streamAllWarranties(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.verified_user_outlined,
              title: "No Warranty Records",
              subtitle:
                  "Warranty records will automatically register after successful checkouts.",
            );
          }

          final list = snapshot.data!.where((w) {
            final now = DateTime.now();
            final isExpired = now.isAfter(w.expirationDate);
            if (_filter == "active") return !isExpired;
            if (_filter == "expired") return isExpired;
            return true;
          });

          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: "No Matching Warranties",
              subtitle: "Try another status filter chip.",
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final w = list.elementAt(index);
              final now = DateTime.now();
              final isExpired = now.isAfter(w.expirationDate);
              final remainingDays = w.expirationDate.difference(now).inDays;

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    w.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text("Customer: ${w.customerName}"),
                      Text("Registered: ${_formatDate(w.purchaseDate)}"),
                      Text("Expires: ${_formatDate(w.expirationDate)}"),
                      const SizedBox(height: 8),
                      Text(
                        isExpired
                            ? "Status: EXPIRED"
                            : "Status: ACTIVE ($remainingDays days remaining)",
                        style: TextStyle(
                          color: isExpired ? Colors.red : Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  trailing: Icon(
                    isExpired
                        ? Icons.lock_outline
                        : Icons.verified_user_rounded,
                    color: isExpired ? Colors.grey : theme.colorScheme.primary,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
