import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/product_model.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> listAvailable();
  Future<ProductModel> getById(int id);
  Future<VendorModel> getVendor(int id);
  Future<List<ProductModel>> listByVendor(int id);
}

class ProductRepositoryImpl implements ProductRepository {
  final ApiClient _apiClient;

  ProductRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<ProductModel>> listAvailable() async {
    final response = await _apiClient.get(ApiEndpoints.products);
    final list = response.data as List<dynamic>;
    return list.map((json) => ProductModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<ProductModel> getById(int id) async {
    final response = await _apiClient.get(ApiEndpoints.productById(id));
    return ProductModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VendorModel> getVendor(int id) async {
    final response = await _apiClient.get(ApiEndpoints.vendorById(id));
    return VendorModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<ProductModel>> listByVendor(int id) async {
    final response = await _apiClient.get(ApiEndpoints.vendorProducts(id));
    final list = response.data as List<dynamic>;
    return list.map((json) => ProductModel.fromJson(json as Map<String, dynamic>)).toList();
  }
}

/// Global provider for ProductRepository.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductRepositoryImpl(apiClient: apiClient);
});
