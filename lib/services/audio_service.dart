import 'dart:async';
import 'dart:typed_data';
import 'package:record/record.dart';
import 'package:opus_dart/opus_dart.dart';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';

class XiaozhiAudioService {
  static const inputRate = 16000;
  static const frameMs = 60;
  static const samplesPerFrame = inputRate * frameMs ~/ 1000; // 960
  static const bytesPerFrame = samplesPerFrame * 2;

  final AudioRecorder _recorder = AudioRecorder();
  SimpleOpusEncoder? _encoder;
  SimpleOpusDecoder? _decoder;
  StreamSubscription<Uint8List>? _recordSub;
  final List<int> _pcmBuffer = [];
  int _outputRate = 24000;
  bool _recording = false;
  bool _playerReady = false;

  bool get recording => _recording;

  Future<void> initialize() async {
    _encoder ??= SimpleOpusEncoder(sampleRate: inputRate, channels: 1, application: Application.voip);
    await configureOutput(_outputRate);
  }

  Future<void> configureOutput(int sampleRate) async {
    if (sampleRate != 8000 && sampleRate != 12000 && sampleRate != 16000 && sampleRate != 24000 && sampleRate != 48000) {
      sampleRate = 24000;
    }
    if (_playerReady && _outputRate == sampleRate && _decoder != null) return;
    _decoder?.destroy();
    _decoder = SimpleOpusDecoder(sampleRate: sampleRate, channels: 1);
    _outputRate = sampleRate;
    if (_playerReady) await FlutterPcmSound.release();
    await FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1);
    await FlutterPcmSound.setFeedThreshold(sampleRate ~/ 8);
    FlutterPcmSound.setFeedCallback((_) {});
    _playerReady = true;
  }

  Future<void> startCapture(void Function(Uint8List opusPacket) onPacket) async {
    if (_recording) return;
    if (!await _recorder.hasPermission()) throw Exception('Ứng dụng chưa được cấp quyền micro');
    await initialize();
    _pcmBuffer.clear();
    final stream = await _recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: inputRate,
      numChannels: 1,
      echoCancel: true,
      noiseSuppress: true,
      autoGain: true,
    ));
    _recording = true;
    _recordSub = stream.listen((chunk) {
      _pcmBuffer.addAll(chunk);
      while (_pcmBuffer.length >= bytesPerFrame) {
        final bytes = Uint8List.fromList(_pcmBuffer.sublist(0, bytesPerFrame));
        _pcmBuffer.removeRange(0, bytesPerFrame);
        final bd = ByteData.sublistView(bytes);
        final pcm = Int16List(samplesPerFrame);
        for (var i = 0; i < samplesPerFrame; i++) {
          pcm[i] = bd.getInt16(i * 2, Endian.little);
        }
        final packet = _encoder!.encode(input: pcm);
        if (packet.isNotEmpty) onPacket(packet);
      }
    });
  }

  Future<void> stopCapture() async {
    if (!_recording) return;
    _recording = false;
    await _recordSub?.cancel();
    _recordSub = null;
    await _recorder.stop();
    _pcmBuffer.clear();
  }

  Future<void> playOpus(Uint8List packet) async {
    if (!_playerReady || _decoder == null) await initialize();
    try {
      final pcm = _decoder!.decode(input: packet);
      if (pcm.isEmpty) return;
      await FlutterPcmSound.feed(PcmArrayInt16.fromList(pcm));
      FlutterPcmSound.start();
    } catch (_) {}
  }

  Future<void> stopPlayback() async {
    // flutter_pcm_sound stops naturally when no more samples are fed.
  }

  Future<void> dispose() async {
    await stopCapture();
    _encoder?.destroy();
    _decoder?.destroy();
    _encoder = null;
    _decoder = null;
    if (_playerReady) await FlutterPcmSound.release();
    _recorder.dispose();
  }
}
