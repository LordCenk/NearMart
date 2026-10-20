import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearmart_mobile/core/constants/api_endpoints.dart';
import 'package:nearmart_mobile/core/network/api_client.dart';
import 'package:nearmart_mobile/features/auth/data/auth_repository.dart';
import 'package:nearmart_mobile/features/auth/data/models/auth_models.dart';
import 'package:nearmart_mobile/features/cart/data/cart_repository.dart';
import 'package:nearmart_mobile/features/orders/data/order_repository.dart';
import 'package:nearmart_mobile/features/products/data/product_repository.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient mockApiClient;

  setUp(() {
    mockApiClient = MockApiClient();
  });

  group('AuthRepository Unit Tests', () {
    test('login successfully authenticates against /api/auth/login', () async {
      final repository = AuthRepositoryImpl(apiClient: mockApiClient);

      final authResponseJson = {
        'token': 'mock_jwt_token',
        'userId': 1,
        'username': 'user@nearmart.in',
        'role': 'CUSTOMER',
      };

      when(() => mockApiClient.post(
            ApiEndpoints.login,
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ApiEndpoints.login),
            statusCode: 200,
            data: authResponseJson,
          ));

      final result = await repository.login(
        const LoginRequest(username: 'user@nearmart.in', password: 'Password123!'),
      );

      expect(result.token, equals('mock_jwt_token'));
      expect(result.username, equals('user@nearmart.in'));
      verify(() => mockApiClient.post(ApiEndpoints.login, data: any(named: 'data'))).called(1);
    });

    test('register calls backend /api/auth/register', () async {
      final repository = AuthRepositoryImpl(apiClient: mockApiClient);

      when(() => mockApiClient.post(
            ApiEndpoints.register,
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ApiEndpoints.register),
            statusCode: 201,
            data: {'token': 'mock_jwt', 'userId': 2, 'username': 'new_user', 'role': 'CUSTOMER'},
          ));

      final result = await repository.register(
        const RegisterRequest(
          username: 'new_user',
          email: 'new@nearmart.in',
          password: 'Password123!',
          displayName: 'New Customer',
          address: '123 Indiranagar, Bengaluru',
          phoneNumber: '9876543210',
        ),
      );

      expect(result.username, equals('new_user'));
      verify(() => mockApiClient.post(ApiEndpoints.register, data: any(named: 'data'))).called(1);
    });
  });

  group('ProductRepository Unit Tests', () {
    test('listAvailable retrieves and parses list of products', () async {
      final repository = ProductRepositoryImpl(apiClient: mockApiClient);

      final productsJson = [
        {
          'id': 1,
          'title': 'Fresh Organic Milk 1L',
          'price': 65.0,
          'available': true,
          'stockQuantity': 50,
          'category': 'Dairy, Bread & Eggs',
        },
        {
          'id': 2,
          'title': 'Whole Wheat Bread 400g',
          'price': 45.0,
          'available': true,
          'stockQuantity': 25,
          'category': 'Dairy, Bread & Eggs',
        }
      ];

      when(() => mockApiClient.get(ApiEndpoints.products)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.products),
          statusCode: 200,
          data: productsJson,
        ),
      );

      final products = await repository.listAvailable();

      expect(products.length, equals(2));
      expect(products[0].title, equals('Fresh Organic Milk 1L'));
      expect(products[1].price, equals(45.0));
      verify(() => mockApiClient.get(ApiEndpoints.products)).called(1);
    });

    test('getById retrieves a single product by ID', () async {
      final repository = ProductRepositoryImpl(apiClient: mockApiClient);

      when(() => mockApiClient.get(ApiEndpoints.productById(101))).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.productById(101)),
          statusCode: 200,
          data: {
            'id': 101,
            'title': 'Amul Butter 500g',
            'price': 275.0,
            'available': true,
            'stockQuantity': 15,
          },
        ),
      );

      final product = await repository.getById(101);

      expect(product.id, equals(101));
      expect(product.title, equals('Amul Butter 500g'));
      verify(() => mockApiClient.get(ApiEndpoints.productById(101))).called(1);
    });
  });

  group('CartRepository Unit Tests', () {
    test('getCart retrieves active customer cart', () async {
      final repository = CartRepositoryImpl(apiClient: mockApiClient);

      final cartJson = {
        'cartId': 1,
        'userId': 10,
        'total': 130.0,
        'items': [
          {
            'productId': 1,
            'productTitle': 'Fresh Organic Milk 1L',
            'quantity': 2,
            'price': 65.0,
            'lineTotal': 130.0,
          }
        ]
      };

      when(() => mockApiClient.get(ApiEndpoints.cart)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.cart),
          statusCode: 200,
          data: cartJson,
        ),
      );

      final cart = await repository.getCart();

      expect(cart.total, equals(130.0));
      expect(cart.items.length, equals(1));
      expect(cart.items.first.quantity, equals(2));
      verify(() => mockApiClient.get(ApiEndpoints.cart)).called(1);
    });

    test('addItem adds an item to cart and returns updated cart', () async {
      final repository = CartRepositoryImpl(apiClient: mockApiClient);

      when(() => mockApiClient.post(
            ApiEndpoints.cartItems,
            data: {'productId': 1, 'quantity': 1},
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ApiEndpoints.cartItems),
            statusCode: 200,
            data: {
              'id': 1,
              'userId': 10,
              'total': 65.0,
              'items': [
                {
                  'productId': 1,
                  'productTitle': 'Fresh Organic Milk 1L',
                  'quantity': 1,
                  'price': 65.0,
                  'lineTotal': 65.0,
                }
              ]
            },
          ));

      final updatedCart = await repository.addItem(1, 1);

      expect(updatedCart.items.length, equals(1));
      expect(updatedCart.total, equals(65.0));
      verify(() => mockApiClient.post(ApiEndpoints.cartItems, data: {'productId': 1, 'quantity': 1})).called(1);
    });
  });

  group('OrderRepository Unit Tests', () {
    test('placeOrder creates order and returns order with Razorpay metadata', () async {
      final repository = OrderRepositoryImpl(apiClient: mockApiClient);

      final orderResponseJson = {
        'id': 7001,
        'status': 'PENDING_PAYMENT',
        'total': 349.0,
        'razorpayOrderId': 'order_123456',
        'razorpayKeyId': 'rzp_test_abc',
        'amountInPaise': 34900,
        'items': []
      };

      when(() => mockApiClient.post(ApiEndpoints.orders)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.orders),
          statusCode: 200,
          data: orderResponseJson,
        ),
      );

      final order = await repository.placeOrder();

      expect(order.id, equals(7001));
      expect(order.status, equals('PENDING_PAYMENT'));
      expect(order.isPaymentPending, isTrue);
      expect(order.razorpayOrderId, equals('order_123456'));
      expect(order.amountInPaise, equals(34900));
      verify(() => mockApiClient.post(ApiEndpoints.orders)).called(1);
    });

    test('verifyPayment calls backend endpoint to verify Razorpay signature', () async {
      final repository = OrderRepositoryImpl(apiClient: mockApiClient);

      final orderVerifiedJson = {
        'id': 7001,
        'status': 'PLACED',
        'total': 349.0,
        'items': []
      };

      when(() => mockApiClient.post(
            ApiEndpoints.verifyPayment(7001),
            data: any(named: 'data'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ApiEndpoints.verifyPayment(7001)),
            statusCode: 200,
            data: orderVerifiedJson,
          ));

      final verifiedOrder = await repository.verifyPayment(
        orderId: 7001,
        razorpayOrderId: 'order_123456',
        razorpayPaymentId: 'pay_789',
        razorpaySignature: 'sig_abc',
      );

      expect(verifiedOrder.id, equals(7001));
      expect(verifiedOrder.status, equals('PLACED'));
      expect(verifiedOrder.isPlaced, isTrue);
      verify(() => mockApiClient.post(
            ApiEndpoints.verifyPayment(7001),
            data: {
              'razorpayOrderId': 'order_123456',
              'razorpayPaymentId': 'pay_789',
              'razorpaySignature': 'sig_abc',
            },
          )).called(1);
    });
  });
}
