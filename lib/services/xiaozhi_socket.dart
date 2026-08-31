import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/io.dart';
import '../models/xiaozhi_settings.dart';

enum SocketState { disconnected, connecting, handshaking, connected, error }

class XiaozhiEvent {
  final String type;
  final Map<String, dynamic> data;
  const XiaozhiEvent(this.type, this.data);
}

class XiaozhiSocket {
  IOWebSocketChannel? _channel;
  final _state = StreamController<SocketState>.broadcast();
  final _events = StreamController<XiaozhiEvent>.broadcast();
  final _audio = StreamController<Uint8List>.broadcast();
  String? sessionId;
  int outputSampleRate = 24000;

  Stream<SocketState> get state => _state.stream;
  Stream<XiaozhiEvent> get events => _events.stream;
  Stream<Uint8List> get audio => _audio.stream;
  bool get isConnected => _channel != null && sessionId != null;

  Future<void> connect(XiaozhiSettings settings) async {
    await disconnect();
    if (settings.wsUrl.trim().isEmpty) throw Exception('Chưa có WebSocket URL từ OTA');
    _state.add(SocketState.connecting);
    final token = settings.token.trim();
    final auth = token.isEmpty ? '' : (token.contains(' ') ? token : 'Bearer $token');
    try {
      _channel = IOWebSocketChannel.connect(
        Uri.parse(settings.wsUrl),
        headers: {
          if (auth.isNotEmpty) 'Authorization': auth,
          'Protocol-Version': settings.protocolVersion.isEmpty ? '1' : settings.protocolVersion,
          'Device-Id': settings.deviceId.toLowerCase(),
          'Client-Id': settings.clientId,
        },
        pingInterval: const Duration(seconds: 20),
        connectTimeout: const Duration(seconds: 12),
      );
      await _channel!.ready;
      _state.add(SocketState.handshaking);
      _channel!.stream.listen(_onMessage, onError: (e) {
        _events.add(XiaozhiEvent('error', {'message': '$e'}));
        _state.add(SocketState.error);
      }, onDone: () {
        sessionId = null;
        _state.add(SocketState.disconnected);
      });
      sendJson({
        'type': 'hello',
        'version': int.tryParse(settings.protocolVersion) ?? 1,
        'features': {'mcp': true},
        'transport': 'websocket',
        'audio_params': {'format': 'opus', 'sample_rate': 16000, 'channels': 1, 'frame_duration': 60},
      });
      await state.firstWhere((s) => s == SocketState.connected || s == SocketState.error)
          .timeout(const Duration(seconds: 10));
      if (!isConnected) throw Exception('Server không xác nhận hello');
    } catch (e) {
      _state.add(SocketState.error);
      rethrow;
    }
  }

  void _onMessage(dynamic message) {
    if (message is List<int>) {
      _audio.add(Uint8List.fromList(message));
      return;
    }
    if (message is! String) return;
    try {
      final data = jsonDecode(message) as Map<String, dynamic>;
      final type = '${data['type'] ?? ''}';
      if (type == 'hello' && data['transport'] == 'websocket') {
        sessionId = '${data['session_id'] ?? ''}';
        final params = data['audio_params'];
        if (params is Map && params['sample_rate'] is num) {
          outputSampleRate = (params['sample_rate'] as num).toInt();
        }
        _state.add(SocketState.connected);
      }
      _events.add(XiaozhiEvent(type, data));
    } catch (_) {}
  }

  void startListening({String mode = 'auto'}) {
    if (sessionId == null) return;
    sendJson({'session_id': sessionId, 'type': 'listen', 'state': 'start', 'mode': mode});
  }

  void stopListening() {
    if (sessionId == null) return;
    sendJson({'session_id': sessionId, 'type': 'listen', 'state': 'stop'});
  }

  void abort({String reason = 'user_pressed'}) {
    if (sessionId == null) return;
    sendJson({'session_id': sessionId, 'type': 'abort', 'reason': reason});
  }

  void sendJson(Map<String, dynamic> payload) => _channel?.sink.add(jsonEncode(payload));
  void sendOpus(Uint8List packet) => _channel?.sink.add(packet);

  Future<void> disconnect() async {
    sessionId = null;
    await _channel?.sink.close();
    _channel = null;
    _state.add(SocketState.disconnected);
  }

  void dispose() {
    _channel?.sink.close();
    _state.close();
    _events.close();
    _audio.close();
  }
}
