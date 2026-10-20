import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/cart_model.dart';

abstract class CartRepository {
  Future<CartModel> getCart();
  Future<CartModel> addItem(int productId, int quantity);
  Future<CartModel> updateQuantity(int productId, int quantity);
  Future<CartModel> removeItem(int productId);
}

class CartRepositoryImpl implements CartRepository {
  final ApiClient _apiClient;

  CartRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<CartModel> getCart() async {
    final response = await _apiClient.get(ApiEndpoints.cart);
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> addItem(int productId, int quantity) async {
    final response = await _apiClient.post(
      ApiEndpoints.cartItems,
      data: {'productId': productId, 'quantity': quantity},
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> updateQuantity(int productId, int quantity) async {
    final response = await _apiClient.put(
      ApiEndpoints.cartItemByProductId(productId),
      data: {'quantity': quantity},
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> removeItem(int productId) async {
    final response = await _apiClient.delete(
      ApiEndpoints.cartItemByProductId(productId),
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }
}

/// Global provider for CartRepository.
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CartRepositoryImpl(apiClient: apiClient);
});
