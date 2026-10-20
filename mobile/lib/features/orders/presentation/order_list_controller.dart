import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/websocket/tracking_socket_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/models/order_model.dart';
import '../data/order_repository.dart';

class OrderListController extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final OrderRepository _repository;
  final Ref _ref;

  OrderListController({
    required OrderRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(const AsyncValue.loading()) {
    _ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated &&
          prev?.status != AuthStatus.authenticated) {
        loadOrders();
      } else if (next.status == AuthStatus.unauthenticated) {
        state = const AsyncValue.data([]);
      }
    });

    final currentAuth = _ref.read(authControllerProvider);
    if (currentAuth.status == AuthStatus.authenticated) {
      loadOrders();
    } else {
      state = const AsyncValue.data([]);
    }

    _subscribeToLiveTracking();
  }

  Future<void> loadOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _repository.listOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void _subscribeToLiveTracking() {
    _ref.listen<AsyncValue<OrderTrackingUpdateEvent>>(trackingStreamProvider, (prev, next) {
      next.whenData((event) {
        final current = state.value;
        if (current == null) return;

        final updated = current.map((order) {
          if (order.id != event.orderId) return order;

          final updatedItems = order.items.map((item) {
            if (item.id != event.itemId) return item;
            return item.copyWith(fulfillmentStatus: event.fulfillmentStatus);
          }).toList();

          return order.copyWith(items: updatedItems);
        }).toList();

        state = AsyncValue.data(updated);
      });
    });
  }
}

/// Global provider for OrderListController.
final orderListControllerProvider =
    StateNotifierProvider<OrderListController, AsyncValue<List<OrderModel>>>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return OrderListController(repository: repository, ref: ref);
});
