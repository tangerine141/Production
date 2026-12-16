import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';

class _Preset {
  final String name;
  final int bpm;
  final double swing;
  final Map<DrumSound, String> rows; // 'x' = mạnh, 'o' = nhẹ, '.' = tắt
  const _Preset(this.name, this.bpm, this.swing, this.rows);
}

const _presets = [
  _Preset('House', 124, 0, {
    DrumSound.kick: 'x...x...x...x...',
    DrumSound.clap: '....x.......x...',
    DrumSound.closedHat: '.o.o.o.o.o.o.o.o',
    DrumSound.openHat: '..x...x...x...x.',
  }),
  _Preset('Boom bap', 90, 0.45, {
    DrumSound.kick: 'x......x..x.....',
    DrumSound.snare: '....x.......x...',
    DrumSound.closedHat: 'x.o.x.o.x.o.x.o.',
    DrumSound.perc: '...............o',
  }),
  _Preset('Trap', 140, 0, {
    DrumSound.kick: 'x..x......x.....',
    DrumSound.clap: '........x.......',
    DrumSound.snare: '........x.......',
    DrumSound.closedHat: 'xoxoxoxoxoxxxoxo',
    DrumSound.openHat: '..............x.',
  }),
  _Preset('Pop / Rock', 110, 0, {
    DrumSound.kick: 'x.......x.x.....',
    DrumSound.snare: '....x.......x...',
    DrumSound.closedHat: 'x.o.x.o.x.o.x.o.',
  }),
  _Preset('Techno', 130, 0, {
    DrumSound.kick: 'x...x...x...x...',
    DrumSound.closedHat: '..x...x...x...x.',
    DrumSound.clap: '....x.......x...',
    DrumSound.perc: '.o..o..o.o..o..o',
  }),
  _Preset('Reggaeton', 95, 0, {
    DrumSound.kick: 'x...x...x...x...',
    DrumSound.snare: '...x..x....x..x.',
    DrumSound.closedHat: 'o.o.o.o.o.o.o.o.',
  }),
  _Preset('Drum & Bass', 172, 0, {
    DrumSound.kick: 'x.........x.....',
    DrumSound.snare: '....x.......x...',
    DrumSound.closedHat: 'o.o.o.o.o.o.o.o.',
  }),
];

class SequencerTool extends StatefulWidget {
  const SequencerTool({super.key});

  @override
  State<SequencerTool> createState() => _SequencerToolState();
}

