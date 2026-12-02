# 🛍️ Nearmart — Hyperlocal Quick-Commerce Platform(Java Backend Used)

[![Java](https://img.shields.io/badge/Java-17-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-3.2.4-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white)](https://spring.io/projects/spring-boot)
[![React](https://img.shields.io/badge/React-19.2-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![Vite](https://img.shields.io/badge/Vite-8.0-646CFF?style=for-the-badge&logo=vite&logoColor=white)](https://vitejs.dev/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-v4.3-06B6D4?style=for-the-badge&logo=tailwind-css&logoColor=white)](https://tailwindcss.com/)
[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://redis.io/)
[![RabbitMQ](https://img.shields.io/badge/RabbitMQ-3-FF6600?style=for-the-badge&logo=rabbitmq&logoColor=white)](https://www.rabbitmq.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)

**Nearmart** is a production-ready, full-stack hyperlocal quick-commerce marketplace engineered for lightning-fast 10–15 minute deliveries. The platform connects neighborhood merchants, end consumers, delivery partners, and platform administrators through a resilient, event-driven micro-architecture featuring real-time inventory synchronization, asynchronous messaging pipelines, native WebSockets, Razorpay payment processing, and multiplatform web & mobile applications.

---

## 📑 Table of Contents

- [🎯 Project Objectives & System Overview](#-project-objectives--system-overview)
- [✨ Core Features by User Role](#-core-features-by-user-role)
- [🏛️ High-Level Architecture](#️-high-level-architecture)
- [📂 Repository Directory Structure](#-repository-directory-structure)
- [🛠️ Tech Stack](#️-tech-stack)
- [🚀 How to Run Locally](#-how-to-run-locally)
  - [Prerequisites](#prerequisites)
  - [Method 1: Quickstart with Docker Compose (Recommended)](#method-1-quickstart-with-docker-compose-recommended)
  - [Method 2: Native Local Development (Step-by-Step)](#method-2-native-local-development-step-by-step)
    - [1. Infrastructure Services (PostgreSQL, Redis, RabbitMQ)](#1-infrastructure-services)
    - [2. Spring Boot Backend](#2-spring-boot-backend)
    - [3. React Web Frontend](#3-react-web-frontend)
    - [4. Flutter Mobile App](#4-flutter-mobile-app)
- [🔐 Seed Accounts & Default Credentials](#-seed-accounts--default-credentials)
- [⚙️ Environment Variables Reference](#️-environment-variables-reference)
- [📡 API & WebSocket Reference](#-api--websocket-reference)
  - [REST API Endpoints](#rest-api-endpoints)
  - [Real-Time WebSocket Channels](#real-time-websocket-channels)
- [🧪 Testing & Quality Assurance](#-testing--quality-assurance)
- [🔄 CI/CD Automation](#-cicd-automation)

---

## 🎯 Project Objectives & System Overview

Nearmart tackles the complexity of hyperlocal on-demand commerce with an enterprise-grade architecture designed for:

1. **Hyperlocal Precision & Discovery**: Filter catalog items and compute delivery availability based on merchant proximity, categories, and real-time stock levels.
2. **Zero-Stockout Inventory Consistency**: Prevent overselling during flash purchases by decoupling payment confirmation and stock reduction using RabbitMQ message consumers synchronized with database commit transactions.
3. **Sub-Second Bi-Directional Updates**: Instant propagation of live inventory updates, order status changes, and courier dispatch events via RFC6455 WebSockets across Web and Mobile clients.
4. **Multi-Tenant Role Isolation**: Strict role-based access control (RBAC) across four distinct actors: **Customer**, **Vendor**, **Delivery Partner**, and **Administrator**.
5. **Omnichannel Accessibility**: Seamless user experience across modern desktop/mobile web browsers (React 19 + Tailwind v4) and native mobile devices (Flutter 3.47+ with Material 3).

---

## ✨ Core Features by User Role

### 🛒 1. Customer Experience (Web & Mobile)
- **Storefront & Discovery**: Browse across 21 curated quick-commerce categories (Fresh Produce, Dairy & Eggs, Snacks, Beverages, Pharmacy, etc.) with real-time stock availability badges.
- **Smart Search & Filtering**: Debounced instant search, category rail navigation, and per-vendor storefront pages (`/customer/vendors/:vendorId`).
- **Cart Management**: Server-synchronized cart with client-side optimistic item count badges, quantity steppers (+ / -), and transparent bill breakdown (item total, delivery fees, packaging fees).
- **Payment & Checkout**: Integrated Razorpay payment gateway with server-side HMAC-SHA256 signature verification and automated payment retry workflows for failed attempts.
- **Real-Time Order Tracking**: Interactive live order tracking timeline (`PENDING_PAYMENT` ➔ `PLACED` ➔ `PROCESSING` ➔ `SHIPPED` ➔ `OUT_FOR_DELIVERY` ➔ `DELIVERED`) connected to WebSocket `/ws/tracking`.
- **In-App Notification Center**: Real-time event notifications delivered asynchronously via RabbitMQ upon order placement, payment updates, and courier delivery progress.

### 🏪 2. Vendor Portal
- **Product & Inventory Management**: Full CRUD capabilities for products (Title, Description, Price, MRP discount, Unit Weight, Image URL, Category, and Availability toggle).
- **Multi-Vendor Order Isolation**: Orders containing line items from multiple vendors are safely isolated so each vendor only sees and fulfills their respective items and subtotal.
- **Item Fulfillment Lifecycle**: Forward-only per-item status transitions (`PROCESSING` ➔ `SHIPPED` ➔ `DELIVERED`).
- **Storefront Customization**: Vendor profile management displaying address, contact, and active catalog listing.

### 🛵 3. Delivery Partner Dashboard
- **Fleet Availability**: Instant availability switch (`ONLINE` / `OFFLINE`) dynamically altering courier assignment pool.
- **Delivery Item Pool**: Access to unassigned fulfillment line items ready for pickup (`/api/delivery/available`).
- **Item Claiming & Dispatch**: Claim orders, transition delivery states to `OUT_FOR_DELIVERY`, and complete handover with `DELIVERED`.
- **Earnings & History**: Track claimed and completed deliveries.

### 🛡️ 4. Platform Administrator
- **Platform Analytics & Live Orders**: System-wide order oversight with an active WebSocket feed (`/ws/admin/orders`) streaming new orders and status updates in real-time.
- **User Management**: Search, inspect, enable, disable (suspend), or delete customer, vendor, and courier accounts.
- **Vendor & Partner Moderation**: Approve or update vendor details and audit registered delivery fleets.
- **Global Catalog Moderation**: Platform-level product availability override to instantly hide flagged products.

---

## 🏛️ High-Level Architecture

```
                                      +---------------------------------------------+
                                      |                Client Layer                 |
                                      +---------------------------------------------+
                                      |  React 19 Web App   |  Flutter Mobile App   |
                                      |  (Vite + Tailwind)  |  (Dart + Material 3)  |
                                      +---------------------+-----------------------+
                                                 |                      |
                                   HTTP / REST   |                      |  HTTP / REST
                                   & WebSockets  |                      |  & WebSockets
                                                 v                      v
                                      +---------------------------------------------+
                                      |        Spring Boot 3.2 Backend Service       |
                                      |  - Spring Security (Stateless JWT + RBAC)   |
                                      |  - REST Controllers (Spring Web MVC)        |
                                      |  - WebSocket Handlers (Native RFC6455)      |
                                      |  - Spring Data JPA (Hibernate ORM)          |
                                      |  - Spring AMQP & Transaction Sync Manager   |
                                      +---------------------------------------------+
                                        /             |              \
                                       /              |               \
                                      v               v                v
                       +-------------------+  +---------------+  +-------------------+
                       |    PostgreSQL     |  |     Redis     |  |     RabbitMQ      |
                       |    Version 16     |  |   Version 7   |  |    Version 3.13   |
                       |-------------------|  |---------------|  |-------------------|
                       |  - Relational DB  |  |  - Caching    |  |  - Order Queues   |
                       |  - Flyway (V1-V25)|  |  - Sessions   |  |  - Inventory Queue|
                       |  - Audit & Tables |  |  - Pub / Sub  |  |  - Notifications  |
                       +-------------------+  +---------------+  +-------------------+
```

---

## 📂 Repository Directory Structure

```text
Nearmart/
├── .github/
│   └── workflows/
│       ├── ci.yml                           # GitHub Actions: automated builds for client & backend
│       ├── codeql.yml                       # Code security analysis
│       └── deploy.yml                       # Deployment workflow
├── backend/                                 # Spring Boot 3.2 Java application
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/buildit/
│   │   │   │   ├── config/                  # Security, JWT, RabbitMQ, Redis, WebSocket, OpenAPI
│   │   │   │   ├── controller/              # Auth, Product, Cart, Order, Vendor, Delivery, Admin APIs
│   │   │   │   ├── dto/                     # Request and Response Transfer Objects
│   │   │   │   ├── entity/                  # JPA Entities (User, Customer, Vendor, Product, Order, etc.)
│   │   │   │   ├── enums/                   # UserRole, OrderStatus, ItemFulfillmentStatus, ProductCategory
│   │   │   │   ├── exception/               # GlobalExceptionHandler and custom exceptions
│   │   │   │   ├── geo/                     # Hyperlocal distance calculations (Haversine formula)
│   │   │   │   ├── messaging/               # RabbitMQ Producers, Consumers, and Event payloads
│   │   │   │   ├── repository/              # Spring Data JPA Repositories
│   │   │   │   ├── scheduler/               # Scheduled housekeeping tasks
│   │   │   │   ├── security/                # JwtTokenProvider, JwtAuthFilter, CustomUserDetails
│   │   │   │   ├── service/                 # Domain Service Interfaces & Implementations
│   │   │   │   ├── util/                    # Helper utilities
│   │   │   │   ├── validator/               # Custom validation annotations
│   │   │   │   └── websocket/               # Native WebSocket handlers and event publishers
│   │   │   └── resources/
│   │   │       ├── db/
│   │   │       │   ├── migration/           # Flyway DB baseline migrations (V1 to V25)
│   │   │       │   └── migration-dev/       # Dev seeds (V4 dev admin user)
│   │   │       ├── application.yml          # Core Spring Boot application properties
│   │   │       ├── application-dev.yml      # Development profile overrides
│   │   │       └── application-prod.yml     # Production profile overrides
│   │   └── test/                            # Unit & Integration tests (JUnit 5, Mockito, Testcontainers)
│   ├── .env.example                         # Environment configuration template
│   ├── Dockerfile                           # Multi-stage container build for backend
│   ├── pom.xml                              # Maven dependencies and build definition
│   ├── mvnw & mvnw.cmd                      # Cross-platform Maven wrapper scripts
├── client/                                  # React 19 + Vite 8 Web Client
│   ├── public/                              # Static public assets
│   ├── src/
│   │   ├── api/                             # API definitions and endpoints
│   │   ├── assets/                          # Images, SVG icons, and branding illustrations
│   │   ├── components/
│   │   │   ├── admin/                       # Admin management tables and dialogs
│   │   │   ├── common/                      # Header, Footer, HeroBanner, ProductCard, CartDrawer, etc.
│   │   │   ├── customer/                    # Customer-specific components
│   │   │   └── vendor/                      # Vendor inventory and order management widgets
│   │   ├── constants/                       # Brand constants, category definitions
│   │   ├── context/                         # AuthContext, CartContext, NotificationContext
│   │   ├── hooks/                           # Custom React hooks (useAuth, useCart, etc.)
│   │   ├── layouts/                         # Layout containers (Navbar + Content + Footer)
│   │   ├── pages/
│   │   │   ├── admin/                       # AdminHome, AdminUsers, AdminVendors, AdminOrders
│   │   │   ├── auth/                        # LoginPage, RegisterPage
│   │   │   ├── company/                     # AboutUs, Careers, HelpSupport, TermsOfService
│   │   │   ├── customer/                    # CustomerHome, ProductDetail, Orders, Notifications
│   │   │   ├── delivery/                    # DeliveryDashboardPage
│   │   │   └── vendor/                      # VendorHome, VendorOrdersPage
│   │   ├── routes/                          # AppRoutes and ProtectedRoute with RBAC guards
│   │   ├── services/                        # Axios API client, Auth, Order, and WebSocket services
│   │   ├── socket/                          # WebSocket connection handlers
│   │   ├── utils/                           # Formatting, role routing, and currency helpers
│   │   ├── App.jsx                          # Root React component
│   │   ├── index.css                        # Tailwind CSS v4 styling & theme tokens
│   │   └── main.jsx                         # Application entrypoint
│   ├── .env.example                         # Environment template for frontend
│   ├── package.json                         # Node dependencies and scripts
│   └── vite.config.js                       # Vite configuration with React and Tailwind plugins
├── mobile/                                  # Flutter 3.47+ Cross-Platform Mobile Client
│   ├── lib/
│   │   ├── core/
│   │   │   ├── config/                      # Dynamic host/port resolution (EnvConfig)
│   │   │   ├── constants/                   # API routes, AppColors palette, Categories
│   │   │   ├── network/                     # Dio HTTP client, AuthInterceptor, Error handling
│   │   │   ├── routing/                     # GoRouter configuration with auth-redirect guards
│   │   │   ├── storage/                     # Encrypted Secure Storage (Keystore / Keychain)
│   │   │   ├── theme/                       # Material 3 Light & Dark themes
│   │   │   ├── websocket/                   # Live Inventory & Order Tracking socket services
│   │   │   └── widgets/                     # Common UI buttons, text inputs, badges, loaders
│   │   ├── features/
│   │   │   ├── auth/                        # Login, Registration, and OTP authentication
│   │   │   ├── cart/                        # Cart state management, quantity steppers
│   │   │   ├── checkout/                    # Order review, Razorpay payment flow
│   │   │   ├── home/                        # Storefront feed, category rails, promo banners
│   │   │   ├── notifications/               # In-app notification list and read state
│   │   │   ├── orders/                      # Order list, details, and live delivery tracking
│   │   │   ├── products/                    # Product details and vendor storefronts
│   │   │   ├── profile/                     # Profile details, saved addresses, logout
│   │   │   └── search/                      # Instant debounced product search
│   │   ├── app.dart                         # Root MaterialApp.router definition
│   │   └── main.dart                        # Mobile entrypoint with ProviderScope
│   ├── test/                                # Mobile unit, repository, and widget tests
│   └── pubspec.yaml                         # Flutter dependencies and asset registrations
├── docker-compose.yml                       # Unified container orchestration for full stack
├── .gitignore                               # Global Git ignore rules
└── README.md                                # Project documentation
```

---

## 🛠️ Tech Stack

| Domain | Technology | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Backend Runtime** | Java OpenJDK | `17` | High-performance backend execution environment |
| **Backend Framework** | Spring Boot | `3.2.4` | Enterprise REST APIs, DI, WebSocket, AMQP integration |
| **Security & Auth** | Spring Security + JJWT | `0.12.5` | Stateless JWT authentication and Role-Based Access Control |
| **Database** | PostgreSQL | `16-alpine` | Relational storage for users, products, orders, payments |
| **Database Migrations** | Flyway | `10.x` | Automated, reproducible schema migrations (V1 through V25) |
| **Caching & State** | Redis | `7-alpine` | Low-latency caching, session data, and ephemeral lookups |
| **Message Broker** | RabbitMQ | `3-management`| Asynchronous queues for inventory decrements & notifications |
| **WebSockets** | Spring WebSocket (RFC6455) | Native | Bi-directional streaming for tracking and live stock updates |
| **Payment Gateway** | Razorpay SDK | `1.4.10` | Payment orders, signature verification, and retry management |
| **API Documentation** | SpringDoc OpenAPI | `2.4.0` | Interactive Swagger UI (`/swagger-ui/index.html`) |
| **Web Frontend** | React | `19.2` | Component-driven modern reactive user interface |
| **Bundler & Dev Server**| Vite | `8.0` | Instant HMR and optimized production bundle compilation |
| **Styling** | Tailwind CSS | `v4.3` | Modern CSS cascade layers, utility design tokens |
| **HTTP Client** | Axios | `1.16` | Promise-based client with automated JWT Bearer interceptors |
| **Routing (Web)** | React Router | `v7` | Declarative client-side routing with protected route guards |
| **Mobile Client** | Flutter / Dart | `3.47+ / 3.13+`| Android-first, iOS-ready cross-platform mobile application |
| **Mobile State Mgmt** | Riverpod | `2.6.1` | Compile-safe reactive state management for Flutter |
| **Mobile Networking** | Dio | `5.11` | Interceptor-driven HTTP requests with error serialization |
| **Secure Storage** | Flutter Secure Storage | `11.2` | Hardware-backed encrypted key-value storage |
| **Containerization** | Docker & Compose | `v2+` | Multi-container reproducible local and production deployment |

---

## 🚀 How to Run Locally

### Prerequisites

Ensure the following tools are installed on your workstation:
- **Git**: [Download Git](https://git-scm.com/)
- **Docker & Docker Compose** (v2+): [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- **Java 17 JDK** (optional for native backend execution): [Eclipse Temurin](https://adoptium.net/)
- **Node.js 20+ & npm** (optional for native web client execution): [Download Node.js](https://nodejs.org/)
- **Flutter 3.47+ SDK** (for mobile application development): [Flutter Install Guide](https://docs.flutter.dev/get-started/install)

---

### Method 1: Quickstart with Docker Compose (Recommended)

The easiest way to launch the entire Nearmart platform (PostgreSQL, Redis, RabbitMQ, Spring Boot Backend, and React Web Client) is using the root `docker-compose.yml`:

1. **Clone the repository**:
   ```bash
   git clone https://github.com/agrawal-shashank111/NearMart-App.git
   cd NearMart-App
   ```

2. **Verify or create environment file**:
   Ensure `backend/.env` exists (a default file is included, or copy from template):
   ```bash
   # Linux/macOS:
   cp backend/.env.example backend/.env

   # Windows (PowerShell):
   Copy-Item backend/.env.example backend/.env
   ```

3. **Start all services**:
   ```bash
   docker compose up --build
   ```

4. **Access the application**:
   - 🌐 **Web Client**: [http://localhost:5173](http://localhost:5173)
   - ⚙️ **Backend API**: [http://localhost:8080/api](http://localhost:8080/api)
   - 📖 **Swagger UI Docs**: [http://localhost:8080/swagger-ui/index.html](http://localhost:8080/swagger-ui/index.html)
   - 🐰 **RabbitMQ Management Dashboard**: [http://localhost:15672](http://localhost:15672) (User: `guest`, Password: `guest`)
   - 🐘 **PostgreSQL**: `localhost:5433` (Database: `buildit`, User: `buildit`, Password: `builditpass`)
   - 🔴 **Redis**: `localhost:6379`

To stop all services:
```bash
docker compose down
```

---

### Method 2: Native Local Development (Step-by-Step)

If you are developing features, you may want to run individual parts natively with hot reload.

#### 1. Infrastructure Services

Spin up just the database, Redis, and RabbitMQ dependencies using Docker:
```bash
docker compose up postgres redis rabbitmq -d
```
> **Note**: In `docker-compose.yml`, the host port for PostgreSQL is mapped to `5433` (to avoid conflicting with any locally installed PostgreSQL running on 5432).

#### 2. Spring Boot Backend

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Build the project and run with the `dev` profile:
   ```bash
   # On macOS/Linux:
   ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev

   # On Windows (CMD / PowerShell):
   .\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
   ```
   > Flyway will automatically run all database migrations from `db/migration` and `db/migration-dev` on startup. The API will be available at `http://localhost:8080`.

3. Run automated tests:
   ```bash
   ./mvnw test
   ```

#### 3. React Web Frontend

1. Open a new terminal and navigate to the client directory:
   ```bash
   cd client
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the Vite development server:
   ```bash
   npm run dev
   ```
4. Open [http://localhost:5173](http://localhost:5173) in your browser.

#### 4. Flutter Mobile App

The mobile application is located under `mobile/` and is ready to run on Android Emulators, iOS Simulators, Physical Devices, or Chrome.

1. Navigate to the mobile directory:
   ```bash
   cd mobile
   ```
2. Fetch Dart dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   # Android Emulator (Automatically resolves host via 10.0.2.2:8080):
   flutter run

   # Web / Desktop / Physical Device with custom backend URL:
   flutter run --dart-define=API_URL=http://<YOUR_LOCAL_IP>:8080 --dart-define=WS_URL=ws://<YOUR_LOCAL_IP>:8080
   ```
4. Run Flutter unit & widget tests:
   ```bash
   flutter test
   ```

---

## 🔐 Seed Accounts & Default Credentials

When running with the `dev` profile, a pre-seeded Administrator account is initialized via Flyway migration `V4__seed_dev_admin_user.sql`:

| Role | Username | Password | Email | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **ADMIN** | `admin` | `password123` | `admin@buildit.local` | Pre-seeded dev administrator account |
| **CUSTOMER** | *Register in UI* | *Your choice* | *Your choice* | Register via `/register` selecting "Customer" |
| **VENDOR** | *Register in UI* | *Your choice* | *Your choice* | Register via `/register` selecting "Vendor" |
| **DELIVERY** | *Register in UI* | *Your choice* | *Your choice* | Register via `/register` selecting "Delivery Partner" |

> **Custom Admin Bootstrap**: You can also configure automated admin creation by setting `ADMIN_BOOTSTRAP_USERNAME`, `ADMIN_BOOTSTRAP_EMAIL`, and `ADMIN_BOOTSTRAP_PASSWORD` in your environment.

---

## ⚙️ Environment Variables Reference

### Backend Configuration (`backend/.env` or system environment)

| Variable | Default Value | Description |
| :--- | :--- | :--- |
| `PORT` | `8080` | Port for the Spring Boot HTTP server |
| `SPRING_PROFILES_ACTIVE` | `dev` | Active Spring profile (`dev`, `prod`, `test`) |
| `DB_HOST` | `localhost` (or `postgres` in Docker) | PostgreSQL host address |
| `DB_PORT` | `5432` | PostgreSQL port |
| `DB_NAME` | `buildit` | PostgreSQL database name |
| `DB_USER` | `buildit` | PostgreSQL database username |
| `DB_PASS` | `builditpass` | PostgreSQL database password |
| `REDIS_HOST` | `localhost` (or `redis` in Docker) | Redis server host |
| `REDIS_PORT` | `6379` | Redis server port |
| `RABBITMQ_HOST` | `localhost` (or `rabbitmq` in Docker) | RabbitMQ server host |
| `RABBITMQ_PORT` | `5672` | RabbitMQ AMQP port |
| `JWT_SECRET` | `superSecretKeyForJwt...` | Secret key for signing and validating JWT tokens |
| `JWT_EXPIRATION` | `86400000` (24 Hours in ms) | JWT validity duration |
| `RAZORPAY_KEY_ID` | `rzp_test_...` *(Optional)* | Razorpay API Key ID (leave empty for test mock) |
| `RAZORPAY_KEY_SECRET` | `secret...` *(Optional)* | Razorpay API Key Secret |
| `ADMIN_BOOTSTRAP_USERNAME`| `admin` | Auto-bootstrapped admin username |
| `ADMIN_BOOTSTRAP_EMAIL` | `admin@nearmart.local` | Auto-bootstrapped admin email |
| `ADMIN_BOOTSTRAP_PASSWORD`| `password123` | Auto-bootstrapped admin password (min 8 chars) |

### Web Client Configuration (`client/.env`)

| Variable | Default Value | Description |
| :--- | :--- | :--- |
| `VITE_API_BASE_URL` | `http://localhost:8080/api` | Base URL for REST API communication |

### Mobile Client Dart Defines (`mobile/`)

| Flag | Default Value | Description |
| :--- | :--- | :--- |
| `--dart-define=API_URL` | `http://10.0.2.2:8080` (Android) / `http://localhost:8080` (iOS/Web) | Target backend HTTP URL |
| `--dart-define=WS_URL` | Derived from `API_URL` with `ws://` protocol | Target WebSocket server URL |

---

## 📡 API & WebSocket Reference

### REST API Endpoints

#### 🔑 Authentication (`/api/auth`)
- `POST /api/auth/register` — Register a new account (`CUSTOMER`, `VENDOR`, or `DELIVERY_PARTNER`).
- `POST /api/auth/login` — Authenticate with username and password, returns JWT token.
- `POST /api/auth/otp/request` — Request a one-time login passcode for mobile number.
- `POST /api/auth/otp/verify` — Verify OTP and receive JWT token.

#### 📦 Products (`/api/products`)
- `GET /api/products` — List all active products across the platform (Public).
- `GET /api/products/{id}` — Get single product details by ID (Public).
- `GET /api/products/mine` — List products owned by the authenticated vendor (`VENDOR`).
- `POST /api/products` — Create a new product listing (`VENDOR`).
- `PUT /api/products/{id}` — Update an existing product (`VENDOR`).
- `DELETE /api/products/{id}` — Delete a product listing (`VENDOR`).

#### 🏪 Vendors (`/api/vendors`)
- `GET /api/vendors/{id}` — Fetch public vendor profile by ID (Public).
- `GET /api/vendors/{id}/products` — List all products belonging to a vendor (Public).

#### 🛒 Shopping Cart (`/api/cart`)
- `GET /api/cart` — Retrieve customer's active cart and computed item totals (`CUSTOMER`).
- `POST /api/cart/items` — Add a product to the cart with specified quantity (`CUSTOMER`).
- `PUT /api/cart/items/{productId}` — Update quantity for an item in the cart (`CUSTOMER`).
- `DELETE /api/cart/items/{productId}` — Remove an item completely from the cart (`CUSTOMER`).

#### 💳 Orders & Payments (`/api/orders`)
- `POST /api/orders` — Convert active cart into an order, initializes Razorpay transaction (`CUSTOMER`).
- `GET /api/orders` — List authenticated customer's order history (`CUSTOMER`).
- `GET /api/orders/{id}` — Get detailed breakdown and tracking status for an order (`CUSTOMER`).
- `POST /api/orders/{id}/payment/verify` — Verify HMAC SHA-256 Razorpay payment signature (`CUSTOMER`).
- `POST /api/orders/{id}/payment/retry` — Regenerate payment order for failed payment attempts (`CUSTOMER`).

#### 📋 Vendor Order Management (`/api/vendor/orders`)
- `GET /api/vendor/orders` — View incoming customer orders containing items from this vendor (`VENDOR`).
- `GET /api/vendor/orders/{id}` — View vendor-specific line items for an order (`VENDOR`).
- `PATCH /api/vendor/orders/{orderId}/items/{itemId}/status` — Advance item status (`PROCESSING` ➔ `SHIPPED` ➔ `DELIVERED`) (`VENDOR`).

#### 🛵 Delivery Fleet Operations (`/api/delivery`)
- `GET /api/delivery/available` — View unassigned order items ready for courier pickup (`DELIVERY_PARTNER`).
- `GET /api/delivery/mine` — View items claimed by the current delivery partner (`DELIVERY_PARTNER`).
- `POST /api/delivery/items/{itemId}/claim` — Claim an unassigned delivery item (`DELIVERY_PARTNER`).
- `PATCH /api/delivery/items/{itemId}/status` — Update item status (`OUT_FOR_DELIVERY` ➔ `DELIVERED`) (`DELIVERY_PARTNER`).
- `GET /api/delivery/profile` — Get delivery partner profile details (`DELIVERY_PARTNER`).
- `PATCH /api/delivery/availability` — Toggle partner availability status (`DELIVERY_PARTNER`).

#### 🔔 Notifications (`/api/notifications`)
- `GET /api/notifications` — Fetch authenticated customer's notifications feed (`CUSTOMER`).
- `PATCH /api/notifications/{id}/read` — Mark an individual notification as read (`CUSTOMER`).

#### 🛡️ Administration (`/api/admin`)
- `GET /api/admin/users` — List all registered users on the platform (`ADMIN`).
- `PATCH /api/admin/users/{id}/status` — Suspend or re-enable a user account (`ADMIN`).
- `DELETE /api/admin/users/{id}` — Permanently remove a user account (`ADMIN`).
- `GET /api/admin/vendors` — List all vendors and store statuses (`ADMIN`).
- `PUT /api/admin/vendors/{id}` — Update vendor metadata and approval state (`ADMIN`).
- `GET /api/admin/delivery-partners` — List delivery fleet partners (`ADMIN`).
- `GET /api/admin/orders` — Global summary of all platform orders (`ADMIN`).
- `GET /api/admin/orders/{id}` — Detailed audit view of any order (`ADMIN`).
- `PATCH /api/admin/products/{id}/status` — Platform override of product availability (`ADMIN`).

---

### Real-Time WebSocket Channels

Nearmart exposes native RFC6455 WebSockets with dedicated handlers:

| WebSocket Path | Authorization | Purpose & Message Payload |
| :--- | :--- | :--- |
| `ws://<host>:8080/ws/tracking?token=<JWT>` | Customer / Courier (`WebSocketAuthInterceptor`) | Real-time order fulfillment updates, dispatch alerts, and delivery completion notifications. |
| `ws://<host>:8080/ws/inventory` | Public | Real-time product inventory updates (`productId`, `quantity`, `available`) broadcasting stock changes across open catalog pages. |
| `ws://<host>:8080/ws/admin/orders?token=<JWT>` | Administrator (`AdminWebSocketAuthInterceptor`) | Live administrative stream broadcasting new orders and status transitions platform-wide. |

---

## 🧪 Testing & Quality Assurance

Nearmart includes comprehensive automated test suites across all layers:

### Backend Tests
The backend uses **JUnit 5**, **Mockito**, and **Testcontainers** (spinning up isolated real PostgreSQL instances):
```bash
cd backend
./mvnw clean test
```

### Web Client Linting & Type-Checking
The React frontend uses **ESLint** with React Hooks and Refresh plugins:
```bash
cd client
npm run lint
npm run build
```

### Mobile Tests
The Flutter app includes unit tests for JSON serialization, repository mocks with **mocktail**, and widget tests:
```bash
cd mobile
flutter test
flutter analyze
```

---

## 🔄 CI/CD Automation

Continuous Integration is automatically executed via **GitHub Actions** on every push and pull request to the `main` branch (`.github/workflows/ci.yml`):
- **Web Client Pipeline**: Runs on `ubuntu-latest`, provisions Node.js 20, installs dependencies with `npm ci`, and builds production bundle (`npm run build`).
- **Backend Pipeline**: Runs on `ubuntu-latest`, configures JDK 17 with Temurin distribution, and packages the Spring Boot application using Maven (`mvn clean package -DskipTests`).

---

## 📄 License

This project is open-source and available under the standard MIT License.
