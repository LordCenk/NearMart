import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exceptions.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/cart_repository.dart';
import '../data/models/cart_model.dart';

class CartState {
  final AsyncValue<CartModel> cart;
  final Set<int> busyProductIds;
  final Map<int, String> itemErrors;

  const CartState({
    required this.cart,
    this.busyProductIds = const {},
    this.itemErrors = const {},
  });

  CartState copyWith({
    AsyncValue<CartModel>? cart,
    Set<int>? busyProductIds,
    Map<int, String>? itemErrors,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      busyProductIds: busyProductIds ?? this.busyProductIds,
      itemErrors: itemErrors ?? this.itemErrors,
    );
  }
}

class CartController extends StateNotifier<CartState> {
  final CartRepository _repository;
  final Ref _ref;

  CartController({
    required CartRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(CartState(cart: AsyncValue.data(CartModel.empty()))) {
    // Automatically load cart when authenticated
    _ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated &&
          (prev?.status != AuthStatus.authenticated)) {
        loadCart();
      } else if (next.status == AuthStatus.unauthenticated) {
        state = CartState(cart: AsyncValue.data(CartModel.empty()));
      }
    });

    final currentAuth = _ref.read(authControllerProvider);
    if (currentAuth.status == AuthStatus.authenticated) {
      loadCart();
    }
  }

  Future<void> loadCart() async {
    state = state.copyWith(cart: const AsyncValue.loading());
    try {
      final cart = await _repository.getCart();
      state = state.copyWith(cart: AsyncValue.data(cart));
    } catch (e, st) {
      state = state.copyWith(cart: AsyncValue.error(e, st));
    }
  }

  Future<bool> addItem(int productId, [int quantity = 1]) async {
    if (state.busyProductIds.contains(productId)) return false;

    _setBusy(productId, true);
    _clearItemError(productId);

    try {
      final updatedCart = await _repository.addItem(productId, quantity);
      state = state.copyWith(cart: AsyncValue.data(updatedCart));
      return true;
    } on ApiException catch (e) {
      _setItemError(productId, e.message);
      return false;
    } catch (_) {
      _setItemError(productId, 'Failed to add item to cart');
      return false;
    } finally {
      _setBusy(productId, false);
    }
  }

  Future<bool> incrementItem(int productId) async {
    final currentQty = state.cart.value?.quantityFor(productId) ?? 0;
    return updateQuantity(productId, currentQty + 1);
  }

  Future<bool> decrementItem(int productId) async {
    final currentQty = state.cart.value?.quantityFor(productId) ?? 0;
    if (currentQty <= 1) {
      return removeItem(productId);
    }
    return updateQuantity(productId, currentQty - 1);
  }

  Future<bool> updateQuantity(int productId, int newQuantity) async {
    if (state.busyProductIds.contains(productId)) return false;

    _setBusy(productId, true);
    _clearItemError(productId);

    try {
      final updatedCart = await _repository.updateQuantity(productId, newQuantity);
      state = state.copyWith(cart: AsyncValue.data(updatedCart));
      return true;
    } on ApiException catch (e) {
      _setItemError(productId, e.message);
      return false;
    } catch (_) {
      _setItemError(productId, 'Failed to update quantity');
      return false;
    } finally {
      _setBusy(productId, false);
    }
  }

  Future<bool> removeItem(int productId) async {
    if (state.busyProductIds.contains(productId)) return false;

    _setBusy(productId, true);
    _clearItemError(productId);

    try {
      final updatedCart = await _repository.removeItem(productId);
      state = state.copyWith(cart: AsyncValue.data(updatedCart));
      return true;
    } on ApiException catch (e) {
      _setItemError(productId, e.message);
      return false;
    } catch (_) {
      _setItemError(productId, 'Failed to remove item');
      return false;
    } finally {
      _setBusy(productId, false);
    }
  }

  /// Call after checkout completes to reset local cart state
  void clearLocalCart() {
    state = state.copyWith(cart: AsyncValue.data(CartModel.empty()));
  }

  void _setBusy(int productId, bool busy) {
    final updated = Set<int>.from(state.busyProductIds);
    if (busy) {
      updated.add(productId);
    } else {
      updated.remove(productId);
    }
    state = state.copyWith(busyProductIds: updated);
  }

  void _setItemError(int productId, String error) {
    final updated = Map<int, String>.from(state.itemErrors);
    updated[productId] = error;
    state = state.copyWith(itemErrors: updated);
  }

  void _clearItemError(int productId) {
    if (!state.itemErrors.containsKey(productId)) return;
    final updated = Map<int, String>.from(state.itemErrors);
    updated.remove(productId);
    state = state.copyWith(itemErrors: updated);
  }
}

/// Global provider for CartController.
final cartControllerProvider = StateNotifierProvider<CartController, CartState>((ref) {
  final repository = ref.watch(cartRepositoryProvider);
  return CartController(repository: repository, ref: ref);
});
