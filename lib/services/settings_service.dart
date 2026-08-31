import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/xiaozhi_settings.dart';

class SettingsService {
  static const _secure = FlutterSecureStorage();

  Future<XiaozhiSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    var clientId = prefs.getString('clientId') ?? '';
    if (clientId.isEmpty) {
      clientId = const Uuid().v4();
      await prefs.setString('clientId', clientId);
    }
    var deviceId = prefs.getString('deviceId') ?? '';
    if (deviceId.isEmpty) {
      deviceId = _randomMac();
      await prefs.setString('deviceId', deviceId);
    }
    return XiaozhiSettings(
      assistantName: prefs.getString('assistantName') ?? 'Lily',
      otaUrl: prefs.getString('otaUrl') ?? 'https://api.tenclass.net/xiaozhi/ota/',
      wsUrl: prefs.getString('wsUrl') ?? '',
      token: await _secure.read(key: 'token') ?? '',
      deviceId: deviceId.toLowerCase(),
      clientId: clientId,
      protocolVersion: prefs.getString('protocolVersion') ?? '1',
      autoReconnect: prefs.getBool('autoReconnect') ?? true,
      provisioned: prefs.getBool('provisioned') ?? false,
    );
  }

  Future<void> save(XiaozhiSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('assistantName', s.assistantName);
    await prefs.setString('otaUrl', s.otaUrl);
    await prefs.setString('wsUrl', s.wsUrl);
    await prefs.setString('deviceId', s.deviceId.toLowerCase());
    await prefs.setString('clientId', s.clientId);
    await prefs.setString('protocolVersion', s.protocolVersion);
    await prefs.setBool('autoReconnect', s.autoReconnect);
    await prefs.setBool('provisioned', s.provisioned);
    await _secure.write(key: 'token', value: s.token);
  }

  Future<XiaozhiSettings> resetIdentity(XiaozhiSettings current) async {
    final s = current.copyWith(
      deviceId: _randomMac(),
      clientId: const Uuid().v4(),
      wsUrl: '',
      token: '',
      provisioned: false,
    );
    await save(s);
    return s;
  }

  String _randomMac() {
    final r = Random.secure();
    final b = List<int>.generate(6, (_) => r.nextInt(256));
    b[0] = (b[0] & 0xFC) | 0x02; // local-admin + unicast
    return b.map((v) => v.toRadixString(16).padLeft(2, '0')).join(':');
  }
}
