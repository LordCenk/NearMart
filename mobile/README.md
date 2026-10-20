# Nearmart Mobile — Flutter & Dart Client

Production-grade hyperlocal quick-commerce mobile application for **Nearmart**, built with **Flutter 3.47+**, **Dart 3.13+**, and **Material 3**. Target is Android-first with multiplatform iOS-ready architecture, fully wired to the existing Spring Boot backend and PostgreSQL/RabbitMQ infrastructure.

---

## 📱 Features Overview

- **Authentication & Security**:
  - Secure credential & JWT token persistence using `flutter_secure_storage` (backed by Android KeyStore AES-GCM encryption and iOS Keychain).
  - Standard username/password login (`/api/auth/login`) and customer registration (`/api/auth/register`).
  - Mobile OTP login & verification (`/api/auth/otp/request`, `/api/auth/otp/verify`).
  - Transparent Dio Auth Interceptor injecting Bearer JWT headers and automatic unauthenticated redirect handling.
- **Home & Storefront**:
  - Nearmart quick-commerce brand aesthetics with `#6C5CE7` primary brand palette and lightning 10-minute delivery badges.
  - Delivery location address selector and search pill.
  - Interactive product category rail (Dairy, Fruits & Vegetables, Snacks, Beverages, Bakery, Meat, Personal Care, Household).
  - Responsive 2-column product grid with instant cart quantity steppers, MRP discount calculations, and stock indicators.
- **Product Details & Vendor Storefront**:
  - Detailed product view with high-resolution image viewer, unit weight, vendor information, and full description.
  - Hyperlocal vendor storefront (`/api/vendors/{id}`) with vendor details and vendor-specific product catalogue (`/api/vendors/{id}/products`).
- **Live Search & Category Filtering**:
  - Instant product filtering and backend catalogue search with debounce and empty/error states.
- **Shopping Cart & Checkout**:
  - Source-of-truth backend cart synchronization (`/api/cart`, `/api/cart/items`).
  - Optimistic item count badge in top app bar and floating bottom bar.
  - Stepper controls (+ / -) directly from product cards or cart screen with debounce and loading spinners.
  - Bill breakdown with item totals, delivery charges, packaging fees, and grand total.
- **Payments & Order Fulfillment**:
  - Order creation via `/api/orders` which converts the active customer's cart server-side.
  - Razorpay payment order initialization with `razorpayOrderId`, `razorpayKeyId`, and `amountInPaise`.
  - Backend payment verification via HMAC SHA-256 signature check (`/api/orders/{id}/payment/verify`).
  - Order payment retry flow (`/api/orders/{id}/payment/retry`).
- **Real-Time WebSockets**:
  - Native RFC6455 WebSocket client for live inventory updates (`/ws/inventory`), auto-updating in-stock counts across open catalogue cards without page reloads.
  - Live order and delivery tracking WebSocket (`/ws/tracking?token=<jwt>`) providing instant status alerts (`ALLOCATED`, `PICKED`, `DISPATCHED`, `DELIVERED`).
  - Exponential backoff reconnection handling on connection drops.
- **In-App Notifications**:
  - Real-time order fulfillment alerts and database-backed notification feed (`/api/notifications`, `/api/notifications/{id}/read`).
- **Customer Profile & Saved Addresses**:
  - User details display, encrypted address caching, role indicators, and safe logout flow.

---

## 🏗️ Architecture & Folder Structure

The project follows a **feature-first, clean architecture** separating presentation, state management, repositories, API clients, and data models:

```
mobile/
├── lib/
│   ├── main.dart                               # Entry point, unhandled error logging, ProviderScope
│   ├── app.dart                                # MaterialApp.router with Material 3 themes
│   ├── core/
│   │   ├── config/
│   │   │   └── env_config.dart                 # Dynamic API & WS Base URL (Emulator, LAN, Prod)
│   │   ├── constants/
│   │   │   ├── api_endpoints.dart              # Verified Spring Boot backend routes
│   │   │   ├── app_colors.dart                 # Nearmart curated color palette & tokens
│   │   │   └── product_categories.dart         # Hyperlocal quick commerce categories
│   │   ├── network/
│   │   │   ├── api_client.dart                 # Centralized Dio HTTP client with timeouts & logs
│   │   │   ├── api_exceptions.dart             # Typed backend error & status code mapping
│   │   │   └── auth_interceptor.dart           # Bearer token injection & session expiry handling
│   │   ├── routing/
│   │   │   └── app_router.dart                 # GoRouter declaration with auth-aware redirect guards
│   │   ├── storage/
│   │   │   └── secure_storage_service.dart     # Encrypted token and user caching
│   │   ├── theme/
│   │   │   └── app_theme.dart                  # Material 3 light & dark quick-commerce themes
│   │   ├── websocket/
│   │   │   ├── inventory_socket_service.dart   # RFC6455 live stock inventory socket
│   │   │   └── tracking_socket_service.dart    # RFC6455 live order delivery tracking socket
│   │   └── widgets/
│   │       ├── app_button.dart                 # Primary, secondary, outline, and loading buttons
│   │       ├── app_text_field.dart             # Input fields with validation & styling
│   │       ├── delivery_badge.dart             # ⚡ 10 MINS speed pill
│   │       ├── discount_badge.dart             # % OFF discount badge
│   │       ├── empty_state_view.dart           # Reusable clean empty states
│   │       ├── error_view.dart                 # Error state with retry action
│   │       └── loading_view.dart               # Circular spinner & skeleton loader
│   └── features/
│       ├── auth/                               # Login, Register, OTP verification
│       ├── cart/                               # Backend cart sync, add/update/remove items
│       ├── checkout/                           # Checkout, payment gateway integration & verification
│       ├── home/                               # Storefront header, promo banner, category rail, product feed
│       ├── notifications/                      # Live alerts & database notification feed
│       ├── orders/                             # Order history, order tracking, order details
│       ├── products/                           # Catalogue, details, vendor storefront, product card
│       ├── profile/                            # Customer profile, saved addresses, logout
│       └── search/                             # Search catalogue with instant filtering
└── test/
    ├── models/
    │   └── model_serialization_test.dart       # Unit tests for JSON serialization
    ├── repositories/
    │   └── repositories_test.dart              # Unit tests with mock API client
    ├── widgets/
    │   └── widgets_test.dart                   # Widget tests for cards, steppers, badges, buttons
    └── widget_test.dart                        # NearmartApp initialization test
```

---

## ⚙️ Environment & Networking Setup

The mobile application automatically detects and configures backend base URLs:

| Environment | Base URL | WebSocket Base URL |
| :--- | :--- | :--- |
| **Android Emulator** | `http://10.0.2.2:8080` | `ws://10.0.2.2:8080` |
| **Physical Device (LAN)** | `http://<YOUR_COMPUTER_IP>:8080` | `ws://<YOUR_COMPUTER_IP>:8080` |
| **Production / Staging** | `https://api.nearmart.in` | `wss://api.nearmart.in` |

### Customizing API URLs at Run/Build Time

You can pass compile-time environment flags via `--dart-define`:

```bash
# Running against your local LAN computer on physical phone
flutter run --dart-define=API_URL=http://192.168.1.15:8080

# Running against production backend
flutter run --dart-define=API_URL=https://api.nearmart.in
```

---

## 🚀 Running and Building the App

### Prerequisites
- Flutter SDK 3.27+ (`flutter --version`)
- Android SDK installed (`android-sdk` or Android Studio)
- Java 17+ & Spring Boot backend running on port 8080

### Starting Backend Dependencies
From the repository root:
```bash
# Start PostgreSQL, RabbitMQ, and services
docker compose up -d

# Start Spring Boot backend
cd backend
./mvnw spring-boot:run
```

### Running on Android Emulator / Physical Device
```bash
cd mobile

# Install dependencies
flutter pub get

# Launch on connected emulator or device
flutter run
```

### Building Android Release APK
```bash
cd mobile
flutter build apk --release --dart-define=API_URL=https://your-backend-host.com
```
The APK output is located at: `mobile/build/app/outputs/flutter-apk/app-release.apk`.

---

## 🧪 Testing

The test suite covers model serialization, repository communication, state controllers, and UI widgets:

```bash
cd mobile

# Run static analysis
flutter analyze

# Run all 26 automated unit and widget tests
flutter test
```

### Test Coverage Summary:
- **`model_serialization_test.dart`**: Verifies bidirectional JSON serialization for `ProductModel`, `AuthResponse`, `LoginRequest`, `RegisterRequest`, `CartModel`, `CartItemModel`, `OrderModel`, `OrderItemModel`, and `NotificationModel`.
- **`repositories_test.dart`**: Tests API endpoints and payload serialization for `AuthRepository`, `ProductRepository`, `CartRepository`, and `OrderRepository` using Mockito/Mocktail.
- **`widgets_test.dart`**: Tests UI behavior of `ProductCard` (title, price, MRP discount, unit, out of stock badge, ADD button, stepper controls), `DeliveryBadge`, `DiscountBadge`, `EmptyStateView`, `ErrorView`, `AppButton`, and `AppTextField`.
- **`widget_test.dart`**: Tests top-level `NearmartApp` routing, ProviderScope initialization, and theme loading.

