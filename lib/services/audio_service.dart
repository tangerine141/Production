import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'dsp.dart';

/// Phát âm thanh được tạo trong bộ nhớ (WAV). Có 1 kênh loop (cho sequencer)
/// và một nhóm kênh "one-shot" để phát nốt/hiệu ứng chồng lên nhau.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  /// Dùng trong kiểm thử: nếu được gán, mọi lệnh phát được ghi lại thay vì phát thật.
  @visibleForTesting
  void Function(String kind, Float32List samples, Duration startAt)? testHook;
  @visibleForTesting
  VoidCallback? testStopHook;

  late final AudioPlayer _loop = AudioPlayer(playerId: 'loop');
  late final List<AudioPlayer> _shots = List.generate(4, (i) => AudioPlayer(playerId: 'shot$i'));
  final Set<AudioPlayer> _mixingShots = {};
  int _next = 0;

  Future<void> _loopQueue = Future.value();
  int _loopRequest = 0;

  /// Xếp hàng các lệnh trên kênh loop và bỏ qua lệnh đã cũ, để bấm phát/dừng
  /// dồn dập vẫn kết thúc đúng như lần bấm cuối cùng.
  Future<void> _onLoop(Future<void> Function() command) {
    final request = ++_loopRequest;
    return _loopQueue = _loopQueue.then((_) async {
      if (request != _loopRequest) return;
      try {
        await command();
      } catch (e) {
        debugPrint('Audio error: $e');
      }
    });
  }

  /// Trên Android, mỗi kênh mặc định tự giành quyền phát âm thanh: một nốt nghe thử
  /// sẽ làm tắt vòng đang phát. Vì vậy các kênh one-shot chỉ trộn tiếng, không giành quyền.
  Future<void> _mixOnAndroid(AudioPlayer p) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android || _mixingShots.contains(p)) return;
    await p.setAudioContext(AudioContext(android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none)));
    _mixingShots.add(p);
  }

  Future<void> playOnce(Float32List samples) async {
    if (testHook != null) return testHook!('once', samples, Duration.zero);
    final p = _shots[_next];
    _next = (_next + 1) % _shots.length;
    try {
      await _mixOnAndroid(p);
      await p.stop();
      await p.setReleaseMode(ReleaseMode.stop);
      await p.play(BytesSource(encodeWav(samples), mimeType: 'audio/wav'));
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  /// Phát lặp; [startAt] cho phép tiếp tục từ vị trí cũ khi pattern thay đổi.
  Future<void> playLoop(Float32List samples, {Duration startAt = Duration.zero}) async {
    if (testHook != null) return testHook!('loop', samples, startAt);
    await _onLoop(() async {
      await _loop.stop();
      await _loop.setReleaseMode(ReleaseMode.loop);
      await _loop.play(BytesSource(encodeWav(samples), mimeType: 'audio/wav'), position: startAt);
    });
  }

  /// Phát một bản dài một lần (cả bài) trên kênh loop, để nút Dừng dùng chung.
  Future<void> playTrack(Float32List samples) async {
    if (testHook != null) return testHook!('track', samples, Duration.zero);
    await _onLoop(() async {
      await _loop.stop();
      await _loop.setReleaseMode(ReleaseMode.stop);
      await _loop.play(BytesSource(encodeWav(samples), mimeType: 'audio/wav'));
    });
  }

  Future<void> stopLoop() async {
    if (testHook != null) return testStopHook?.call();
    await _onLoop(_loop.stop);
  }
}
