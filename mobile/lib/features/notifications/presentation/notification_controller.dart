import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/models/notification_model.dart';
import '../data/notification_repository.dart';

class NotificationController extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  final NotificationRepository _repository;
  final Ref _ref;

  NotificationController({
    required NotificationRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(const AsyncValue.loading()) {
    _ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated &&
          prev?.status != AuthStatus.authenticated) {
        loadNotifications();
      } else if (next.status == AuthStatus.unauthenticated) {
        state = const AsyncValue.data([]);
      }
    });

    final currentAuth = _ref.read(authControllerProvider);
    if (currentAuth.status == AuthStatus.authenticated) {
      loadNotifications();
    } else {
      state = const AsyncValue.data([]);
    }
  }

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final list = await _repository.listNotifications();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markRead(int id) async {
    final current = state.value;
    if (current == null) return;

    try {
      final updated = await _repository.markRead(id);
      final updatedList = current.map((n) => n.id == id ? updated : n).toList();
      state = AsyncValue.data(updatedList);
    } catch (_) {
      // optimistic or silent failure
    }
  }

  int get unreadCount => state.value?.where((n) => !n.read).length ?? 0;
}

/// Global provider for NotificationController.
final notificationControllerProvider =
    StateNotifierProvider<NotificationController, AsyncValue<List<NotificationModel>>>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return NotificationController(repository: repository, ref: ref);
});
