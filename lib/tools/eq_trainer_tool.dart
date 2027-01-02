import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';
import '../services/progress_service.dart';
import '../l10n/lang.dart';

String fmtHz(double f) =>
    f >= 1000 ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)}k' : f.toStringAsFixed(f < 100 && f % 1 != 0 ? 1 : 0);

class EqTrainerTool extends StatelessWidget {
  const EqTrainerTool({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: tr('Luyện tai')),
              Tab(text: tr('Đường cong EQ')),
            ],
          ),
          Expanded(child: TabBarView(children: [_EarTraining(), _CurveLab()])),
        ],
      ),
    );
  }
}

enum _Source { pink, drums, music }

Float32List _sourceAudio(_Source s) {
  switch (s) {
    case _Source.pink:
      final n = pinkNoise(2.5);
      fade(n, ms: 20);
      normalize(n, peakDb: -8);
      return n;
    case _Source.drums:
      const bpm = 110.0;
      final step = 60 / bpm / 4 * kSampleRate;
      final buf = Float32List((step * 32).round());
      for (var i = 0; i < 32; i++) {
        final p = (i * step).round();
        if (i % 8 == 0 || i % 16 == 10) mixInto(buf, drum(DrumSound.kick), p, 0.8);
        if (i % 8 == 4) mixInto(buf, drum(DrumSound.snare), p, 0.6);
        if (i % 2 == 0) mixInto(buf, drum(DrumSound.closedHat), p, i % 4 == 0 ? 0.4 : 0.25);
        if (i % 16 == 14) mixInto(buf, drum(DrumSound.openHat), p, 0.3);
      }
      normalize(buf, peakDb: -6);
      return buf;
    case _Source.music:
      const patch = SynthPatch(
        wave: Wave.saw,
        unison: 3,
        detuneCents: 12,
        cutoff: 12000,
        amp: Adsr(attack: 0.01, decay: 0.3, sustain: 0.7, release: 0.2),
      );
      final chords = [
        [57, 60, 64, 45, 33],
        [53, 57, 60, 41, 29],
        [48, 52, 55, 60, 36],
        [55, 59, 62, 43, 31],
      ];
      final out = <double>[];
      for (final c in chords) {
        out.addAll(renderNotes(c.map(midiToFreq).toList(), patch, hold: 0.6));
      }
      final f = Float32List.fromList(out);
      final hats = drum(DrumSound.closedHat);
      final step = (0.2 * kSampleRate).round();
      for (var p = 0; p + 10 < f.length; p += step) {
        mixInto(f, hats, p, 0.12);
      }
      normalize(f, peakDb: -8);
      return f;
  }
}

class _Difficulty {
  final String _name;
  String get name => tr(_name);
  final List<double> bands;
  final double gain;
  const _Difficulty(this._name, this.bands, this.gain);
}

const _levels = [
  _Difficulty('Dễ · 4 dải', [100, 400, 1600, 6400], 12),
  _Difficulty('Thường · 8 dải', [63, 125, 250, 500, 1000, 2000, 4000, 8000], 9),
  _Difficulty('Khó · 10 dải', [31.5, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000], 6),
];

class _EarTraining extends StatefulWidget {
  const _EarTraining();

  @override
  State<_EarTraining> createState() => _EarTrainingState();
}

class _EarTrainingState extends State<_EarTraining> with AutomaticKeepAliveClientMixin {
  final _rnd = math.Random();
  _Source source = _Source.pink;
  int level = 0;
  Float32List? _dry;
  int? target;
  bool cut = false;
  int? answered;
  int correct = 0, total = 0;

  @override
  bool get wantKeepAlive => true;

  _Difficulty get diff => _levels[level];

  Float32List get dry => _dry ??= _sourceAudio(source);

  void _newQuestion() {
    setState(() {
      target = _rnd.nextInt(diff.bands.length);
      answered = null;
    });
    _playEq();
  }

  void _playDry() => AudioService.instance.playOnce(dry);

  void _playEq() {
    if (target == null) return;
    final f = Float32List.fromList(dry);
    final g = cut ? -diff.gain : diff.gain;
    Biquad.peak(diff.bands[target!], g, q: 1.4).processBuffer(f);
    // Giảm nhẹ để không “to hơn = dễ đoán”.
    for (var i = 0; i < f.length; i++) {
      f[i] *= cut ? 1 : 0.7;
    }
    AudioService.instance.playOnce(f);
  }

