// UI screen for the cart feature.
import 'package:app/app/routes.dart';
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/app_button.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/services/cart_service.dart';
import 'package:flutter/material.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: CartService.instance,
        builder: (context, _) {
          final cartItems = CartService.instance.items;
          final total = CartService.instance.totalAmount;

          if (cartItems.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: "Your Cart is Empty",
              subtitle:
                  "Browse our catalogs and add premium appliances or furniture to your cart.",
              action: SizedBox(
                width: 200,
                child: AppButton(
                  label: "Start Shopping",
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            );
          }

          final isFreeShipping = total >= AppConstants.freeShippingThreshold;
          final shippingCost = isFreeShipping ? 0.0 : AppConstants.shippingFee;
          final totalAmount = total + shippingCost;

          return Column(
            children: [

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  itemCount: cartItems.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spacing16),
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Container(
                      padding: const EdgeInsets.all(AppConstants.spacing12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLarge,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [

                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMedium,
                              ),
                              image: DecorationImage(
                                image: NetworkImage(
                                  item.productImage.isNotEmpty
                                      ? item.productImage
                                      : AppConstants.placeholderImage,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacing16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spacing4),
                                Text(
                                  "${AppConstants.currencySymbol}${item.productPrice.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    color: theme.colorScheme.tertiary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spacing8),

                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        CartService.instance.updateQuantity(
                                          item.productId,
                                          item.quantity - 1,
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.remove,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                      ),
                                      child: Text(
                                        item.quantity.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        CartService.instance.updateQuantity(
                                          item.productId,
                                          item.quantity + 1,
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.add, size: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              CartService.instance.removeFromCart(
                                item.productId,
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Container(
                padding: const EdgeInsets.all(AppConstants.spacing24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppConstants.radiusXLarge),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal",
                            style: TextStyle(color: Colors.grey, fontSize: 15),
                          ),
                          Text(
                            "${AppConstants.currencySymbol}${total.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Shipping",
                            style: TextStyle(color: Colors.grey, fontSize: 15),
                          ),
                          Text(
                            isFreeShipping
                                ? "Free"
                                : "${AppConstants.currencySymbol}${shippingCost.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: AppConstants.spacing24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Amount",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            "${AppConstants.currencySymbol}${totalAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing20),
                      AppButton(
                        label: "Proceed to Checkout",
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.checkout),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
