import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../services/audio_service.dart';
import '../services/beat_engine.dart';
import '../services/beat_store.dart';
import '../services/dsp.dart';
import '../services/file_share.dart';
import '../services/music_theory.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';

class _Preset {
  final String name;
  final int bpm;
  final double swing;
  final Map<DrumSound, String> rows; // 'x' = mạnh, 'o' = nhẹ, '.' = tắt
  final String bass; // '0'..'7' = bậc âm giai, '.' = nghỉ
  final int key;
  final bool minor;
  final BassSound sound;
  const _Preset(this.name, this.bpm, this.swing, this.rows, this.bass, this.key, this.minor, this.sound);
}

const _presets = [
  _Preset(
    'House',
    124,
    0,
    {
      DrumSound.kick: 'x...x...x...x...',
      DrumSound.clap: '....x.......x...',
      DrumSound.closedHat: '.o.o.o.o.o.o.o.o',
      DrumSound.openHat: '..x...x...x...x.',
    },
    '..0...0...0...4.',
    9,
    true,
    BassSound.pluck,
  ),
  _Preset(
    'Boom bap',
    90,
    0.45,
    {
      DrumSound.kick: 'x......x..x.....',
      DrumSound.snare: '....x.......x...',
      DrumSound.closedHat: 'x.o.x.o.x.o.x.o.',
      DrumSound.perc: '...............o',
    },
    '0......0..3.....',
    2,
    true,
    BassSound.sub808,
  ),
  _Preset(
    'Trap',
    140,
    0,
    {
      DrumSound.kick: 'x..x......x.....',
      DrumSound.clap: '........x.......',
      DrumSound.snare: '........x.......',
      DrumSound.closedHat: 'xoxoxoxoxoxxxoxo',
      DrumSound.openHat: '..............x.',
    },
    '0..0......4.....',
    4,
    true,
    BassSound.sub808,
  ),
  _Preset(
    'Pop / Rock',
    110,
    0,
    {DrumSound.kick: 'x.......x.x.....', DrumSound.snare: '....x.......x...', DrumSound.closedHat: 'x.o.x.o.x.o.x.o.'},
    '0...0...4...5...',
    0,
    false,
    BassSound.pluck,
  ),
  _Preset(
    'Techno',
    130,
    0,
    {
      DrumSound.kick: 'x...x...x...x...',
      DrumSound.closedHat: '..x...x...x...x.',
      DrumSound.clap: '....x.......x...',
      DrumSound.perc: '.o..o..o.o..o..o',
    },
    '..0...0...0.7.0.',
    9,
    true,
    BassSound.acid,
  ),
  _Preset(
    'Reggaeton',
    95,
    0,
    {DrumSound.kick: 'x...x...x...x...', DrumSound.snare: '...x..x....x..x.', DrumSound.closedHat: 'o.o.o.o.o.o.o.o.'},
    '0..0..0.5..5..5.',
    2,
    true,
    BassSound.sub808,
  ),
  _Preset(
    'Drum & Bass',
    172,
    0,
    {DrumSound.kick: 'x.........x.....', DrumSound.snare: '....x.......x...', DrumSound.closedHat: 'o.o.o.o.o.o.o.o.'},
    '0.........0..3..',
    4,
    true,
    BassSound.reese,
  ),
];

Beat _fromPreset(_Preset p) {
  final b = Beat(name: p.name, bpm: p.bpm.toDouble(), swing: p.swing, keyRoot: p.key, minor: p.minor, bassSound: p.sound);
  for (final d in DrumSound.values) {
    final row = p.rows[d] ?? '................';
    for (var i = 0; i < Beat.steps; i++) {
      b.drums[d]![i] = switch (row[i]) {
        'x' => 1.0,
        'o' => 0.55,
        _ => 0.0,
      };
    }
  }
  for (var i = 0; i < Beat.steps; i++) {
    b.bass[i] = int.tryParse(p.bass[i]) ?? -1;
  }
  return b;
}

