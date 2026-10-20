import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/websocket/tracking_socket_service.dart';
import '../data/models/order_model.dart';
import '../data/order_repository.dart';
import 'order_list_controller.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  OrderModel? _order;
  bool _loading = true;
  String? _error;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _fetchOrder();
  }

  Future<void> _fetchOrder() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = ref.read(orderRepositoryProvider);
      final order = await repo.getOrder(widget.orderId);
      if (mounted) {
        setState(() {
          _order = order;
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

  Future<void> _handleRetryPayment() async {
    if (_order == null) return;
    setState(() {
      _retrying = true;
    });

    try {
      final repo = ref.read(orderRepositoryProvider);
      final updated = await repo.retryPayment(_order!.id);
      // Simulate/trigger payment verify
      await repo.verifyPayment(
        orderId: updated.id,
        razorpayOrderId: updated.razorpayOrderId ?? 'order_${updated.id}',
        razorpayPaymentId: 'pay_${DateTime.now().millisecondsSinceEpoch}',
        razorpaySignature: 'sig_retry_verified',
      );
      await _fetchOrder();
      ref.read(orderListControllerProvider.notifier).loadOrders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment retry error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _retrying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to real-time tracking events
    ref.listen<AsyncValue<OrderTrackingUpdateEvent>>(trackingStreamProvider, (prev, next) {
      next.whenData((event) {
        if (_order != null && event.orderId == widget.orderId) {
          final updatedItems = _order!.items.map((item) {
            if (item.id == event.itemId) {
              return item.copyWith(fulfillmentStatus: event.fulfillmentStatus);
            }
            return item;
          }).toList();

          setState(() {
            _order = _order!.copyWith(items: updatedItems);
          });
        }
      });
    });

    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const LoadingView(message: 'Loading order details...'),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: _error ?? 'Order details unavailable',
          onRetry: _fetchOrder,
        ),
      );
    }

    final order = _order!;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Order #${order.id}'),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _fetchOrder,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Order Status Hero Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order.id}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                        _buildStatusBadge(order.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Placed on ${dateFormat.format(order.createdAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Live Delivery Timeline
                    _buildTrackingTimeline(order),

                    if (order.isPaymentPending || order.isPaymentFailed) ...[
                      const SizedBox(height: 16),
                      AppButton(
                        text: 'Retry Payment (₹${order.total.toStringAsFixed(2)})',
                        isLoading: _retrying,
                        onPressed: _handleRetryPayment,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Items Header
              Text(
                'Items in this Order (${order.items.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 10),

              // Items Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: order.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = order.items[index];

                    return Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.codeBgLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: item.imageUrl!,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(
                                      Icons.shopping_basket_outlined,
                                      size: 22,
                                      color: AppColors.textSecondaryLight,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '${item.quantity} × ₹${item.unitPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFulfillmentBadge(item.fulfillmentStatus),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${item.lineTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Payment Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Details',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Items Total', style: TextStyle(color: AppColors.textSecondaryLight)),
                        Text('₹${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Delivery', style: TextStyle(color: AppColors.textSecondaryLight)),
                        Text('FREE', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.emeraldGreen)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Paid', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        Text('₹${order.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackingTimeline(OrderModel order) {
    final isPlaced = order.isPlaced;
    final anyShipped = order.items.any((i) => i.fulfillmentStatus == 'SHIPPED');
    final anyOut = order.items.any((i) => i.fulfillmentStatus == 'OUT_FOR_DELIVERY');
    final allDelivered = order.items.isNotEmpty && order.items.every((i) => i.fulfillmentStatus == 'DELIVERED');

    return Column(
      children: [
        _buildTimelineStep('Order Placed', 'Confirmed & verified', isPlaced),
        _buildTimelineStep('Store Preparing', 'Packed with care', isPlaced || anyShipped),
        _buildTimelineStep('Out for Delivery', '10-minute lightning delivery', anyShipped || anyOut),
        _buildTimelineStep('Delivered', 'Enjoy your essentials!', allDelivered, isLast: true),
      ],
    );
  }

  Widget _buildTimelineStep(String title, String subtitle, bool isCompleted, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.emeraldGreen : AppColors.codeBgLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? AppColors.emeraldGreen : AppColors.borderLight,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 28,
                color: isCompleted ? AppColors.emeraldGreen : AppColors.borderLight,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isCompleted ? FontWeight.w800 : FontWeight.w600,
                color: isCompleted ? AppColors.textPrimaryLight : AppColors.textSecondaryLight,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;

    switch (status) {
      case 'PLACED':
        bg = AppColors.greenLight;
        fg = AppColors.emeraldGreen;
        break;
      case 'PENDING_PAYMENT':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        break;
      case 'PAYMENT_FAILED':
        bg = AppColors.redLight;
        fg = AppColors.red;
        break;
      default:
        bg = AppColors.codeBgLight;
        fg = AppColors.textSecondaryLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildFulfillmentBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