  void _answer(int i) {
    if (target == null || answered != null) return;
    setState(() {
      answered = i;
      total++;
      if (i == target) correct++;
    });
    if (i == target) ProgressService.instance.addCapped('ear', Xp.earCorrect, 10);
    if (total >= 10) {
      ProgressService.instance.recordTool('eq_trainer_$level', (correct * 100 / total).round());
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final best = ProgressService.instance.toolBest('eq_trainer_$level');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr('Một dải tần đã bị {0} {1} dB. Nghe so sánh Gốc ↔ EQ rồi chọn dải đúng.', [cut ? tr('GIẢM') : tr('TĂNG'), diff.gain.round()]),
          style: tt.bodyMedium,
        ),
        const SizedBox(height: 12),
        SegmentedButton<int>(
          segments: [
            for (var i = 0; i < _levels.length; i++)
              ButtonSegment(
                value: i,
                label: Text(_levels[i].name, style: const TextStyle(fontSize: 12)),
              ),
          ],
          selected: {level},
          onSelectionChanged: (s) => setState(() {
            level = s.first;
            target = null;
            answered = null;
            correct = 0;
            total = 0;
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(tr('Nguồn: ')),
            DropdownButton<_Source>(
              value: source,
              items: [
                DropdownMenuItem(value: _Source.pink, child: Text('Pink noise')),
                DropdownMenuItem(value: _Source.drums, child: Text(tr('Vòng trống'))),
                DropdownMenuItem(value: _Source.music, child: Text(tr('Hợp âm synth'))),
              ],
              onChanged: (v) => setState(() {
                source = v!;
                _dry = null;
              }),
            ),
            Text(tr('Chế độ cắt')),
            Switch(value: cut, onChanged: (v) => setState(() => cut = v)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(onPressed: _playDry, icon: const Icon(Icons.graphic_eq), label: Text(tr('Gốc (Flat)'))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: target == null ? null : _playEq,
                icon: const Icon(Icons.equalizer),
                label: Text(tr('Có EQ')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _newQuestion,
          icon: const Icon(Icons.casino),
          label: Text(target == null ? tr('Bắt đầu') : tr('Câu tiếp theo')),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < diff.bands.length; i++)
              SizedBox(
                width: 74,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
                    backgroundColor: answered == null
                        ? cs.surfaceContainerHighest
                        : i == target
                        ? const Color(0xFF15803D)
                        : i == answered
                        ? cs.error
                        : cs.surfaceContainerHighest,
                    foregroundColor: answered != null && (i == target || i == answered) ? Colors.white : cs.onSurface,
                  ),
                  onPressed: target == null ? null : () => _answer(i),
                  child: Text('${fmtHz(diff.bands[i])}Hz', style: const TextStyle(fontSize: 12)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (answered != null)
          Card(
            color: answered == target ? Colors.green.withValues(alpha: 0.18) : cs.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                answered == target
                    ? tr('Chính xác! {0}Hz — {1}', [fmtHz(diff.bands[target!]), _describe(diff.bands[target!])])
                    : tr('Chưa đúng. Đáp án: {0}Hz — {1}. Nghe lại “Có EQ” để ghi nhớ.', [
                        fmtHz(diff.bands[target!]),
                        _describe(diff.bands[target!]),
                      ]),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          tr('Điểm phiên này: {0} / {1}{2}', [correct, total, total > 0 ? '  (${(correct * 100 / total).round()}%)' : '']),
          style: tt.titleMedium,
        ),
        Text(tr('Kỷ lục (sau ≥ 10 câu): {0}%', [best]), style: tt.bodySmall),
        const SizedBox(height: 16),
        Text(
          tr('Mẹo: tần số thấp nghe “ù, ầm”; 250–500 Hz “đục, hộp”; 1 kHz “mũi, điện thoại”; 2–4 kHz “chói, gần”; 8 kHz+ “xì, sáng”.'),
          style: tt.bodySmall,
        ),
      ],
    );
  }

  String _describe(double f) {
    if (f < 60) return 'sub, rung';
    if (f < 200) return tr('bass, ấm, ù');
    if (f < 600) return tr('đục, “hộp”');
    if (f < 1500) return tr('mũi, “điện thoại”');
    if (f < 5000) return tr('chói, rõ, gần');
    if (f < 10000) return tr('sáng, xì');
    return tr('air, lấp lánh');
  }
}

// ======================= Đường cong EQ ============================
enum _FType { bell, highPass, lowPass }

class _CurveLab extends StatefulWidget {
  const _CurveLab();

  @override
  State<_CurveLab> createState() => _CurveLabState();
}

class _CurveLabState extends State<_CurveLab> with AutomaticKeepAliveClientMixin {
  _FType type = _FType.bell;
  double logF = math.log(1000) / math.ln10;
  double gain = 6;
  double q = 1;
  Float32List? _noise;

  @override
  bool get wantKeepAlive => true;

  double get freq => math.pow(10, logF).toDouble();

  Biquad _filter() => switch (type) {
    _FType.bell => Biquad.peak(freq, gain, q: q),
    _FType.highPass => Biquad.highPass(freq, q: q),
    _FType.lowPass => Biquad.lowPass(freq, q: q),
  };

  Float32List get noise => _noise ??= () {
    final n = pinkNoise(2);
    fade(n, ms: 20);
    normalize(n, peakDb: -8);
    return n;
  }();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<_FType>(
          segments: const [
            ButtonSegment(value: _FType.bell, label: Text('Bell')),
            ButtonSegment(value: _FType.highPass, label: Text('High-pass')),
            ButtonSegment(value: _FType.lowPass, label: Text('Low-pass')),
          ],
          selected: {type},
          onSelectionChanged: (s) => setState(() => type = s.first),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1.7,
          child: Container(
            decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
            child: CustomPaint(painter: EqCurvePainter(_filter(), cs)),
          ),
        ),
        const SizedBox(height: 12),
        Text(tr('Tần số: {0} Hz', [fmtHz(freq)])),
        Slider(min: math.log(20) / math.ln10, max: math.log(20000) / math.ln10, value: logF, onChanged: (v) => setState(() => logF = v)),
        if (type == _FType.bell) ...[
          Text('Gain: ${gain.toStringAsFixed(1)} dB'),
          Slider(min: -18, max: 18, value: gain, onChanged: (v) => setState(() => gain = v)),
        ],
        Text(
          'Q: ${q.toStringAsFixed(2)}  ${type == _FType.bell ? '(≈ ${(2 / math.ln2 * _asinh(1 / (2 * q))).toStringAsFixed(2)} octave)' : '(resonance)'}',
        ),
        Slider(min: 0.3, max: 10, value: q, onChanged: (v) => setState(() => q = v)),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: () => AudioService.instance.playOnce(noise), child: Text(tr('Nghe gốc'))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  final f = Float32List.fromList(noise);
                  _filter().processBuffer(f);
                  AudioService.instance.playOnce(f);
                },
                child: Text(tr('Nghe qua EQ')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          tr(
            'Q cao = dải hẹp (cắt phẫu thuật). Q thấp = dải rộng (tô màu tự nhiên). Với HPF/LPF, Q > 0.707 tạo đỉnh cộng hưởng gần điểm cắt.',
          ),
          style: tt.bodySmall,
        ),
      ],
    );
  }

