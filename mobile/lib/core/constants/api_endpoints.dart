/// Complete mapping of verified Spring Boot API routes.
class ApiEndpoints {
  ApiEndpoints._();

  // Auth Routes
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String otpRequest = '/api/auth/otp/request';
  static const String otpVerify = '/api/auth/otp/verify';

  // Products
  static const String products = '/api/products';
  static String productById(int id) => '/api/products/$id';
  static const String productsMine = '/api/products/mine';

  // Vendors
  static String vendorById(int id) => '/api/vendors/$id';
  static String vendorProducts(int id) => '/api/vendors/$id/products';

  // Cart
  static const String cart = '/api/cart';
  static const String cartItems = '/api/cart/items';
  static String cartItemByProductId(int productId) => '/api/cart/items/$productId';

  // Orders & Payment
  static const String orders = '/api/orders';
  static String orderById(int id) => '/api/orders/$id';
  static String verifyPayment(int orderId) => '/api/orders/$orderId/payment/verify';
  static String retryPayment(int orderId) => '/api/orders/$orderId/payment/retry';

  // In-App Notifications
  static const String notifications = '/api/notifications';
  static String notificationMarkRead(int id) => '/api/notifications/$id/read';

  // Tracking
  static String trackingSummary(int orderId) => '/api/tracking/$orderId';

  // WebSockets
  static const String wsTracking = '/ws/tracking';
  static const String wsInventory = '/ws/inventory';
}
