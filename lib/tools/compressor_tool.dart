import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';
import '../l10n/lang.dart';

/// Thông số compressor dùng chung cho cả 2 tab.
class CompParams {
  double threshold = -20;
  double ratio = 4;
  double knee = 0;
  double makeup = 0;
  double attackMs = 10;
  double releaseMs = 100;

  /// Đường cong tĩnh (gain computer) — trả về mức output (dB) chưa có makeup.
  double staticOut(double x) {
    final t = threshold, r = ratio, w = knee;
    if (w > 0 && 2 * (x - t).abs() <= w) {
      final d = x - t + w / 2;
      return x + (1 / r - 1) * d * d / (2 * w);
    }
    if (x <= t) return x;
    return t + (x - t) / r;
  }

  /// Xử lý một chuỗi mức (dB) theo thời gian, trả về gain reduction (dB, ≥ 0).
  List<double> grCurve(List<double> levelsDb, double sr) {
    final aC = math.exp(-1 / (attackMs / 1000 * sr));
    final rC = math.exp(-1 / (releaseMs / 1000 * sr));
    var g = 0.0;
    final out = List<double>.filled(levelsDb.length, 0);
    for (var i = 0; i < levelsDb.length; i++) {
      final x = levelsDb[i];
      final target = x - staticOut(x);
      g = target > g ? aC * g + (1 - aC) * target : rC * g + (1 - rC) * target;
      out[i] = g;
    }
    return out;
  }

  Float32List processAudio(Float32List input) {
    final out = Float32List(input.length);
    final aC = math.exp(-1 / (attackMs / 1000 * kSampleRate));
    final rC = math.exp(-1 / (releaseMs / 1000 * kSampleRate));
    var g = 0.0;
    final mk = dbToGain(makeup);
    for (var i = 0; i < input.length; i++) {
      final x = gainToDb(input[i].abs() + 1e-9);
      final target = x - staticOut(x);
      g = target > g ? aC * g + (1 - aC) * target : rC * g + (1 - rC) * target;
      out[i] = (input[i] * dbToGain(-g) * mk).clamp(-1.0, 1.0);
    }
    return out;
  }
}

class CompressorTool extends StatefulWidget {
  const CompressorTool({super.key});

  @override
  State<CompressorTool> createState() => _CompressorToolState();
}

class _CompressorToolState extends State<CompressorTool> {
  final p = CompParams();
  double input = -8;
  Float32List? _loop;

