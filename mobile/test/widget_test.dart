import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearmart_mobile/app.dart';
import 'package:nearmart_mobile/core/storage/secure_storage_service.dart';
import 'package:nearmart_mobile/core/websocket/inventory_socket_service.dart';
import 'package:nearmart_mobile/core/websocket/tracking_socket_service.dart';
import 'package:nearmart_mobile/features/products/data/models/product_model.dart';
import 'package:nearmart_mobile/features/products/data/product_repository.dart';

class FakeInventorySocketService extends InventorySocketService {
  @override
  void connect() {}

  @override
  void dispose() {}
}

class FakeTrackingSocketService extends TrackingSocketService {
  FakeTrackingSocketService() : super(storageService: SecureStorageService());

  @override
  Future<void> connect() async {}

  @override
  void dispose() {}
}

class FakeProductRepository implements ProductRepository {
  @override
  Future<List<ProductModel>> listAvailable() async => [];

  @override
  Future<ProductModel> getById(int id) async => throw UnimplementedError();

  @override
  Future<VendorModel> getVendor(int id) async => throw UnimplementedError();

  @override
  Future<List<ProductModel>> listByVendor(int id) async => [];
}

void main() {
  testWidgets('NearmartApp renders initial screen successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productRepositoryProvider.overrideWithValue(FakeProductRepository()),
          inventorySocketServiceProvider.overrideWithValue(FakeInventorySocketService()),
          inventoryStreamProvider.overrideWith((ref) => const Stream.empty()),
          trackingSocketServiceProvider.overrideWithValue(FakeTrackingSocketService()),
          trackingStreamProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: const NearmartApp(),
      ),
    );

    // Initial frame loads
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Verify Nearmart app initialized
    expect(find.byType(NearmartApp), findsOneWidget);
  });
}