---

## 🔌 Spring Boot Backend API Integration Reference

| Area | HTTP Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/api/auth/login` | Username/Password login returning JWT and user details |
| **Auth** | `POST` | `/api/auth/register` | Customer registration |
| **Auth** | `POST` | `/api/auth/otp/request` | Requests SMS OTP for phone number |
| **Auth** | `POST` | `/api/auth/otp/verify` | Verifies OTP code and returns JWT |
| **Products** | `GET` | `/api/products` | Lists all active and in-stock products |
| **Products** | `GET` | `/api/products/{id}` | Gets product details by product ID |
| **Vendors** | `GET` | `/api/vendors/{id}` | Gets vendor store details |
| **Vendors** | `GET` | `/api/vendors/{id}/products` | Gets catalogue products for a specific vendor |
| **Cart** | `GET` | `/api/cart` | Retrieves authenticated user's shopping cart |
| **Cart** | `POST` | `/api/cart/items` | Adds item to cart (`productId`, `quantity`) |
| **Cart** | `PUT` | `/api/cart/items/{productId}` | Updates quantity for item in cart |
| **Cart** | `DELETE` | `/api/cart/items/{productId}` | Removes item from cart |
| **Orders** | `POST` | `/api/orders` | Converts active cart into order & initializes Razorpay |
| **Orders** | `GET` | `/api/orders` | Lists order history for authenticated user |
| **Orders** | `GET` | `/api/orders/{id}` | Gets full order summary and item fulfillment statuses |
| **Payments** | `POST` | `/api/orders/{id}/payment/verify` | Verifies Razorpay HMAC SHA256 signature server-side |
| **Payments** | `POST` | `/api/orders/{id}/payment/retry` | Re-initializes Razorpay order for failed payments |
| **Notifications** | `GET` | `/api/notifications` | Lists notifications for active user |
| **Notifications** | `PATCH` | `/api/notifications/{id}/read` | Marks notification as read |
| **WebSocket** | `RFC6455` | `/ws/inventory` | Broadcasts real-time inventory updates |
| **WebSocket** | `RFC6455` | `/ws/tracking?token=<jwt>` | Broadcasts real-time order delivery updates |

---

## 📋 Documented Backend Gaps & Recommended Next Steps

During the deep inspection of the Spring Boot backend source code, the following architectural gaps were identified and safely handled on the client:

1. **Customer Profile & Address Management Endpoints**:
   - *Current Backend State*: The backend does not currently expose a `/api/customers/me` or `/api/addresses` CRUD endpoint. User display name, phone, and address are captured at registration time inside `AppUser`.
   - *Client Handling*: The mobile client securely caches the user's details and delivery address in encrypted storage upon login/registration.
   - *Recommended Backend Change*: Expose a `UserController` or `CustomerController` with `GET /api/users/me`, `PUT /api/users/me`, and `GET / POST / DELETE /api/users/addresses` to allow managing multiple saved addresses.
2. **Push Notifications Infrastructure**:
   - *Current Backend State*: Notifications are stored in PostgreSQL and pushed via internal RabbitMQ queues (`notification.queue`). There is no Firebase Cloud Messaging (FCM) or Apple Push Notification Service (APNs) integration in the Java backend.
   - *Client Handling*: Handled via backend-driven polling and in-app notification list (`/api/notifications`) alongside real-time tracking WebSockets.
   - *Recommended Backend Change*: Add `firebase-admin` dependency to Spring Boot with a service listening to `notification.queue` to dispatch FCM push notifications to registered device tokens (`POST /api/users/device-token`).
3. **Product Search & Category Query Parameters**:
   - *Current Backend State*: `/api/products` returns the active product list without SQL-level `LIKE` search or category query parameters.
   - *Client Handling*: The mobile client performs instantaneous client-side fuzzy search and category filtering over the cached catalogue.
   - *Recommended Backend Change*: Add `@RequestParam(required = false) String search` and `@RequestParam(required = false) String category` to `ProductController.listProducts(...)` with JPA specification filters.
