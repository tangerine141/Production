import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'dsp.dart';

/// Phát âm thanh được tạo trong bộ nhớ (WAV). Có 1 kênh loop (cho sequencer)
/// và một nhóm kênh "one-shot" để phát nốt/hiệu ứng chồng lên nhau.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _loop = AudioPlayer(playerId: 'loop');
  final List<AudioPlayer> _shots = List.generate(4, (i) => AudioPlayer(playerId: 'shot$i'));
  int _next = 0;

  Future<void> playOnce(Float32List samples) async {
    final p = _shots[_next];
    _next = (_next + 1) % _shots.length;
    try {
      await p.stop();
      await p.setReleaseMode(ReleaseMode.stop);
      await p.play(BytesSource(encodeWav(samples), mimeType: 'audio/wav'));
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  /// Phát lặp; [startAt] cho phép tiếp tục từ vị trí cũ khi pattern thay đổi.
  Future<void> playLoop(Float32List samples, {Duration startAt = Duration.zero}) async {
    try {
      await _loop.stop();
      await _loop.setReleaseMode(ReleaseMode.loop);
      await _loop.play(BytesSource(encodeWav(samples), mimeType: 'audio/wav'), position: startAt);
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  Future<void> stopLoop() async {
    try {
      await _loop.stop();
    } catch (_) {}
  }

  Future<void> stopAll() async {
    await stopLoop();
    for (final p in _shots) {
      try {
        await p.stop();
      } catch (_) {}
    }
  }
}
