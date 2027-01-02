import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';
import '../services/music_theory.dart';
import '../widgets/piano_keyboard.dart';
import '../l10n/lang.dart';

const _pad = SynthPatch(
  wave: Wave.saw,
  amp: Adsr(attack: 0.02, decay: 0.4, sustain: 0.6, release: 0.5),
  cutoff: 1800,
  unison: 2,
  detuneCents: 8,
);

class ChordsTool extends StatefulWidget {
  const ChordsTool({super.key});

  @override
  State<ChordsTool> createState() => _ChordsToolState();
}

class _ChordsToolState extends State<ChordsTool> {
  int tonic = 0;
  int scaleIdx = 0;
  bool sevenths = false;
  List<int> shown = [];
  String shownName = '';
  // Hợp âm tự chọn
  int customRoot = 0;
  int customType = 0;

  ScaleType get scale => scales[scaleIdx];

  void _playChord(List<int> notes, String name) {
    setState(() {
      shown = notes;
      shownName = name;
    });
    AudioService.instance.playOnce(renderNotes(notes.map(midiToFreq).toList(), _pad, hold: 1.0));
  }

  Future<void> _playScale() async {
    final notes = [...scale.steps.map((s) => 60 + tonic + s), 72 + tonic];
    final buf = <double>[];
    for (final n in notes) {
      final s = renderNotes(
        [midiToFreq(n)],
        const SynthPatch(wave: Wave.triangle, cutoff: 4000, amp: Adsr(attack: 0.005, decay: 0.2, sustain: 0.5, release: 0.08)),
        hold: 0.25,
      );
      buf.addAll(s);
    }
    setState(() {
      shown = notes;
      shownName = '${noteNames[tonic]} ${scale.vi}';
    });
    final out = Float32List.fromList(buf);
    AudioService.instance.playOnce(out);
  }

  Future<void> _playProgression(List<int> degrees) async {
    final chords = diatonicChords(tonic, scale, sevenths: sevenths);
    if (chords.isEmpty) return;
    final all = <double>[];
    for (final d in degrees) {
      final c = chords[d];
      // Hạ các hợp âm cao xuống để voice leading gọn hơn.
      final notes = c.notes.map((n) => n - (c.root > 7 + tonic % 12 ? 12 : 0)).toList();
      all.addAll(renderNotes([...notes.map(midiToFreq), midiToFreq(notes.first - 12)], _pad, hold: 0.9));
    }
    setState(() {
      shown = [];
      shownName = degrees.map((d) => chords[d].name).join(' – ');
    });
    AudioService.instance.playOnce(Float32List.fromList(all));
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final chords = diatonicChords(tonic, scale, sevenths: sevenths);
    final scaleNotes = scale.steps.map((s) => (tonic + s) % 12).toList();
    final highlights = <int, Color>{};
    for (var m = 48; m <= 84; m++) {
      final idx = scaleNotes.indexOf(m % 12);
      if (idx >= 0) {
        highlights[m] = idx == 0 ? cs.primary : (scale.characteristic == idx ? Colors.amber : cs.secondary.withValues(alpha: 0.55));
      }
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            DropdownButton<int>(
              value: tonic,
              items: [for (var i = 0; i < 12; i++) DropdownMenuItem(value: i, child: Text(noteNames[i]))],
              onChanged: (v) => setState(() => tonic = v!),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                value: scaleIdx,
                items: [
                  for (var i = 0; i < scales.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(isEn ? scales[i].name : '${scales[i].vi}  ·  ${scales[i].name}', overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => scaleIdx = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(tr('Nốt: {0}', [scaleNotes.map((n) => noteNames[n]).join('  ')]), style: tt.titleMedium),
        Text(tr('Công thức (bán cung): {0}', [scale.steps.join(' – ')]), style: tt.bodySmall),
        if (scale.characteristic != null)
          Text(
            tr('Nốt đặc trưng (vàng): {0}', [noteNames[scaleNotes[scale.characteristic!]]]),
            style: tt.bodySmall?.copyWith(color: Colors.amber),
          ),
        const SizedBox(height: 12),
        PianoKeyboard(
          startMidi: 48,
          octaves: 3,
          highlights: highlights,
          pressed: shown.toSet(),
          onTap: (m) => AudioService.instance.playOnce(renderNotes([midiToFreq(m)], _pad, hold: 0.5)),
          height: 140,
        ),
        const SizedBox(height: 8),
        if (shownName.isNotEmpty)
          Center(
            child: Text(shownName, style: tt.titleLarge?.copyWith(color: cs.primary)),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _playScale, icon: const Icon(Icons.trending_up), label: Text(tr('Phát âm giai'))),
        const SizedBox(height: 16),
        if (chords.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text(tr('Hợp âm trong giọng'), style: tt.titleMedium)),
              Text(tr('Hợp âm 7')),
              Switch(value: sevenths, onChanged: (v) => setState(() => sevenths = v)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in chords)
                SizedBox(
                  width: 86,
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                    onPressed: () => _playChord(c.notes, c.name),
                    child: Column(
                      children: [
                        Text(c.roman, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(c.name, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(tr('Vòng hợp âm phổ biến'), style: tt.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in const [
                ('I–V–vi–IV', [0, 4, 5, 3]),
                ('vi–IV–I–V', [5, 3, 0, 4]),
                ('I–vi–IV–V', [0, 5, 3, 4]),
                ('ii–V–I', [1, 4, 0]),
                ('IV–V–iii–vi', [3, 4, 2, 5]),
                ('i–VI–III–VII*', [0, 5, 2, 6]),
              ])
                ActionChip(label: Text(p.$1), onPressed: () => _playProgression(p.$2)),
            ],
          ),
          Text(tr('* Dùng với âm giai thứ. Tên số La Mã của vòng tính theo giọng đang chọn.'), style: tt.bodySmall),
        ] else
          Text(tr('Âm giai ngũ cung/blues không tạo hợp âm 3 nốt theo bậc — hãy dùng để viết giai điệu.'), style: tt.bodySmall),
        const Divider(height: 32),
        Text(tr('Tự chọn hợp âm'), style: tt.titleMedium),
        Row(
          children: [
            DropdownButton<int>(
              value: customRoot,
              items: [for (var i = 0; i < 12; i++) DropdownMenuItem(value: i, child: Text(noteNames[i]))],
              onChanged: (v) => setState(() => customRoot = v!),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                value: customType,
                items: [
                  for (var i = 0; i < chordTypes.length; i++)
                    DropdownMenuItem(value: i, child: Text('${chordTypes[i].vi} (${chordTypes[i].intervals.join('-')})')),
                ],
                onChanged: (v) => setState(() => customType = v!),
              ),
            ),
            IconButton.filled(
              onPressed: () {
                final t = chordTypes[customType];
                _playChord(t.intervals.map((i) => 60 + customRoot + i).toList(), '${noteNames[customRoot]}${t.symbol}');
              },
              icon: const Icon(Icons.play_arrow),
            ),
          ],
        ),
      ],
    );
  }
}
