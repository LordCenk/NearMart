import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/env_config.dart';
import '../constants/api_endpoints.dart';

/// Event payload emitted by the Spring Boot backend on inventory changes.
class InventoryUpdateEvent {
  final int productId;
  final int stockQuantity;

  const InventoryUpdateEvent({
    required this.productId,
    required this.stockQuantity,
  });

  factory InventoryUpdateEvent.fromJson(Map<String, dynamic> json) {
    return InventoryUpdateEvent(
      productId: json['productId'] is int ? json['productId'] as int : int.parse(json['productId'].toString()),
      stockQuantity: json['stockQuantity'] is int
          ? json['stockQuantity'] as int
          : int.parse(json['stockQuantity'].toString()),
    );
  }
}

/// Service managing real-time inventory updates over RFC6455 WebSockets.
class InventorySocketService {
  WebSocketChannel? _channel;
  final StreamController<InventoryUpdateEvent> _controller =
      StreamController<InventoryUpdateEvent>.broadcast();
  bool _isDisposed = false;
  Timer? _reconnectTimer;

  Stream<InventoryUpdateEvent> get stream => _controller.stream;

  void connect() {
    if (_isDisposed) return;
    _cleanup();

    final uri = Uri.parse('${EnvConfig.wsBaseUrl}${ApiEndpoints.wsInventory}');
    dev.log('Connecting to inventory WebSocket: $uri', name: 'InventorySocketService');

    try {
      _channel = WebSocketChannel.connect(uri);
      _channel!.stream.listen(
        (data) {
          try {
            final decoded = jsonDecode(data.toString());
            if (decoded is Map<String, dynamic>) {
              final event = InventoryUpdateEvent.fromJson(decoded);
              _controller.add(event);
            }
          } catch (e) {
            dev.log('Failed to parse inventory update: $e', name: 'InventorySocketService');
          }
        },
        onError: (error) {
          dev.log('Inventory WebSocket error: $error', name: 'InventorySocketService');
          _scheduleReconnect();
        },
        onDone: () {
          dev.log('Inventory WebSocket closed', name: 'InventorySocketService');
          _scheduleReconnect();
        },
      );
    } catch (e) {
      dev.log('Inventory WebSocket connection exception: $e', name: 'InventorySocketService');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_isDisposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isDisposed) connect();
    });
  }

  void _cleanup() {
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _cleanup();
    _controller.close();
  }
}

/// Provider for the InventorySocketService.
final inventorySocketServiceProvider = Provider<InventorySocketService>((ref) {
  final service = InventorySocketService();
  service.connect();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Stream provider for live product inventory updates.
final inventoryStreamProvider = StreamProvider<InventoryUpdateEvent>((ref) {
  final service = ref.watch(inventorySocketServiceProvider);
  return service.stream;
});
