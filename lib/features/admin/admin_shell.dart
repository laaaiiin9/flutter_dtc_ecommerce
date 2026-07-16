// Component widget or helper for admin shell.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/features/admin/admin_dashboard_screen.dart';
import 'package:app/features/admin/products/admin_products_screen.dart';
import 'package:app/features/admin/brands/admin_brands_screen.dart';
import 'package:app/features/admin/categories/admin_categories_screen.dart';
import 'package:app/features/admin/inventory/admin_inventory_screen.dart';
import 'package:app/features/admin/stock_in/admin_stock_in_screen.dart';
import 'package:app/features/admin/stock_out/admin_stock_out_screen.dart';
import 'package:app/features/admin/orders/admin_orders_screen.dart';
import 'package:app/features/admin/customers/admin_customers_screen.dart';
import 'package:app/features/admin/suppliers/admin_suppliers_screen.dart';
import 'package:app/features/admin/purchase_orders/admin_purchase_orders_screen.dart';
import 'package:app/features/admin/warranty/admin_warranty_screen.dart';
import 'package:app/features/admin/reports/admin_reports_screen.dart';
import 'package:app/services/auth_service.dart';
import 'package:flutter/material.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboard', 'icon': Icons.dashboard_rounded},
    {'title': 'Products', 'icon': Icons.shopping_bag_rounded},
    {'title': 'Brands', 'icon': Icons.branding_watermark_rounded},
    {'title': 'Categories', 'icon': Icons.category_rounded},
    {'title': 'Inventory', 'icon': Icons.inventory_2_rounded},
    {'title': 'Stock In', 'icon': Icons.add_circle_outline_rounded},
    {'title': 'Stock Out', 'icon': Icons.remove_circle_outline_rounded},
    {'title': 'Suppliers', 'icon': Icons.local_shipping_rounded},
    {'title': 'Purchase Orders', 'icon': Icons.receipt_long_rounded},
    {'title': 'Orders', 'icon': Icons.shopping_basket_rounded},
    {'title': 'Customers', 'icon': Icons.people_rounded},
    {'title': 'Warranty', 'icon': Icons.verified_user_rounded},
    {'title': 'Reports', 'icon': Icons.analytics_rounded},
  ];

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const AdminDashboardScreen();
      case 1:
        return const AdminProductsScreen();
      case 2:
        return const AdminBrandsScreen();
      case 3:
        return const AdminCategoriesScreen();
      case 4:
        return const AdminInventoryScreen();
      case 5:
        return const AdminStockInScreen();
      case 6:
        return const AdminStockOutScreen();
      case 7:
        return const AdminSuppliersScreen();
      case 8:
        return const AdminPurchaseOrdersScreen();
      case 9:
        return const AdminOrdersScreen();
      case 10:
        return const AdminCustomersScreen();
      case 11:
        return const AdminWarrantyScreen();
      case 12:
        return const AdminReportsScreen();
      default:
        return const AdminDashboardScreen();
    }
  }

  Future<void> _handleLogout() async {
    await AuthService.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= AppConstants.adminSidebarBreakpoint;

    Widget buildMenu({bool isDrawer = false}) {
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.colorScheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.appName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Admin Management Panel',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ...List.generate(_menuItems.length, (index) {
            final item = _menuItems[index];
            final isSelected = _selectedIndex == index;
            return ListTile(
              leading: Icon(
                item['icon'],
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.grey.shade600,
              ),
              title: Text(
                item['title'],
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : Colors.black87,
                ),
              ),
              selected: isSelected,
              selectedTileColor: theme.colorScheme.primary.withValues(
                alpha: 0.08,
              ),
              onTap: () {
                setState(() => _selectedIndex = index);
                if (isDrawer) Navigator.pop(context);
              },
            );
          }),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: _handleLogout,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin — ${_menuItems[_selectedIndex]['title']}'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(child: buildMenu(isDrawer: true)),
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 280,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: Colors.grey.shade200)),
                color: Colors.white,
              ),
              child: buildMenu(isDrawer: false),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
