import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../products/presentation/product_list_controller.dart';
import '../../products/presentation/widgets/product_card.dart';
import 'widgets/category_rail.dart';
import 'widgets/hero_promo_banner.dart';
import 'widgets/home_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productListControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final cart = cartState.cart.value;
    final totalItems = cart?.totalItemCount ?? 0;
    final totalAmount = cart?.total ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future.wait([
                  ref.read(productListControllerProvider.notifier).loadProducts(),
                  ref.read(cartControllerProvider.notifier).loadCart(),
                ]);
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // App Bar / Header
                  const SliverToBoxAdapter(
                    child: HomeHeader(),
                  ),

                  // Promo Banner
                  const SliverToBoxAdapter(
                    child: HeroPromoBanner(),
                  ),

                  // Category Rail
                  SliverToBoxAdapter(
                    child: CategoryRail(
                      selectedCategory: productState.selectedCategory,
                      onCategorySelected: (cat) {
                        ref.read(productListControllerProvider.notifier).selectCategory(cat);
                      },
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 18),
                  ),

                  // Catalog Section Header & Filter Chips
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            productState.selectedCategory != null
                                ? 'Category: ${productState.selectedCategory}'
                                : 'All Products',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          // In-stock Filter Toggle
                          FilterChip(
                            label: const Text('In Stock Only'),
                            selected: productState.inStockOnly,
                            onSelected: (val) {
                              ref.read(productListControllerProvider.notifier).toggleInStockOnly(val);
                            },
                            selectedColor: AppColors.primaryLight,
                            checkmarkColor: AppColors.primary,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: productState.inStockOnly
                                  ? AppColors.primary
                                  : AppColors.textSecondaryLight,
                            ),
                            backgroundColor: AppColors.surfaceLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: productState.inStockOnly
                                    ? AppColors.primary
                                    : AppColors.borderLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 12),
                  ),

                  // Products Grid State Handling
                  productState.products.when(
                    data: (_) {
                      final products = productState.filteredProducts;

                      if (products.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: EmptyStateView(
                              icon: Icons.search_off_rounded,
                              title: 'No products found',
                              description: productState.hasActiveFilters
                                  ? 'Try adjusting or clearing your filters to see more results.'
                                  : 'No products are currently available in the catalogue.',
                              actionText: productState.hasActiveFilters ? 'Clear Filters' : null,
                              onAction: productState.hasActiveFilters
                                  ? () => ref
                                      .read(productListControllerProvider.notifier)
                                      .clearFilters()
                                  : null,
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, totalItems > 0 ? 90 : 24),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = products[index];
                              return ProductCard(product: product);
                            },
                            childCount: products.length,
                          ),
                        ),
                      );
                    },
                    loading: () => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: LoadingView(message: 'Loading fresh products...'),
                    ),
                    error: (error, _) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorView(
                        message: error.toString(),
                        onRetry: () =>
                            ref.read(productListControllerProvider.notifier).loadProducts(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Floating Bottom Quick Cart Bar (Blinkit / Zepto quick-commerce pattern)
            if (totalItems > 0)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () => context.push('/cart'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$totalItems ${totalItems == 1 ? 'ITEM' : 'ITEMS'}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  '₹${totalAmount.toStringAsFixed(totalAmount.truncateToDouble() == totalAmount ? 0 : 2)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Row(
                          children: [
                            Text(
                              'View Cart',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