  double _asinh(double x) => math.log(x + math.sqrt(x * x + 1));
}

class EqCurvePainter extends CustomPainter {
  final Biquad filter;
  final ColorScheme cs;
  EqCurvePainter(this.filter, this.cs);

  static const minDb = -24.0, maxDb = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    double xOf(double f) => (math.log(f / 20) / math.log(1000)) * size.width;
    double yOf(double db) => size.height * (1 - (db - minDb) / (maxDb - minDb));
    final grid = Paint()
      ..color = cs.outlineVariant.withValues(alpha: 0.5)
      ..strokeWidth = 0.5;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (final f in [50.0, 100, 200, 500, 1000, 2000, 5000, 10000]) {
      final x = xOf(f.toDouble());
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      tp.text = TextSpan(
        text: fmtHz(f.toDouble()),
        style: TextStyle(fontSize: 9, color: cs.onSurfaceVariant),
      );
      tp.layout();
      tp.paint(canvas, Offset(x + 2, size.height - 12));
    }
    for (final db in [-18.0, -12, -6, 0, 6, 12, 18]) {
      final y = yOf(db.toDouble());
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid..color = db == 0 ? cs.outline : cs.outlineVariant.withValues(alpha: 0.5));
      tp.text = TextSpan(
        text: '${db.round()}',
        style: TextStyle(fontSize: 9, color: cs.onSurfaceVariant),
      );
      tp.layout();
      tp.paint(canvas, Offset(2, y - 11));
    }
    final path = Path();
    final fill = Path();
    for (var i = 0; i <= 200; i++) {
      final f = 20 * math.pow(1000, i / 200).toDouble();
      final db = filter.magnitudeDb(f).clamp(minDb, maxDb);
      final p = Offset(xOf(f), yOf(db));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
        fill.moveTo(p.dx, yOf(0));
        fill.lineTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
        fill.lineTo(p.dx, p.dy);
      }
    }
    fill.lineTo(size.width, yOf(0));
    fill.close();
    canvas.drawPath(fill, Paint()..color = cs.primary.withValues(alpha: 0.18));
    canvas.drawPath(
      path,
      Paint()
        ..color = cs.primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant EqCurvePainter old) => true;
}
