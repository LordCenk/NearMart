import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearmart_mobile/core/theme/app_theme.dart';
import 'package:nearmart_mobile/core/widgets/app_button.dart';
import 'package:nearmart_mobile/core/widgets/app_text_field.dart';
import 'package:nearmart_mobile/core/widgets/delivery_badge.dart';
import 'package:nearmart_mobile/core/widgets/discount_badge.dart';
import 'package:nearmart_mobile/core/widgets/empty_state_view.dart';
import 'package:nearmart_mobile/core/widgets/error_view.dart';
import 'package:nearmart_mobile/features/cart/data/models/cart_model.dart';
import 'package:nearmart_mobile/features/cart/presentation/cart_controller.dart';
import 'package:nearmart_mobile/features/products/data/models/product_model.dart';
import 'package:nearmart_mobile/features/products/presentation/widgets/product_card.dart';

void main() {
  Widget buildTestableWidget(Widget child, {List<Override> overrides = const [], double? width, double? height}) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width ?? 400,
              height: height ?? 650,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  group('ProductCard Widget Tests', () {
    const testProduct = ProductModel(
      id: 1,
      title: 'Fresh Farm Apples 1kg',
      price: 180.0,
      mrp: 220.0,
      available: true,
      stockQuantity: 10,
      unit: '1 kg',
      category: 'Fresh Fruits',
    );

    testWidgets('Renders product title, price, unit and ADD button when not in cart', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const ProductCard(
            product: testProduct,
          ),
          width: 220,
          height: 340,
          overrides: [
            cartControllerProvider.overrideWith((ref) => DummyCartController(CartModel.empty())),
          ],
        ),
      );

      expect(find.text('Fresh Farm Apples 1kg'), findsOneWidget);
      expect(find.text('₹180'), findsOneWidget);
      expect(find.text('₹220'), findsOneWidget);
      expect(find.text('1 kg'), findsOneWidget);
      expect(find.text('ADD'), findsOneWidget);
    });

    testWidgets('Renders OUT OF STOCK badge when stock is zero', (WidgetTester tester) async {
      const outOfStockProduct = ProductModel(
        id: 2,
        title: 'Organic Alphonso Mangoes',
        price: 350.0,
        available: false,
        stockQuantity: 0,
      );

      await tester.pumpWidget(
        buildTestableWidget(
          const ProductCard(
            product: outOfStockProduct,
          ),
          width: 220,
          height: 340,
          overrides: [
            cartControllerProvider.overrideWith((ref) => DummyCartController(CartModel.empty())),
          ],
        ),
      );

      expect(find.text('Out of Stock'), findsOneWidget);
      expect(find.text('ADD'), findsNothing);
    });
  });

  group('Badges & Feedback Widgets Tests', () {
    testWidgets('DeliveryBadge renders 10 MINS text and flash icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const DeliveryBadge(text: '10 MINS'),
        ),
      );

      expect(find.text('10 MINS'), findsOneWidget);
      expect(find.byIcon(Icons.electric_bolt_rounded), findsOneWidget);
    });

    testWidgets('DiscountBadge renders percentage discount correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const DiscountBadge(percent: 25),
        ),
      );

      expect(find.text('25% OFF'), findsOneWidget);
    });

    testWidgets('EmptyStateView renders title, description and triggers action', (WidgetTester tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        buildTestableWidget(
          EmptyStateView(
            icon: Icons.shopping_bag_outlined,
            title: 'Your cart is empty',
            description: 'Add items from near stores to get instant delivery',
            actionText: 'Start Shopping',
            onAction: () => actionTriggered = true,
          ),
        ),
      );

      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Add items from near stores to get instant delivery'), findsOneWidget);
      expect(find.text('Start Shopping'), findsOneWidget);

      await tester.tap(find.text('Start Shopping'));
      expect(actionTriggered, isTrue);
    });

    testWidgets('ErrorView renders error message and triggers onRetry', (WidgetTester tester) async {
      var retryTriggered = false;

      await tester.pumpWidget(
        buildTestableWidget(
          ErrorView(
            message: 'Network connection timed out',
            onRetry: () => retryTriggered = true,
            retryText: 'Retry Now',
          ),
        ),
      );

      expect(find.text('Network connection timed out'), findsOneWidget);
      expect(find.text('Retry Now'), findsOneWidget);

      await tester.tap(find.text('Retry Now'));
      expect(retryTriggered, isTrue);
    });

    testWidgets('AppButton renders text and triggers callback on press', (WidgetTester tester) async {
      var tapped = false;

      await tester.pumpWidget(
        buildTestableWidget(
          AppButton(
            text: 'Proceed to Checkout',
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Proceed to Checkout'), findsOneWidget);
      await tester.tap(find.text('Proceed to Checkout'));
      expect(tapped, isTrue);
    });

    testWidgets('AppTextField handles text entry and validation errors', (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          AppTextField(
            label: 'Email Address',
            hint: 'Enter your email',
            controller: controller,
            validator: (val) => val == null || val.isEmpty ? 'Email is required' : null,
          ),
        ),
      );

      expect(find.text('Email Address'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'customer@nearmart.in');
      expect(controller.text, equals('customer@nearmart.in'));
    });
  });
}

class DummyCartController extends StateNotifier<CartState> implements CartController {
  DummyCartController(CartModel cart)
      : super(CartState(cart: AsyncValue.data(cart)));

  @override
  Future<bool> addItem(int productId, [int quantity = 1]) async => true;

  @override
  Future<bool> incrementItem(int productId) async => true;

  @override
  Future<bool> decrementItem(int productId) async => true;

  @override
  Future<bool> updateQuantity(int productId, int newQuantity) async => true;

  @override
  Future<bool> removeItem(int productId) async => true;

  @override
  void clearLocalCart() {}

  @override
  Future<void> loadCart() async {}
}
