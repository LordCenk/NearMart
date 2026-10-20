import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/delivery_badge.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../orders/data/models/order_model.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/presentation/order_list_controller.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _isProcessing = false;
  String? _errorMessage;

  Future<void> _handlePlaceOrder() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final orderRepo = ref.read(orderRepositoryProvider);
      // 1. Create order through backend (converts cart items to order, clears cart server-side)
      final order = await orderRepo.placeOrder();

      // 2. Synchronize local cart state
      ref.read(cartControllerProvider.notifier).clearLocalCart();

      if (!mounted) return;

      // 3. Prompt user with Payment Simulation / Launch Modal
      _showPaymentGatewayModal(order);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Order placement failed. Please try again.';
          _isProcessing = false;
        });
      }
    }
  }

  void _showPaymentGatewayModal(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Complete Payment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Order #${order.id}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Razorpay Order: ${order.razorpayOrderId ?? 'N/A'}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
              ),
              const SizedBox(height: 4),
              Text(
                'Amount: ₹${order.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 20),

              // Button 1: Complete and Verify with Backend
              AppButton(
                text: 'Confirm & Verify Payment',
                icon: Icons.check_circle_outline,
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _verifyPayment(order, isMockSuccess: true);
                },
              ),
              const SizedBox(height: 10),

              // Button 2: Simulate Payment Failure
              AppButton(
                text: 'Simulate Payment Failure',
                isOutlined: true,
                textColor: AppColors.red,
                backgroundColor: AppColors.red,
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _verifyPayment(order, isMockSuccess: false);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _verifyPayment(OrderModel order, {required bool isMockSuccess}) async {
    setState(() {
      _isProcessing = true;
    });

    final orderRepo = ref.read(orderRepositoryProvider);
    try {
      final rzpOrderId = order.razorpayOrderId ?? 'order_${order.id}';
      final paymentId = isMockSuccess ? 'pay_${DateTime.now().millisecondsSinceEpoch}' : 'pay_failed';
      // In production Razorpay, signature is generated with keySecret.
      // In dev mode with dummy keys, we send standard callback parameters.
      final signature = isMockSuccess ? 'sig_valid_payment_verification' : 'invalid_sig';

      await orderRepo.verifyPayment(
        orderId: order.id,
        razorpayOrderId: rzpOrderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
      );

      // Refresh orders list
      ref.read(orderListControllerProvider.notifier).loadOrders();

      if (mounted) {
        context.go('/orders/${order.id}');
      }
    } on ApiException catch (_) {
      // Backend rejected signature or verification failed -> order marked PAYMENT_FAILED server-side
      ref.read(orderListControllerProvider.notifier).loadOrders();
      if (mounted) {
        context.go('/orders/${order.id}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final cart = cartState.cart.value;

    final itemTotal = cart?.total ?? 0.0;
    const handlingFee = 5.0;
    final grandTotal = itemTotal + handlingFee;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Error banner if any
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.redLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.red,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Delivery Address Card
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Delivery Address',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                      const DeliveryBadge(text: '10 MINS'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user != null ? '${user.username} (Primary)' : 'Customer',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Flat 402, Nearmart Residency, Hyperlocal Express Delivery Zone, Bangalore',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Payment Option Card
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
                    'Payment Mode',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: AppColors.primary, size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Razorpay Standard Checkout',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                'UPI, Cards, NetBanking & Wallets',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order Summary Card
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
                    'Order Summary',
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
                      const Text('Total Items', style: TextStyle(color: AppColors.textSecondaryLight)),
                      Text('${cart?.totalItemCount ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Items Total', style: TextStyle(color: AppColors.textSecondaryLight)),
                      Text('₹${itemTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Delivery Partner Fee', style: TextStyle(color: AppColors.textSecondaryLight)),
                      Text('FREE', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.emeraldGreen)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Handling Fee', style: TextStyle(color: AppColors.textSecondaryLight)),
                      Text('₹5.00', style: TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Payable',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '₹${grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            AppButton(
              text: 'Pay & Place Order (₹${grandTotal.toStringAsFixed(2)})',
              isLoading: _isProcessing,
              onPressed: _handlePlaceOrder,
            ),
          ],
        ),
      ),
    );
  }
}