class _SequencerToolState extends State<SequencerTool> {
  static const tracks = DrumSound.values;
  final Map<DrumSound, List<double>> grid = {for (final t in DrumSound.values) t: List.filled(16, 0.0)};
  final Set<DrumSound> muted = {};
  double bpm = 120;
  double swing = 0;
  bool playing = false;
  int step = -1;
  DateTime? _start;
  Timer? _ticker;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadPreset(_presets.first);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _debounce?.cancel();
    AudioService.instance.stopLoop();
    super.dispose();
  }

  void _loadPreset(_Preset p) {
    for (final t in tracks) {
      final row = p.rows[t] ?? '................';
      for (var i = 0; i < 16; i++) {
        grid[t]![i] = switch (row[i]) {
          'x' => 1.0,
          'o' => 0.55,
          _ => 0.0,
        };
      }
    }
    bpm = p.bpm.toDouble();
    swing = p.swing;
    _changed();
  }

  double get _stepSec => 60 / bpm / 4;

  Float32List _render() {
    final stepSamples = _stepSec * kSampleRate;
    final len = (stepSamples * 16).round();
    final buf = Float32List(len);
    const gains = {
      DrumSound.kick: 0.9,
      DrumSound.snare: 0.6,
      DrumSound.clap: 0.55,
      DrumSound.closedHat: 0.35,
      DrumSound.openHat: 0.3,
      DrumSound.perc: 0.35,
    };
    for (final t in tracks) {
      if (muted.contains(t)) continue;
      final sample = drum(t);
      for (var i = 0; i < 16; i++) {
        final v = grid[t]![i];
        if (v <= 0) continue;
        var pos = i * stepSamples;
        if (i.isOdd) pos += swing * stepSamples * 0.5;
        mixInto(buf, sample, pos.round(), v * gains[t]!);
      }
    }
    // Limiter mềm để tránh clipping.
    for (var i = 0; i < buf.length; i++) {
      final x = buf[i];
      buf[i] = (2 / math.pi) * math.atan(x * 1.4);
    }
    return buf;
  }

  void _changed() {
    setState(() {});
    if (!playing) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), _restart);
  }

  double _loopSec = 0;

  Future<void> _restart() async {
    // Giữ nguyên vị trí tương đối trong ô nhịp để chỉnh pattern không bị “nhảy” về đầu.
    var fraction = 0.0;
    if (_start != null && _loopSec > 0) {
      final el = DateTime.now().difference(_start!).inMicroseconds / 1e6;
      fraction = (el % _loopSec) / _loopSec;
    }
    final data = _render();
    _loopSec = data.length / kSampleRate;
    final pos = fraction * _loopSec;
    _start = DateTime.now().subtract(Duration(microseconds: (pos * 1e6).round()));
    await AudioService.instance.playLoop(data, startAt: Duration(microseconds: (pos * 1e6).round()));
  }

  Future<void> _togglePlay() async {
    if (playing) {
      _ticker?.cancel();
      await AudioService.instance.stopLoop();
      _start = null;
      setState(() {
        playing = false;
        step = -1;
      });
      return;
    }
    setState(() => playing = true);
    await _restart();
    _ticker = Timer.periodic(const Duration(milliseconds: 20), (_) {
      if (_start == null) return;
      final el = DateTime.now().difference(_start!).inMicroseconds / 1e6;
      final s = (el / _stepSec).floor() % 16;
      if (s != step) setState(() => step = s);
    });
  }

  void _toggle(DrumSound t, int i) {
    grid[t]![i] = grid[t]![i] > 0 ? 0 : 1.0;
    _changed();
  }

  void _cycleVelocity(DrumSound t, int i) {
    final v = grid[t]![i];
    grid[t]![i] = v == 0 ? 0.55 : (v > 0.8 ? 0.55 : 1.0);
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Chạm ô để bật/tắt. Nhấn giữ để đổi velocity (mạnh/nhẹ). Ô sáng mờ = nốt nhẹ.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in _presets) ActionChip(label: Text(p.name), onPressed: () => _loadPreset(p)),
            ActionChip(
              avatar: const Icon(Icons.clear, size: 16),
              label: const Text('Xóa'),
              onPressed: () {
                for (final t in tracks) {
                  grid[t]!.fillRange(0, 16, 0);
                }
                _changed();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            FilledButton.icon(
              onPressed: _togglePlay,
              icon: Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
              label: Text(playing ? 'Dừng' : 'Phát'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BPM: ${bpm.round()}  ·  1 ô nhịp = ${(60 / bpm * 4).toStringAsFixed(2)} s'),
                  Slider(
                    min: 60,
                    max: 180,
                    divisions: 120,
                    value: bpm,
                    onChanged: (v) {
                      bpm = v.roundToDouble();
                      _changed();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        Text('Swing: ${(swing * 100).round()}%  (≈ ${(50 + swing * 25).round()}% theo cách tính của DAW)'),
        Slider(
          value: swing,
          onChanged: (v) {
            swing = v;
            _changed();
          },
        ),
        const SizedBox(height: 8),
        // Đánh số bước
        Row(
          children: [
            const SizedBox(width: 78),
            for (var i = 0; i < 16; i++)
              Expanded(
                child: Center(
                  child: Text(
                    i % 4 == 0 ? '${i ~/ 4 + 1}' : '·',
                    style: TextStyle(
                      fontSize: 11,
                      color: i == step ? cs.primary : cs.onSurfaceVariant,
                      fontWeight: i % 4 == 0 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (final t in tracks) _row(t, cs),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Gợi ý: phách chính nằm ở bước 1, 5, 9, 13 (số đậm). '
              'Snare/clap ở bước 5 và 13 tạo backbeat; chỉ ở bước 9 tạo cảm giác half-time (trap). '
              'Thử tắt kick (nút mute) để nghe vai trò của từng thành phần.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(DrumSound t, ColorScheme cs) {
    final isMuted = muted.contains(t);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: InkWell(
              onTap: () {
                isMuted ? muted.remove(t) : muted.add(t);
                _changed();
              },
              onLongPress: () => AudioService.instance.playOnce(drum(t)),
              child: Row(
                children: [
                  Icon(isMuted ? Icons.volume_off : Icons.volume_up, size: 14, color: isMuted ? cs.error : cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(t.label, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
          for (var i = 0; i < 16; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => _toggle(t, i),
                onLongPress: () => _cycleVelocity(t, i),
                child: AspectRatio(
                  aspectRatio: 0.8,
                  child: Container(
                    margin: EdgeInsets.only(left: i % 4 == 0 ? 3 : 1, right: 1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: grid[t]![i] > 0
                          ? cs.primary.withValues(alpha: isMuted ? 0.25 : (grid[t]![i] > 0.8 ? 1 : 0.5))
                          : (i ~/ 4).isEven
                          ? cs.onSurface.withValues(alpha: 0.10)
                          : cs.onSurface.withValues(alpha: 0.06),
                      border: i == step ? Border.all(color: cs.tertiary, width: 2) : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
