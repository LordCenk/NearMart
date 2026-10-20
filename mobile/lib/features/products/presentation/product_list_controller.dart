import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/websocket/inventory_socket_service.dart';
import '../data/models/product_model.dart';
import '../data/product_repository.dart';

class ProductListState {
  final AsyncValue<List<ProductModel>> products;
  final String searchTerm;
  final String? selectedCategory;
  final int? selectedVendorId;
  final bool inStockOnly;
  final double? minPrice;
  final double? maxPrice;

  const ProductListState({
    required this.products,
    this.searchTerm = '',
    this.selectedCategory,
    this.selectedVendorId,
    this.inStockOnly = false,
    this.minPrice,
    this.maxPrice,
  });

  ProductListState copyWith({
    AsyncValue<List<ProductModel>>? products,
    String? searchTerm,
    String? selectedCategory,
    int? selectedVendorId,
    bool? inStockOnly,
    double? minPrice,
    double? maxPrice,
    bool clearCategory = false,
    bool clearVendor = false,
  }) {
    return ProductListState(
      products: products ?? this.products,
      searchTerm: searchTerm ?? this.searchTerm,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      selectedVendorId: clearVendor ? null : (selectedVendorId ?? this.selectedVendorId),
      inStockOnly: inStockOnly ?? this.inStockOnly,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }

  /// Computed filtered list matching CustomerHome.jsx logic on the web.
  List<ProductModel> get filteredProducts {
    final list = products.value;
    if (list == null) return [];

    final term = searchTerm.trim().toLowerCase();

    return list.filter((product) {
      if (term.isNotEmpty) {
        final haystack = '${product.title} ${product.description ?? ''}'.toLowerCase();
        if (!haystack.includes(term)) return false;
      }
      if (selectedCategory != null && product.category != selectedCategory) {
        return false;
      }
      if (selectedVendorId != null && product.vendorId != selectedVendorId) {
        return false;
      }
      if (inStockOnly && product.isOutOfStock) {
        return false;
      }
      if (minPrice != null && product.price < minPrice!) {
        return false;
      }
      if (maxPrice != null && product.price > maxPrice!) {
        return false;
      }
      return true;
    }).toList();
  }

  bool get hasActiveFilters =>
      searchTerm.isNotEmpty ||
      selectedCategory != null ||
      selectedVendorId != null ||
      inStockOnly ||
      minPrice != null ||
      maxPrice != null;
}

extension _IterableFilter on List<ProductModel> {
  Iterable<ProductModel> filter(bool Function(ProductModel) test) {
    return where(test);
  }
}

extension _StringIncludes on String {
  bool includes(String query) => contains(query);
}

class ProductListController extends StateNotifier<ProductListState> {
  final ProductRepository _repository;
  final Ref _ref;

  ProductListController({
    required ProductRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(const ProductListState(products: AsyncValue.loading())) {
    loadProducts();
    _subscribeToInventoryUpdates();
  }

  Future<void> loadProducts() async {
    state = state.copyWith(products: const AsyncValue.loading());
    try {
      final items = await _repository.listAvailable();
      state = state.copyWith(products: AsyncValue.data(items));
    } catch (e, st) {
      state = state.copyWith(products: AsyncValue.error(e, st));
    }
  }

  void setSearchTerm(String term) {
    state = state.copyWith(searchTerm: term);
  }

  void selectCategory(String? category) {
    if (state.selectedCategory == category) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void selectVendor(int? vendorId) {
    if (state.selectedVendorId == vendorId) {
      state = state.copyWith(clearVendor: true);
    } else {
      state = state.copyWith(selectedVendorId: vendorId);
    }
  }

  void toggleInStockOnly(bool value) {
    state = state.copyWith(inStockOnly: value);
  }

  void clearFilters() {
    state = state.copyWith(
      searchTerm: '',
      clearCategory: true,
      clearVendor: true,
      inStockOnly: false,
      minPrice: null,
      maxPrice: null,
    );
  }

  void _subscribeToInventoryUpdates() {
    _ref.listen<AsyncValue<InventoryUpdateEvent>>(inventoryStreamProvider, (prev, next) {
      next.whenData((event) {
        final currentProducts = state.products.value;
        if (currentProducts == null) return;

        final updated = currentProducts.map((p) {
          if (p.id == event.productId) {
            return p.copyWith(stockQuantity: event.stockQuantity);
          }
          return p;
        }).toList();

        state = state.copyWith(products: AsyncValue.data(updated));
      });
    });
  }
}

/// Global provider for ProductListController.
final productListControllerProvider =
    StateNotifierProvider<ProductListController, ProductListState>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductListController(repository: repository, ref: ref);
});
