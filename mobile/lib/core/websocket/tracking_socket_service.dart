import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/env_config.dart';
import '../constants/api_endpoints.dart';
import '../storage/secure_storage_service.dart';

/// Event payload emitted by the Spring Boot backend on order fulfillment status updates.
class OrderTrackingUpdateEvent {
  final int orderId;
  final int itemId;
  final String fulfillmentStatus;

  const OrderTrackingUpdateEvent({
    required this.orderId,
    required this.itemId,
    required this.fulfillmentStatus,
  });

  factory OrderTrackingUpdateEvent.fromJson(Map<String, dynamic> json) {
    return OrderTrackingUpdateEvent(
      orderId: json['orderId'] is int ? json['orderId'] as int : int.parse(json['orderId'].toString()),
      itemId: json['itemId'] is int ? json['itemId'] as int : int.parse(json['itemId'].toString()),
      fulfillmentStatus: json['fulfillmentStatus']?.toString() ?? '',
    );
  }
}

/// Service managing real-time order tracking updates over authenticated WebSockets.
class TrackingSocketService {
  final SecureStorageService _storageService;
  WebSocketChannel? _channel;
  final StreamController<OrderTrackingUpdateEvent> _controller =
      StreamController<OrderTrackingUpdateEvent>.broadcast();
  bool _isDisposed = false;
  Timer? _reconnectTimer;

  TrackingSocketService({required SecureStorageService storageService})
      : _storageService = storageService;

  Stream<OrderTrackingUpdateEvent> get stream => _controller.stream;

  Future<void> connect() async {
    if (_isDisposed) return;
    _cleanup();

    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      dev.log('No auth token available, skipping tracking socket connection', name: 'TrackingSocketService');
      return;
    }

    final uri = Uri.parse(
      '${EnvConfig.wsBaseUrl}${ApiEndpoints.wsTracking}?token=${Uri.encodeComponent(token)}',
    );
    dev.log('Connecting to order tracking WebSocket: $uri', name: 'TrackingSocketService');

    try {
      _channel = WebSocketChannel.connect(uri);
      _channel!.stream.listen(
        (data) {
          try {
            final decoded = jsonDecode(data.toString());
            if (decoded is Map<String, dynamic>) {
              final event = OrderTrackingUpdateEvent.fromJson(decoded);
              _controller.add(event);
            }
          } catch (e) {
            dev.log('Failed to parse order tracking event: $e', name: 'TrackingSocketService');
          }
        },
        onError: (error) {
          dev.log('Tracking WebSocket error: $error', name: 'TrackingSocketService');
          _scheduleReconnect();
        },
        onDone: () {
          dev.log('Tracking WebSocket closed', name: 'TrackingSocketService');
          _scheduleReconnect();
        },
      );
    } catch (e) {
      dev.log('Tracking WebSocket connection exception: $e', name: 'TrackingSocketService');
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

/// Provider for the TrackingSocketService.
final trackingSocketServiceProvider = Provider<TrackingSocketService>((ref) {
  final storageService = ref.watch(secureStorageServiceProvider);
  final service = TrackingSocketService(storageService: storageService);
  service.connect();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Stream provider for live order tracking updates.
final trackingStreamProvider = StreamProvider<OrderTrackingUpdateEvent>((ref) {
  final service = ref.watch(trackingSocketServiceProvider);
  return service.stream;
});
