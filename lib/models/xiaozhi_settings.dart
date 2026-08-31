class XiaozhiSettings {
  final String assistantName;
  final String otaUrl;
  final String wsUrl;
  final String token;
  final String deviceId;
  final String clientId;
  final String protocolVersion;
  final bool autoReconnect;
  final bool provisioned;

  const XiaozhiSettings({
    this.assistantName = 'Lily',
    this.otaUrl = 'https://api.tenclass.net/xiaozhi/ota/',
    this.wsUrl = '',
    this.token = '',
    this.deviceId = '',
    this.clientId = '',
    this.protocolVersion = '1',
    this.autoReconnect = true,
    this.provisioned = false,
  });

  XiaozhiSettings copyWith({
    String? assistantName,
    String? otaUrl,
    String? wsUrl,
    String? token,
    String? deviceId,
    String? clientId,
    String? protocolVersion,
    bool? autoReconnect,
    bool? provisioned,
  }) => XiaozhiSettings(
    assistantName: assistantName ?? this.assistantName,
    otaUrl: otaUrl ?? this.otaUrl,
    wsUrl: wsUrl ?? this.wsUrl,
    token: token ?? this.token,
    deviceId: deviceId ?? this.deviceId,
    clientId: clientId ?? this.clientId,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    provisioned: provisioned ?? this.provisioned,
  );
}