/// Beat Studio: trống 16 bước + bassline + mixer, lưu beat và xuất WAV/MIDI.
class SequencerTool extends StatefulWidget {
  const SequencerTool({super.key});

  @override
  State<SequencerTool> createState() => _SequencerToolState();
}

class _SequencerToolState extends State<SequencerTool> {
  static const tracks = DrumSound.values;
  Beat beat = _fromPreset(_presets.first);
  bool playing = false;
  int step = -1;
  DateTime? _start;
  Timer? _ticker;
  Timer? _debounce;
  Timer? _draftTimer;
  double _loopSec = 0;

  @override
  void initState() {
    super.initState();
    BeatStore.instance.load();
    BeatStore.instance.loadDraft().then((d) {
      if (d != null && !d.isEmpty && mounted) {
        beat = d;
        _changed(saveDraft: false);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _debounce?.cancel();
    if (_draftTimer?.isActive ?? false) BeatStore.instance.saveDraft(beat);
    _draftTimer?.cancel();
    AudioService.instance.stopLoop();
    super.dispose();
  }

  void _loadBeat(Beat b) {
    beat = b.copy();
    _changed();
  }

  double get _stepSec => BeatEngine.stepSec(beat);

  void _changed({bool saveDraft = true}) {
    setState(() {});
    if (saveDraft) {
      _draftTimer?.cancel();
      _draftTimer = Timer(const Duration(milliseconds: 600), () => BeatStore.instance.saveDraft(beat));
    }
    if (!playing) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), _restart);
  }

  Future<void> _restart() async {
    // Giữ nguyên vị trí tương đối trong ô nhịp để chỉnh pattern không bị “nhảy” về đầu.
    var fraction = 0.0;
    if (_start != null && _loopSec > 0) {
      final el = DateTime.now().difference(_start!).inMicroseconds / 1e6;
      fraction = (el % _loopSec) / _loopSec;
    }
    final data = BeatEngine.renderBar(beat);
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
      final s = (el / _stepSec).floor() % Beat.steps;
      if (s != step) setState(() => step = s);
    });
  }

  void _toggle(DrumSound t, int i) {
    beat.drums[t]![i] = beat.drums[t]![i] > 0 ? 0 : 1.0;
    _changed();
  }

  void _cycleVelocity(DrumSound t, int i) {
    final v = beat.drums[t]![i];
    beat.drums[t]![i] = v == 0 ? 0.55 : (v > 0.8 ? 0.55 : 1.0);
    _changed();
  }

  void _setBass(int i, int row) {
    beat.bass[i] = beat.bass[i] == row ? -1 : row;
    if (!playing && beat.bass[i] >= 0) {
      AudioService.instance.playOnce(BeatEngine.bassNote(beat.bassSound, beat.bassMidi(row), _stepSec * 2));
    }
    _changed();
  }

  // ---------------------------------------------------------------- Lưu / mở / xuất
  Future<void> _save() async {
    final ctrl = TextEditingController(text: beat.name);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Lưu beat'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Tên beat', hintText: 'vd: Lofi đêm mưa'),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Lưu')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final overwrite = BeatStore.instance.exists(name);
    beat.name = name.trim();
    await BeatStore.instance.save(beat);
    ProgressService.instance.addCapped('beat', Xp.beatSaved, 3);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(overwrite ? 'Đã cập nhật “${beat.name}”' : 'Đã lưu “${beat.name}” vào Beat của tôi')));
  }

  Future<void> _openLibrary() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => _BeatLibrary(
        onOpen: (b) {
          Navigator.pop(c);
          _loadBeat(b);
        },
      ),
    );
  }

  Future<void> _export() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => _ExportSheet(beat: beat),
    );
  }

  // ---------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(beat.name, style: tt.titleLarge, overflow: TextOverflow.ellipsis),
                  Text(
                    '${beat.bpm.round()} BPM · ${noteNames[beat.keyRoot]} ${beat.minor ? 'thứ' : 'trưởng'} · ${beat.bassSound.label}',
                    style: tt.bodySmall?.copyWith(color: s.textMuted),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: _togglePlay,
              icon: Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
              label: Text(playing ? 'Dừng' : 'Phát'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined, size: 18), label: const Text('Lưu')),
            ListenableBuilder(
              listenable: BeatStore.instance,
              builder: (context, _) => OutlinedButton.icon(
                onPressed: _openLibrary,
                icon: const Icon(Icons.library_music_outlined, size: 18),
                label: Text('Beat của tôi (${BeatStore.instance.beats.length})'),
              ),
            ),
            OutlinedButton.icon(onPressed: _export, icon: const Icon(Icons.ios_share_rounded, size: 18), label: const Text('Xuất')),
          ],
        ),
        const SizedBox(height: 14),
        Text('Mẫu theo thể loại', style: tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in _presets) ActionChip(label: Text(p.name), onPressed: () => _loadBeat(_fromPreset(p))),
            ActionChip(
              avatar: const Icon(Icons.clear, size: 16),
              label: const Text('Xóa'),
              onPressed: () {
                for (final t in tracks) {
                  beat.drums[t]!.fillRange(0, Beat.steps, 0);
                }
                beat.bass.fillRange(0, Beat.steps, -1);
                beat.name = 'Beat mới';
                _changed();
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('BPM: ${beat.bpm.round()}  ·  1 ô nhịp = ${(60 / beat.bpm * 4).toStringAsFixed(2)} s'),
        Slider(
          min: 60,
          max: 180,
          divisions: 120,
          value: beat.bpm,
          onChanged: (v) {
            beat.bpm = v.roundToDouble();
            _changed();
          },
        ),
        Text('Swing: ${(beat.swing * 100).round()}%  (≈ ${(50 + beat.swing * 25).round()}% theo cách tính của DAW)'),
        Slider(
          value: beat.swing,
          onChanged: (v) {
            beat.swing = v;
            _changed();
          },
        ),
        const SizedBox(height: 4),
        Text(
          'Chạm ô để bật/tắt. Nhấn giữ để đổi velocity (mạnh/nhẹ). Chạm tên kênh để tắt tiếng, giữ để nghe thử.',
          style: tt.bodySmall?.copyWith(color: s.textMuted),
        ),
        const SizedBox(height: 8),
        _stepNumbers(cs),
        for (final t in tracks) _row(t, cs),
        const SizedBox(height: 18),
        _bassSection(cs, tt),
        const SizedBox(height: 12),
        _mixer(tt),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Gợi ý: phách chính nằm ở bước 1, 5, 9, 13 (số đậm). Snare/clap ở bước 5 và 13 tạo backbeat; '
              'chỉ ở bước 9 tạo cảm giác half-time (trap). Bass nên “khóa” với kick: đặt nốt bass trùng hoặc ngay sau kick, '
              'và để kick nhỏ hơn một chút trong mixer nếu hai thứ dẫm lên nhau.',
              style: tt.bodySmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepNumbers(ColorScheme cs) => Row(
    children: [
      const SizedBox(width: 78),
      for (var i = 0; i < Beat.steps; i++)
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
  );

  Widget _cell({required bool on, required double strength, required int i, required bool muted, required ColorScheme cs, Color? color}) {
    final c = color ?? cs.primary;
    return Container(
      margin: EdgeInsets.only(left: i % 4 == 0 ? 3 : 1, right: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: on
            ? c.withValues(alpha: muted ? 0.25 : strength)
            : (i ~/ 4).isEven
            ? cs.onSurface.withValues(alpha: 0.10)
            : cs.onSurface.withValues(alpha: 0.06),
        border: i == step ? Border.all(color: cs.tertiary, width: 2) : null,
      ),
    );
  }

  Widget _trackLabel(String key, String label, ColorScheme cs, {VoidCallback? onLongPress}) {
    final isMuted = beat.muted.contains(key);
    return SizedBox(
      width: 78,
      child: InkWell(
        onTap: () {
          isMuted ? beat.muted.remove(key) : beat.muted.add(key);
          _changed();
        },
        onLongPress: onLongPress,
        child: Row(
          children: [
            Icon(isMuted ? Icons.volume_off : Icons.volume_up, size: 14, color: isMuted ? cs.error : cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(DrumSound t, ColorScheme cs) {
    final isMuted = beat.muted.contains(trackKey(t));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          _trackLabel(trackKey(t), t.label, cs, onLongPress: () => AudioService.instance.playOnce(drum(t))),
          for (var i = 0; i < Beat.steps; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => _toggle(t, i),
                onLongPress: () => _cycleVelocity(t, i),
                child: AspectRatio(
                  aspectRatio: 0.8,
                  child: _cell(on: beat.drums[t]![i] > 0, strength: beat.drums[t]![i] > 0.8 ? 1 : 0.5, i: i, muted: isMuted, cs: cs),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bassSection(ColorScheme cs, TextTheme tt) {
    final s = context.style;
    final isMuted = beat.muted.contains(bassTrack);
    // Những bước được “ngân” bởi nốt trước (hiển thị nhạt).
    final sustain = List.filled(Beat.steps, -1);
    for (var i = 0; i < Beat.steps; i++) {
      if (beat.bass[i] < 0) continue;
      final n = BeatEngine.bassLength(beat, i);
      for (var k = 1; k < n; k++) {
        sustain[i + k] = beat.bass[i];
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: s.secondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Bassline', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            _trackLabel(bassTrack, 'Bass', cs),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<int>(
              value: beat.keyRoot,
              underline: const SizedBox.shrink(),
              items: [for (var k = 0; k < 12; k++) DropdownMenuItem(value: k, child: Text('Giọng ${noteNames[k]}'))],
              onChanged: (v) {
                beat.keyRoot = v ?? 0;
                _changed();
              },
            ),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Thứ')),
                ButtonSegment(value: false, label: Text('Trưởng')),
              ],
              selected: {beat.minor},
              onSelectionChanged: (v) {
                beat.minor = v.first;
                _changed();
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final b in BassSound.values)
              ChoiceChip(
                label: Text(b.label),
                selected: beat.bassSound == b,
                onSelected: (_) {
                  beat.bassSound = b;
                  _changed();
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (var row = Beat.bassRows - 1; row >= 0; row--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: Row(
              children: [
                SizedBox(
                  width: 78,
                  child: Text(
                    midiName(beat.bassMidi(row)),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: row % 7 == 0 ? FontWeight.w800 : FontWeight.w500,
                      color: row % 7 == 0 ? s.secondary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
                for (var i = 0; i < Beat.steps; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _setBass(i, row),
                      child: SizedBox(
                        height: 20,
                        child: _cell(
                          on: beat.bass[i] == row || sustain[i] == row,
                          strength: beat.bass[i] == row ? 1 : 0.35,
                          i: i,
                          muted: isMuted,
                          cs: cs,
                          color: s.secondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Text(
          'Mỗi hàng là một nốt trong âm giai đã chọn (đậm = chủ âm). Nốt tự ngân tới nốt kế tiếp (tối đa 4 bước).',
          style: tt.bodySmall?.copyWith(color: s.textMuted),
        ),
      ],
    );
  }

  Widget _mixer(TextTheme tt) {
    final s = context.style;
    final channels = [for (final d in tracks) (trackKey(d), d.label), (bassTrack, 'Bass')];
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(Icons.tune_rounded, color: s.primary),
          title: const Text('Mixer', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Âm lượng từng kênh', style: tt.bodySmall?.copyWith(color: s.textMuted)),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            for (final (key, label) in channels)
              Row(
                children: [
                  SizedBox(width: 70, child: Text(label, style: const TextStyle(fontSize: 13))),
                  Expanded(
                    child: Slider(
                      value: beat.vol(key),
                      onChanged: (v) {
                        beat.volume[key] = v;
                        _changed();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${gainToDb(beat.vol(key) / 0.8).clamp(-60, 12).toStringAsFixed(0)} dB',
                      textAlign: TextAlign.right,
                      style: tt.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _BeatLibrary extends StatelessWidget {
  final ValueChanged<Beat> onOpen;
  const _BeatLibrary({required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return ListenableBuilder(
      listenable: BeatStore.instance,
      builder: (context, _) {
        final beats = BeatStore.instance.beats;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Beat của tôi', style: tt.titleLarge),
              ),
              if (beats.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Text(
                    'Chưa có beat nào. Bấm “Lưu” để cất beat bạn đang làm vào đây.',
                    style: tt.bodyMedium?.copyWith(color: s.textMuted),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      for (final b in beats)
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: s.primary.withValues(alpha: 0.15),
                            child: Icon(Icons.music_note_rounded, color: s.primary),
                          ),
                          title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${b.bpm.round()} BPM · ${noteNames[b.keyRoot]} ${b.minor ? 'thứ' : 'trưởng'} · '
                            '${b.savedAt.day}/${b.savedAt.month}/${b.savedAt.year}',
                          ),
                          onTap: () => onOpen(b),
                          trailing: IconButton(
                            tooltip: 'Xóa ${b.name}',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: Text('Xóa “${b.name}”?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
                                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Xóa')),
                                  ],
                                ),
                              );
                              if (ok == true) await BeatStore.instance.delete(b.name);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ExportSheet extends StatefulWidget {
  final Beat beat;
  const _ExportSheet({required this.beat});

  @override
  State<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<_ExportSheet> {
  int bars = 4;
  bool busy = false;

  Future<void> _do(bool midi) async {
    setState(() => busy = true);
    final b = widget.beat;
    final bytes = midi ? BeatEngine.exportMidi(b, bars: bars) : BeatEngine.exportWav(b, bars: bars);
    final name = BeatEngine.fileName(b, midi ? 'mid' : 'wav');
    final ok = await FileShare.share(bytes, name, midi ? 'audio/midi' : 'audio/wav', text: '${b.name} · ${b.bpm.round()} BPM');
    if (!mounted) return;
    setState(() => busy = false);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? 'Đã xuất $name' : 'Không xuất được file trên thiết bị này')));
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    final sec = 60 / widget.beat.bpm * 4 * bars;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Xuất beat', style: tt.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Độ dài: $bars ô nhịp ≈ ${sec.toStringAsFixed(1)} giây — lặp liền mạch.',
              style: tt.bodySmall?.copyWith(color: s.textMuted),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 1, label: Text('1 ô nhịp')),
                  ButtonSegment(value: 4, label: Text('4 ô nhịp')),
                  ButtonSegment(value: 8, label: Text('8 ô nhịp')),
                ],
                selected: {bars},
                onSelectionChanged: (v) => setState(() => bars = v.first),
              ),
            ),
            const SizedBox(height: 16),
            _option(
              icon: Icons.graphic_eq_rounded,
              title: 'WAV – file âm thanh',
              subtitle: '44.1 kHz/16-bit. Nghe ngay, gửi bạn bè, kéo vào DAW làm loop.',
              onTap: busy ? null : () => _do(false),
            ),
            const SizedBox(height: 10),
            _option(
              icon: Icons.piano_rounded,
              title: 'MIDI – nốt nhạc cho DAW',
              subtitle: 'Track trống (General MIDI, kênh 10) + track bass. Mở trong FL Studio, Ableton, Logic… để thay tiếng.',
              onTap: busy ? null : () => _do(true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option({required IconData icon, required String title, required String subtitle, VoidCallback? onTap}) {
    final s = context.style;
    return Material(
      color: Color.alphaBlend(s.card, s.cardHigh),
      borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: s.primary, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: s.textMuted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: s.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
