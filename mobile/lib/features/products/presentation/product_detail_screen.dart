import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/delivery_badge.dart';
import '../../../core/widgets/discount_badge.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../cart/presentation/cart_controller.dart';
import '../data/models/product_model.dart';
import '../data/product_repository.dart';
import 'widgets/product_card.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ProductModel? _product;
  List<ProductModel> _vendorProducts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final repo = ref.read(productRepositoryProvider);
    try {
      final product = await repo.getById(widget.productId);
      List<ProductModel> vendorItems = [];
      if (product.vendorId != null) {
        try {
          final allVendorItems = await repo.listByVendor(product.vendorId!);
          vendorItems = allVendorItems.where((p) => p.id != product.id).toList();
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _product = product;
          _vendorProducts = vendorItems;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const LoadingView(message: 'Loading product details...'),
      );
    }

    if (_error != null || _product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: _error ?? 'Product not found',
          onRetry: _fetchDetails,
        ),
      );
    }

    final product = _product!;
    final cartState = ref.watch(cartControllerProvider);
    final quantityInCart = cartState.cart.value?.quantityFor(product.id) ?? 0;
    final isBusy = cartState.busyProductIds.contains(product.id);
    final isOutOfStock = product.isOutOfStock;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          border: const Border(top: BorderSide(color: AppColors.borderLight)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Price',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                  ),
                  Row(
                    children: [
                      Text(
                        '₹${product.price.toStringAsFixed(product.price.truncateToDouble() == product.price ? 0 : 2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      if (product.mrp != null && product.mrp! > product.price) ...[
                        const SizedBox(width: 6),
                        Text(
                          '₹${product.mrp!.toStringAsFixed(product.mrp!.truncateToDouble() == product.mrp! ? 0 : 2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondaryLight,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: isOutOfStock
                    ? Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.codeBgLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Out of Stock',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      )
                    : quantityInCart == 0
                        ? AppButton(
                            text: 'Add to Cart',
                            icon: Icons.add_shopping_cart,
                            isLoading: isBusy,
                            onPressed: () {
                              ref.read(cartControllerProvider.notifier).addItem(product.id);
                            },
                          )
                        : Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, color: Colors.white),
                                  onPressed: isBusy
                                      ? null
                                      : () {
                                          ref
                                              .read(cartControllerProvider.notifier)
                                              .decrementItem(product.id);
                                        },
                                ),
                                Text(
                                  '$quantityInCart in cart',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, color: Colors.white),
                                  onPressed: isBusy
                                      ? null
                                      : () {
                                          ref
                                              .read(cartControllerProvider.notifier)
                                              .incrementItem(product.id);
                                        },
                                ),
                              ],
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Big Hero Image
            Container(
              height: 280,
              color: Colors.white,
              child: Stack(
                children: [
                  Center(
                    child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: product.imageUrl!,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(color: AppColors.primary),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.image_not_supported_outlined,
                              size: 48,
                              color: AppColors.textSecondaryLight,
                            ),
                          )
                        : const Icon(
                            Icons.shopping_basket_outlined,
                            size: 64,
                            color: AppColors.textSecondaryLight,
                          ),
                  ),

                  if (product.discountPercent > 0)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: DiscountBadge(percent: product.discountPercent),
                    ),

                  const Positioned(
                    bottom: 16,
                    left: 16,
                    child: DeliveryBadge(text: '⚡ Instant 10-Min Delivery'),
                  ),
                ],
              ),
            ),

            // Product Details Section
            Container(
              color: AppColors.surfaceLight,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),

                  if (product.unit != null && product.unit!.isNotEmpty) ...[
                    Text(
                      product.unit!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Vendor Store pill link
                  if (product.storeName != null && product.vendorId != null) ...[
                    GestureDetector(
                      onTap: () => context.push('/vendor/${product.vendorId}'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primaryBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.storefront_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text(
                              'Sold by ${product.storeName!}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Divider(),
                  const SizedBox(height: 12),

                  const Text(
                    'Product Information',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description != null && product.description!.isNotEmpty
                        ? product.description!
                        : 'No additional description provided for this product.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondaryLight,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            // Related Products from the same vendor
            if (_vendorProducts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'More from ${_product?.storeName ?? 'this store'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _vendorProducts.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = _vendorProducts[index];
                    return SizedBox(
                      width: 160,
                      child: ProductCard(product: item, showStoreName: false),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}
