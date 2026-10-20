import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/order_model.dart';

abstract class OrderRepository {
  Future<OrderModel> placeOrder();
  Future<List<OrderModel>> listOrders();
  Future<OrderModel> getOrder(int id);
  Future<OrderModel> verifyPayment({
    required int orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
  Future<OrderModel> retryPayment(int orderId);
}

class OrderRepositoryImpl implements OrderRepository {
  final ApiClient _apiClient;

  OrderRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<OrderModel> placeOrder() async {
    final response = await _apiClient.post(ApiEndpoints.orders);
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<OrderModel>> listOrders() async {
    final response = await _apiClient.get(ApiEndpoints.orders);
    final list = response.data as List<dynamic>;
    return list.map((json) => OrderModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<OrderModel> getOrder(int id) async {
    final response = await _apiClient.get(ApiEndpoints.orderById(id));
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> verifyPayment({
    required int orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.verifyPayment(orderId),
      data: {
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      },
    );
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> retryPayment(int orderId) async {
    final response = await _apiClient.post(ApiEndpoints.retryPayment(orderId));
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }
}

/// Global provider for OrderRepository.
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return OrderRepositoryImpl(apiClient: apiClient);
});