  Float32List get loop => _loop ??= () {
    const bpm = 100.0;
    final step = 60 / bpm / 4 * kSampleRate;
    final buf = Float32List((step * 16).round());
    for (var i = 0; i < 16; i++) {
      final pos = (i * step).round();
      if (i == 0 || i == 7 || i == 10) mixInto(buf, drum(DrumSound.kick), pos, 0.9);
      if (i == 4 || i == 12) mixInto(buf, drum(DrumSound.snare), pos, 0.9);
      if (i.isEven) mixInto(buf, drum(DrumSound.closedHat), pos, i % 4 == 0 ? 0.35 : 0.15);
      if (i == 15) mixInto(buf, drum(DrumSound.snare), pos, 0.2); // ghost
    }
    normalize(buf, peakDb: -1);
    return buf;
  }();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final out = p.staticOut(input) + p.makeup;
    final gr = input - p.staticOut(input);
    Widget slider(String label, double v, double min, double max, ValueChanged<double> on, {String unit = 'dB', int dec = 1}) => Row(
      children: [
        SizedBox(width: 120, child: Text('$label: ${v.toStringAsFixed(dec)}$unit', style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(min: min, max: max, value: v.clamp(min, max), onChanged: (x) => setState(() => on(x))),
        ),
      ],
    );
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: tr('Đường cong (tĩnh)')),
              Tab(text: tr('Thời gian & Nghe')),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
                              child: CustomPaint(painter: _TransferPainter(p, input, cs)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _GrMeter(gr: gr, cs: cs),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Input ${input.toStringAsFixed(1)} dB → Output ${out.toStringAsFixed(1)} dB', style: tt.titleMedium),
                            Text('Gain reduction: ${gr.toStringAsFixed(1)} dB · Makeup: +${p.makeup.toStringAsFixed(1)} dB'),
                            if (input > p.threshold && p.knee == 0)
                              Text(
                                tr('Tính: {0} + ({1} − ({2})) / {3} = {4} dB', [
                                  p.threshold.toStringAsFixed(0),
                                  input.toStringAsFixed(1),
                                  p.threshold.toStringAsFixed(0),
                                  p.ratio.toStringAsFixed(1),
                                  p.staticOut(input).toStringAsFixed(1),
                                ]),
                                style: tt.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                    slider('Input', input, -60, 0, (v) => input = v),
                    slider('Threshold', p.threshold, -60, 0, (v) => p.threshold = v),
                    slider('Ratio', p.ratio, 1, 20, (v) => p.ratio = v, unit: ':1'),
                    slider('Knee', p.knee, 0, 24, (v) => p.knee = v),
                    slider('Makeup', p.makeup, 0, 24, (v) => p.makeup = v),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(tr('Mô phỏng 4 tiếng trống. Xám: input · Màu: output · Đỏ phía trên: gain reduction.'), style: tt.bodySmall),
                    const SizedBox(height: 8),
                    AspectRatio(
                      aspectRatio: 1.8,
                      child: Container(
                        decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
                        child: CustomPaint(painter: _TimePainter(p, cs)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    slider('Attack', p.attackMs, 0.1, 100, (v) => p.attackMs = v, unit: ' ms'),
                    slider('Release', p.releaseMs, 10, 1000, (v) => p.releaseMs = v, unit: ' ms', dec: 0),
                    slider('Threshold', p.threshold, -60, 0, (v) => p.threshold = v),
                    slider('Ratio', p.ratio, 1, 20, (v) => p.ratio = v, unit: ':1'),
                    slider('Makeup', p.makeup, 0, 24, (v) => p.makeup = v),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => AudioService.instance.playOnce(loop),
                            icon: const Icon(Icons.play_arrow),
                            label: Text(tr('Trống gốc')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => AudioService.instance.playOnce(p.processAudio(loop)),
                            icon: const Icon(Icons.compress),
                            label: Text(tr('Qua compressor')),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          label: Text(tr('Punch (attack chậm)')),
                          onPressed: () => setState(() {
                            p.threshold = -24;
                            p.ratio = 4;
                            p.attackMs = 30;
                            p.releaseMs = 80;
                            p.makeup = 6;
                          }),
                        ),
                        ActionChip(
                          label: Text(tr('Bóp đỉnh (attack nhanh)')),
                          onPressed: () => setState(() {
                            p.threshold = -24;
                            p.ratio = 8;
                            p.attackMs = 0.3;
                            p.releaseMs = 120;
                            p.makeup = 8;
                          }),
                        ),
                        ActionChip(
                          label: Text(tr('Pumping (release dài)')),
                          onPressed: () => setState(() {
                            p.threshold = -30;
                            p.ratio = 10;
                            p.attackMs = 1;
                            p.releaseMs = 400;
                            p.makeup = 10;
                          }),
                        ),
                        ActionChip(
                          label: Text(tr('Glue nhẹ')),
                          onPressed: () => setState(() {
                            p.threshold = -12;
                            p.ratio = 2;
                            p.attackMs = 30;
                            p.releaseMs = 150;
                            p.makeup = 2;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'Quan sát: attack nhanh “cắt” đỉnh đầu của mỗi tiếng trống; attack chậm để đỉnh lọt qua (punch). Release dài khiến gain reduction chưa kịp hồi phục trước tiếng tiếp theo → “pumping”.',
                      ),
                      style: tt.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GrMeter extends StatelessWidget {
  final double gr;
  final ColorScheme cs;
  const _GrMeter({required this.gr, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('GR', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Container(
          width: 22,
          height: 200,
          decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(4)),
          alignment: Alignment.topCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 22,
            height: (gr.clamp(0, 30) / 30) * 200,
            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(height: 4),
        Text('-${gr.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _TransferPainter extends CustomPainter {
  final CompParams p;
  final double input;
  final ColorScheme cs;
  _TransferPainter(this.p, this.input, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    const lo = -60.0, hi = 0.0;
    Offset pt(double x, double y) => Offset((x - lo) / (hi - lo) * size.width, size.height * (1 - (y - lo) / (hi - lo)));
    final grid = Paint()
      ..color = cs.outlineVariant.withValues(alpha: 0.4)
      ..strokeWidth = 0.5;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var d = -60.0; d <= 0; d += 10) {
      canvas.drawLine(pt(d, lo), pt(d, hi), grid);
      canvas.drawLine(pt(lo, d), pt(hi, d), grid);
      tp.text = TextSpan(
        text: '${d.round()}',
        style: TextStyle(fontSize: 8, color: cs.onSurfaceVariant),
      );
      tp.layout();
      tp.paint(canvas, pt(d, lo) + const Offset(2, -11));
    }
    // 1:1
    canvas.drawLine(
      pt(lo, lo),
      pt(hi, hi),
      Paint()
        ..color = cs.outline
        ..strokeWidth = 1,
    );
    // threshold
    canvas.drawLine(
      pt(p.threshold, lo),
      pt(p.threshold, hi),
      Paint()
        ..color = Colors.amber.withValues(alpha: 0.6)
        ..strokeWidth = 1,
    );
    final path = Path();
    for (var i = 0; i <= 120; i++) {
      final x = lo + (hi - lo) * i / 120;
      final y = (p.staticOut(x) + p.makeup).clamp(lo - 10, hi + 30);
      final o = pt(x, y);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawPath(
      path,
      Paint()
        ..color = cs.primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    final o = pt(input, p.staticOut(input) + p.makeup);
    canvas.drawCircle(o, 6, Paint()..color = cs.tertiary);
    canvas.drawLine(
      pt(input, lo),
      o,
      Paint()
        ..color = cs.tertiary.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    canvas.restore();
    tp.text = TextSpan(
      text: 'Input →',
      style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
    );
    tp.layout();
    tp.paint(canvas, Offset(size.width - tp.width - 4, size.height - 24));
    tp.text = TextSpan(
      text: '↑ Output',
      style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
    );
    tp.layout();
    tp.paint(canvas, const Offset(24, 4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _TimePainter extends CustomPainter {
  final CompParams p;
  final ColorScheme cs;
  _TimePainter(this.p, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    // Tạo bao mức (dB) mô phỏng: 4 tiếng trống trong 2 giây, 1 điểm/ms.
    const n = 2000;
    const sr = 1000.0;
    final lv = List<double>.filled(n, -60);
    for (final (start, peak) in [(100, -2.0), (600, -6.0), (1100, -1.0), (1350, -10.0)]) {
      for (var i = start; i < n; i++) {
        final t = (i - start) / sr;
        final a = peak - t * 60; // giảm 60 dB/giây
        if (a > lv[i]) lv[i] = a;
      }
    }
    final gr = p.grCurve(lv, sr);
    const lo = -60.0, hi = 6.0;
    double y(double db) => size.height * (1 - (db - lo) / (hi - lo));
    double x(int i) => i / n * size.width;
    final thr = Paint()
      ..color = Colors.amber.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, y(p.threshold)), Offset(size.width, y(p.threshold)), thr);
    final pin = Path(), pout = Path(), pgr = Path();
    for (var i = 0; i < n; i += 2) {
      final a = Offset(x(i), y(lv[i]));
      final b = Offset(x(i), y((lv[i] - gr[i] + p.makeup).clamp(lo, hi)));
      final c = Offset(x(i), gr[i] / 30 * size.height * 0.5);
      if (i == 0) {
        pin.moveTo(a.dx, a.dy);
        pout.moveTo(b.dx, b.dy);
        pgr.moveTo(c.dx, c.dy);
      } else {
        pin.lineTo(a.dx, a.dy);
        pout.lineTo(b.dx, b.dy);
        pgr.lineTo(c.dx, c.dy);
      }
    }
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w
      ..style = PaintingStyle.stroke;
    canvas.drawPath(pin, stroke(cs.outline, 1.5));
    canvas.drawPath(pout, stroke(cs.primary, 2.2));
    canvas.drawPath(pgr, stroke(Colors.redAccent, 1.8));
    final tp = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: 'Threshold',
        style: TextStyle(fontSize: 9, color: Colors.amber.shade300),
      )
      ..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 4, y(p.threshold) - 12));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
