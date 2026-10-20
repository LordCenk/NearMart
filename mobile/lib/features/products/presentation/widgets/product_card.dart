import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/delivery_badge.dart';
import '../../../../core/widgets/discount_badge.dart';
import '../../../cart/presentation/cart_controller.dart';
import '../../data/models/product_model.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  final bool showStoreName;

  const ProductCard({
    super.key,
    required this.product,
    this.showStoreName = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final quantityInCart = cartState.cart.value?.quantityFor(product.id) ?? 0;
    final isBusy = cartState.busyProductIds.contains(product.id);
    final isOutOfStock = product.isOutOfStock;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/product/${product.id}'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Container
                Stack(
                  children: [
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.codeBgLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: product.imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => const Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.shopping_basket_outlined,
                                  color: AppColors.textSecondaryLight,
                                  size: 32,
                                ),
                              ),
                      ),
                    ),

                    // Discount Pill (Top Left)
                    if (product.discountPercent > 0)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: DiscountBadge(percent: product.discountPercent),
                      ),

                    // Delivery Time (Bottom Left)
                    const Positioned(
                      bottom: 6,
                      left: 6,
                      child: DeliveryBadge(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryLight,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),

                // Unit (e.g. 500 g)
                if (product.unit != null && product.unit!.isNotEmpty)
                  Text(
                    product.unit!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),

                // Store link (Vendor)
                if (showStoreName && product.storeName != null && product.vendorId != null) ...[
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: () => context.push('/vendor/${product.vendorId}'),
                    child: Text(
                      product.storeName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],

                const Spacer(),

                // Price and Add / Stepper Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹${product.price.toStringAsFixed(product.price.truncateToDouble() == product.price ? 0 : 2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          if (product.mrp != null && product.mrp! > product.price)
                            Text(
                              '₹${product.mrp!.toStringAsFixed(product.mrp!.truncateToDouble() == product.mrp! ? 0 : 2)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondaryLight,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Add / Quantity Stepper Control
                    _buildCartAction(context, ref, quantityInCart, isBusy, isOutOfStock),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartAction(
    BuildContext context,
    WidgetRef ref,
    int quantity,
    bool isBusy,
    bool isOutOfStock,
  ) {
    if (isOutOfStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.codeBgLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Out of Stock',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondaryLight,
          ),
        ),
      );
    }

    if (quantity == 0) {
      return SizedBox(
        height: 32,
        child: OutlinedButton(
          onPressed: isBusy
              ? null
              : () {
                  ref.read(cartControllerProvider.notifier).addItem(product.id);
                },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            backgroundColor: AppColors.primaryLight,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: isBusy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                )
              : const Text(
                  'ADD',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
        ),
      );
    }

    // Quantity Stepper (- qty +)
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: isBusy
                ? null
                : () {
                    ref.read(cartControllerProvider.notifier).decrementItem(product.id);
                  },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Icon(Icons.remove, size: 16, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: isBusy
                ? const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.white),
                  )
                : Text(
                    '$quantity',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
          ),
          InkWell(
            onTap: isBusy
                ? null
                : () {
                    ref.read(cartControllerProvider.notifier).incrementItem(product.id);
                  },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Icon(Icons.add, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
