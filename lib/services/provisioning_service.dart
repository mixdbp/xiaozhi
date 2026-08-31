import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/xiaozhi_settings.dart';

class ActivationInfo {
  final String code;
  final String message;
  final String challenge;
  final int timeoutMs;
  const ActivationInfo({required this.code, required this.message, required this.challenge, required this.timeoutMs});
}

class ProvisionResult {
  final XiaozhiSettings settings;
  final ActivationInfo? activation;
  const ProvisionResult({required this.settings, this.activation});
  bool get needsActivation => activation != null && activation!.code.isNotEmpty;
}

enum ActivationPollResult { activated, pending, failed }

class ProvisioningService {
  final http.Client _client;
  ProvisioningService({http.Client? client}) : _client = client ?? http.Client();

  Future<ProvisionResult> check(XiaozhiSettings settings) async {
    final uri = Uri.parse(_normalizeOta(settings.otaUrl));
    final response = await _client.post(
      uri,
      headers: _headers(settings),
      body: jsonEncode(_systemInfo(settings)),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('OTA trả về HTTP ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final ws = data['websocket'];
    var updated = settings;
    if (ws is Map) {
      final url = '${ws['url'] ?? ''}'.trim();
      final token = '${ws['token'] ?? ''}'.trim();
      final version = '${ws['version'] ?? settings.protocolVersion}'.trim();
      if (url.isNotEmpty) {
        updated = updated.copyWith(
          wsUrl: url,
          token: token,
          protocolVersion: version.isEmpty ? '1' : version,
        );
      }
    }
    final act = data['activation'];
    if (act is Map && '${act['code'] ?? ''}'.isNotEmpty) {
      return ProvisionResult(
        settings: updated.copyWith(provisioned: false),
        activation: ActivationInfo(
          code: '${act['code']}',
          message: '${act['message'] ?? ''}',
          challenge: '${act['challenge'] ?? ''}',
          timeoutMs: (act['timeout_ms'] is num) ? (act['timeout_ms'] as num).toInt() : 300000,
        ),
      );
    }
    return ProvisionResult(
      settings: updated.copyWith(provisioned: updated.wsUrl.isNotEmpty),
    );
  }

  Future<ActivationPollResult> pollActivation(XiaozhiSettings settings) async {
    final base = _normalizeOta(settings.otaUrl);
    final uri = Uri.parse(base.endsWith('/') ? '${base}activate' : '$base/activate');
    try {
      final response = await _client.post(uri, headers: _headers(settings), body: '{}')
          .timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) return ActivationPollResult.activated;
      if (response.statusCode == 202) return ActivationPollResult.pending;
      return ActivationPollResult.failed;
    } catch (_) {
      return ActivationPollResult.failed;
    }
  }

  Map<String, String> _headers(XiaozhiSettings s) => {
    'Activation-Version': '1',
    'Device-Id': s.deviceId.toLowerCase(),
    'Client-Id': s.clientId,
    'User-Agent': 'lily-xiaozhi-android/0.2.0',
    'Accept-Language': 'vi-VN',
    'Content-Type': 'application/json',
  };

  Map<String, dynamic> _systemInfo(XiaozhiSettings s) => {
    'version': 2,
    'language': 'vi-VN',
    'flash_size': 0,
    'minimum_free_heap_size': 0,
    'mac_address': s.deviceId.toLowerCase(),
    'uuid': s.clientId,
    'chip_model_name': 'android',
    'chip_info': {'model': 0, 'cores': 0, 'revision': 0, 'features': 0},
    'application': {
      'name': 'lily-xiaozhi-android',
      'version': '0.2.0',
      'compile_time': '2026-08-31T00:00:00Z',
      'idf_version': '',
      'elf_sha256': '',
    },
    'partition_table': [],
    'ota': {'label': 'factory'},
    'board': {'type': 'android', 'name': 'Lily Xiaozhi', 'mac': s.deviceId.toLowerCase()},
  };

  String _normalizeOta(String value) {
    var v = value.trim();
    if (v.isEmpty) v = 'https://api.tenclass.net/xiaozhi/ota/';
    return v;
  }

  void dispose() => _client.close();
}
