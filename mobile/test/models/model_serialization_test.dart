import 'package:flutter_test/flutter_test.dart';
import 'package:nearmart_mobile/features/auth/data/models/auth_models.dart';
import 'package:nearmart_mobile/features/cart/data/models/cart_model.dart';
import 'package:nearmart_mobile/features/notifications/data/models/notification_model.dart';
import 'package:nearmart_mobile/features/orders/data/models/order_model.dart';
import 'package:nearmart_mobile/features/products/data/models/product_model.dart';

void main() {
  group('ProductModel Serialization Tests', () {
    test('Correctly deserializes Spring Boot ProductResponse JSON', () {
      final json = {
        'id': 101,
        'title': 'Amul Butter 500g',
        'description': 'Delicious pasteurised salted butter made from fresh cream.',
        'price': 275.0,
        'available': true,
        'createdAt': '2026-03-01T10:00:00Z',
        'vendorId': 5,
        'storeName': 'Sharma Supermarket',
        'stockQuantity': 42,
        'imageUrl': 'https://images.unsplash.com/photo-butter.jpg',
        'mrp': 300.0,
        'unit': '500g',
        'category': 'Dairy, Bread & Eggs',
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, equals(101));
      expect(product.title, equals('Amul Butter 500g'));
      expect(product.price, equals(275.0));
      expect(product.mrp, equals(300.0));
      expect(product.discountPercent, equals(8));
      expect(product.isOutOfStock, isFalse);
      expect(product.storeName, equals('Sharma Supermarket'));
      expect(product.category, equals('Dairy, Bread & Eggs'));
    });

    test('Correctly handles string IDs, missing optional fields and zero stock', () {
      final json = {
        'id': '202',
        'title': 'Aashirvaad Whole Wheat Atta 5kg',
        'price': 240,
        'stockQuantity': 0,
        'available': true,
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, equals(202));
      expect(product.title, equals('Aashirvaad Whole Wheat Atta 5kg'));
      expect(product.price, equals(240.0));
      expect(product.stockQuantity, equals(0));
      expect(product.isOutOfStock, isTrue);
      expect(product.mrp, isNull);
      expect(product.discountPercent, equals(0));
    });
  });

  group('Auth Models Serialization Tests', () {
    test('AuthResponse deserializes JWT, userId, and username correctly', () {
      final json = {
        'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.dummy_token',
        'userId': 99,
        'username': 'customer_sharma',
        'role': 'CUSTOMER',
      };

      final authResponse = AuthResponse.fromJson(json);

      expect(authResponse.token, equals('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.dummy_token'));
      expect(authResponse.userId, equals(99));
      expect(authResponse.username, equals('customer_sharma'));
      expect(authResponse.role, equals('CUSTOMER'));
    });

    test('LoginRequest serializes to correct JSON payload', () {
      const request = LoginRequest(
        username: 'customer_sharma',
        password: 'Password123!',
      );

      final json = request.toJson();

      expect(json['username'], equals('customer_sharma'));
      expect(json['password'], equals('Password123!'));
    });

    test('RegisterRequest serializes role and user fields', () {
      const request = RegisterRequest(
        username: 'rahul99',
        email: 'newuser@example.com',
        password: 'Password123!',
        displayName: 'Rahul Sharma',
        role: 'CUSTOMER',
        address: '123 Indiranagar, Bengaluru',
        phoneNumber: '9876543210',
      );

      final json = request.toJson();

      expect(json['username'], equals('rahul99'));
      expect(json['email'], equals('newuser@example.com'));
      expect(json['role'], equals('CUSTOMER'));
      expect(json['displayName'], equals('Rahul Sharma'));
      expect(json['address'], equals('123 Indiranagar, Bengaluru'));
      expect(json['phoneNumber'], equals('9876543210'));
    });
  });

  group('CartModel Serialization Tests', () {
    test('CartModel deserializes items and total amount correctly', () {
      final json = {
        'cartId': 1,
        'total': 550.0,
        'items': [
          {
            'productId': 101,
            'productTitle': 'Amul Butter 500g',
            'quantity': 2,
            'price': 275.0,
            'lineTotal': 550.0,
            'availableStock': 20,
            'imageUrl': 'https://images.unsplash.com/photo-butter.jpg',
          }
        ]
      };

      final cart = CartModel.fromJson(json);

      expect(cart.cartId, equals(1));
      expect(cart.total, equals(550.0));
      expect(cart.totalItemCount, equals(2));
      expect(cart.items.length, equals(1));
      expect(cart.items.first.productTitle, equals('Amul Butter 500g'));
      expect(cart.items.first.quantity, equals(2));
      expect(cart.items.first.lineTotal, equals(550.0));
    });

    test('CartModel.empty creates valid empty cart state', () {
      final emptyCart = CartModel.empty();
      expect(emptyCart.items, isEmpty);
      expect(emptyCart.total, equals(0.0));
      expect(emptyCart.totalItemCount, equals(0));
    });
  });

  group('OrderModel Serialization Tests', () {
    test('OrderModel deserializes Spring Boot OrderResponse with Razorpay metadata', () {
      final json = {
        'id': 5001,
        'status': 'PLACED',
        'total': 699.0,
        'createdAt': '2026-03-02T14:30:00Z',
        'razorpayOrderId': 'order_NM12345678',
        'razorpayKeyId': 'rzp_test_samplekey123',
        'amountInPaise': 69900,
        'items': [
          {
            'id': 1,
            'productId': 101,
            'productTitle': 'Amul Butter 500g',
            'quantity': 2,
            'unitPrice': 275.0,
            'lineTotal': 550.0,
            'fulfillmentStatus': 'ALLOCATED',
          }
        ]
      };

      final order = OrderModel.fromJson(json);

      expect(order.id, equals(5001));
      expect(order.status, equals('PLACED'));
      expect(order.isPlaced, isTrue);
      expect(order.total, equals(699.0));
      expect(order.razorpayOrderId, equals('order_NM12345678'));
      expect(order.amountInPaise, equals(69900));
      expect(order.items.length, equals(1));
      expect(order.items.first.productTitle, equals('Amul Butter 500g'));
      expect(order.items.first.lineTotal, equals(550.0));
    });
  });

  group('NotificationModel Serialization Tests', () {
    test('NotificationModel deserializes database notification record', () {
      final json = {
        'id': 12,
        'message': 'Your order #5001 is out for delivery in 10 minutes!',
        'read': false,
        'createdAt': '2026-03-02T14:45:00Z',
      };

      final notification = NotificationModel.fromJson(json);

      expect(notification.id, equals(12));
      expect(notification.message, contains('10 minutes'));
      expect(notification.read, isFalse);
    });
  });
}
