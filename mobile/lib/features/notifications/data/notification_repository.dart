import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> listNotifications();
  Future<NotificationModel> markRead(int id);
}

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<NotificationModel>> listNotifications() async {
    final response = await _apiClient.get(ApiEndpoints.notifications);
    final list = response.data as List<dynamic>;
    return list.map((json) => NotificationModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<NotificationModel> markRead(int id) async {
    final response = await _apiClient.patch(ApiEndpoints.notificationMarkRead(id));
    return NotificationModel.fromJson(response.data as Map<String, dynamic>);
  }
}

/// Global provider for NotificationRepository.
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationRepositoryImpl(apiClient: apiClient);
});
