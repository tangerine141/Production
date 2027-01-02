import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';
import '../services/music_theory.dart';
import '../widgets/piano_keyboard.dart';
import '../l10n/lang.dart';

class PianoTool extends StatefulWidget {
  const PianoTool({super.key});

  @override
  State<PianoTool> createState() => _PianoToolState();
}

class _PianoToolState extends State<PianoTool> {
  int octave = 4; // octave bắt đầu
  Wave wave = Wave.triangle;
  int? last;
  int? prev;
  final Map<String, Float32List> _cache = {};

  Float32List _note(int midi) => _cache.putIfAbsent('${wave.index}-$midi', () {
    final s = renderNotes(
      [midiToFreq(midi)],
      SynthPatch(
        wave: wave,
        amp: const Adsr(attack: 0.005, decay: 0.3, sustain: 0.6, release: 0.3),
        cutoff: wave == Wave.sine ? 20000 : 5000,
      ),
      hold: 0.9,
    );
    fade(s, ms: 3);
    return s;
  });

  void _play(int m) {
    AudioService.instance.playOnce(_note(m));
    setState(() {
      prev = last;
      last = m;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final start = (octave + 1) * 12;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: last == null
                ? Text(tr('Chạm vào phím đàn để nghe nốt và xem tần số.'))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            midiName(last!),
                            style: tt.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: cs.primary),
                          ),
                          const SizedBox(width: 12),
                          Text('(${tr(solfege[last! % 12])})', style: tt.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(tr('Tần số: {0} Hz', [midiToFreq(last!).toStringAsFixed(2)]), style: tt.titleMedium),
                      Text(tr('MIDI: {0}  ·  Bước sóng ≈ {1} m', [last, (343 / midiToFreq(last!)).toStringAsFixed(2)])),
                      if (prev != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          tr('Từ {0} → {1}: {2} bán cung{3}', [
                            midiName(prev!),
                            midiName(last!),
                            (last! - prev!).abs(),
                            (last! - prev!).abs() <= 12 ? ' · ${tr(intervalNames[(last! - prev!).abs()]!)}' : '',
                          ]),
                          style: tt.bodyMedium?.copyWith(color: cs.tertiary),
                        ),
                        Text(tr('Tỉ lệ tần số: {0}', [(midiToFreq(last!) / midiToFreq(prev!)).toStringAsFixed(3)]), style: tt.bodySmall),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        PianoKeyboard(startMidi: start, octaves: 2, pressed: {?last}, onTap: _play, height: 180),
        const SizedBox(height: 12),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(tr('Quãng tám: ')),
            IconButton(onPressed: octave > 0 ? () => setState(() => octave--) : null, icon: const Icon(Icons.chevron_left)),
            Text('C$octave – C${octave + 2}', style: tt.titleMedium),
            IconButton(onPressed: octave < 6 ? () => setState(() => octave++) : null, icon: const Icon(Icons.chevron_right)),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<Wave>(
          showSelectedIcon: false,
          segments: [for (final w in Wave.values) ButtonSegment(value: w, label: Text(w.label))],
          selected: {wave},
          onSelectionChanged: (s) => setState(() => wave = s.first),
        ),
        const SizedBox(height: 16),
        Text(tr('Ghi nhớ'), style: tt.titleMedium),
        const SizedBox(height: 4),
        Text(
          tr(
            '• A4 = 440 Hz là chuẩn lên dây.\n• Mỗi bán cung nhân tần số với 2^(1/12) ≈ 1.0595.\n• Lên một quãng tám = nhân đôi tần số.\n• Loa điện thoại thường không phát được dưới ~100–150 Hz: thử nghe C1–C2 trên điện thoại và tai nghe để so sánh.',
          ),
        ),
      ],
    );
  }
}
