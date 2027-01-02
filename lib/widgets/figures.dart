import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../models/figure.dart';
import '../services/audio_service.dart';
import '../services/beat_engine.dart';
import '../services/dsp.dart';
import '../services/music_theory.dart';
import '../theme/app_style.dart';
import 'piano_keyboard.dart';
import '../l10n/lang.dart';

/// Khung hình minh hoạ: hình + chú thích + nút “Nghe” (nếu có âm thanh).
class FigureView extends StatelessWidget {
  final Figure figure;
  final String caption;
  const FigureView(this.figure, this.caption, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final sound = figureSound(figure);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14, top: 2),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: s.card,
        borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 16),
        border: Border.all(color: s.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigureBody(figure),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.insights_rounded, size: 16, color: s.primary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  caption,
                  style: tt.bodySmall?.copyWith(color: s.textMuted, height: 1.4, fontStyle: FontStyle.italic),
                ),
              ),
              if (sound != null) ...[
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: () => AudioService.instance.playOnce(sound()),
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  label: Text(tr('Nghe')),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- âm thanh

const _keysPatch = SynthPatch(
  wave: Wave.triangle,
  cutoff: 3500,
  amp: Adsr(attack: 0.005, decay: 0.35, sustain: 0.45, release: 0.25),
  unison: 2,
  detuneCents: 6,
);
const _leadPatch = SynthPatch(wave: Wave.square, cutoff: 2600, amp: Adsr(attack: 0.01, decay: 0.15, sustain: 0.6, release: 0.12));

Float32List _mix(int length, Iterable<(int, Float32List)> parts, {double gain = 0.8}) {
  final out = Float32List(length);
  for (final (at, d) in parts) {
    for (var i = 0; i < d.length && at + i < length; i++) {
      out[at + i] += d[i] * gain;
    }
  }
  return out;
}

/// Âm thanh minh hoạ cho hình (null = hình tĩnh).
Float32List Function()? figureSound(Figure f) {
  switch (f) {
    case AdsrFig(:final attack, :final decay, :final sustain, :final release):
      final hold = _adsrHold(f);
      return () => renderNotes(
        [midiToFreq(57), midiToFreq(64)],
        SynthPatch(
          wave: Wave.saw,
          cutoff: 3200,
          amp: Adsr(attack: attack, decay: decay, sustain: sustain, release: release),
          unison: 2,
          detuneCents: 8,
        ),
        hold: hold,
      );
    case KeysFig(:final notes, :final chord):
      if (notes.isEmpty) return null;
      if (chord) return () => renderNotes([for (final n in notes) midiToFreq(n)], _keysPatch, hold: 1.2);
      return () {
        const gap = 0.32;
        final parts = [
          for (var i = 0; i < notes.length; i++)
            ((i * gap * kSampleRate).round(), renderNotes([midiToFreq(notes[i])], _keysPatch, hold: 0.28)),
        ];
        return _mix(((notes.length * gap + 0.6) * kSampleRate).round(), parts, gain: 1);
      };
    case GridFig(:final rows, :final bpm, :final swing):
      if (rows.isEmpty || rows.any((r) => r.sound == null || r.steps.length != 16)) return null;
      return () {
        final b = Beat(name: 'fig', bpm: bpm, swing: swing);
        final p = b.pattern;
        for (final r in rows) {
          for (var i = 0; i < 16; i++) {
            p.drums[r.sound!]![i] = switch (r.steps[i]) {
              'x' => 1.0,
              'o' => 0.5,
              _ => 0.0,
            };
          }
        }
        return BeatEngine.render(b, bars: 2);
      };
    case RollFig(:final notes, :final steps, :final bpm):
      if (notes.isEmpty) return null;
      return () {
        final step = 60 / bpm / 4;
        final parts = [
          for (final (start, len, midi) in notes)
            ((start * step * kSampleRate).round(), renderNotes([midiToFreq(midi)], _leadPatch, hold: math.max(0.06, len * step * 0.9))),
        ];
        return _mix(((steps * step + 0.5) * kSampleRate).round(), parts, gain: 0.7);
      };
    default:
      return null;
  }
}

double _adsrHold(AdsrFig f) => math.max(0.35, (f.attack + f.decay + f.release) * 0.6).clamp(0.35, 1.6).toDouble();

// ---------------------------------------------------------------- bảng màu & tiện ích vẽ

class _Pal {
  final Color primary, secondary, tertiary, text, muted, grid, card;
  final bool dark;
  _Pal(StyleTokens s)
    : primary = s.primary,
      secondary = s.secondary,
      tertiary = s.tertiary,
      text = s.text,
      muted = s.textMuted,
      grid = s.text.withValues(alpha: 0.09),
      card = s.card,
      dark = s.brightness == Brightness.dark;

  List<Color> get cycle => [primary, secondary, tertiary, const Color(0xFF22C55E), const Color(0xFF06B6D4), const Color(0xFFF97316)];
  Color at(int i) => cycle[i % cycle.length];
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF22C55E);
  static const amber = Color(0xFFF59E0B);
}

void _text(
  Canvas c,
  String s,
  Offset at, {
  required Color color,
  double size = 10.5,
  FontWeight weight = FontWeight.w600,
  Alignment align = Alignment.center,
  double maxWidth = 300,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(color: color, fontSize: size, fontWeight: weight, height: 1.15),
    ),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
    maxLines: 2,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  tp.paint(c, Offset(at.dx - tp.width * (align.x + 1) / 2, at.dy - tp.height * (align.y + 1) / 2));
}

double _textWidth(String s, double size) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w600),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return tp.width;
}

void _dash(Canvas c, Offset a, Offset b, Paint p, {double on = 5, double off = 4}) {
  final d = b - a;
  final len = d.distance;
  if (len == 0) return;
  final u = d / len;
  for (var t = 0.0; t < len; t += on + off) {
    c.drawLine(a + u * t, a + u * math.min(t + on, len), p);
  }
}

Paint _stroke(Color c, [double w = 2]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _fill(Color c) => Paint()..color = c;

double _logX(double f, double w) => (math.log(f / 20) / math.log(1000)) * w;

String _hz(double f) => f >= 1000 ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)}k' : f.round().toString();

class _Painter extends CustomPainter {
  final void Function(Canvas, Size) fn;
  _Painter(this.fn);
  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size);
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

Widget _canvas(double height, void Function(Canvas, Size) fn) => SizedBox(
  height: height,
  width: double.infinity,
  child: CustomPaint(painter: _Painter(fn)),
);

// ---------------------------------------------------------------- các hình

/// Nội dung hình (không có khung).
class FigureBody extends StatelessWidget {
  final Figure figure;
  const FigureBody(this.figure, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = _Pal(context.style);
    return switch (figure) {
      WaveFig f => _waves(context, p, f),
      SinesFig f => _sines(p, f),
      SampleFig f => _sample(p, f),
      ClipFig f => _clip(p, f),
      SpectrumFig f => _spectrum(p, f),
      EqFig f => _eq(p, f),
      CompFig f => _comp(p, f),
      DynFig f => _dyn(p, f),
      AdsrFig f => _adsr(p, f),
      KeysFig f => _keys(context, p, f),
      GridFig f => _grid(p, f),
      RollFig f => _roll(p, f),
      FlowFig f => _flow(context, p, f),
      BusFig f => _bus(p, f),
      MeterFig f => _meter(p, f),
      PanFig f => _pan(p, f),
      EchoFig f => _echo(p, f),
      EnergyFig f => _energy(p, f),
      DuckFig f => _duck(p, f),
      HarmonicsFig f => _harmonics(p, f),
      AutoFig f => _auto(p, f),
      ShaperFig f => _shaper(p, f),
      RoomFig() => _room(p),
      LoudnessCurveFig() => _loudness(p),
    };
  }

  // --- Dạng sóng: lưới ô, bấm để nghe.
  Widget _waves(BuildContext context, _Pal p, WaveFig f) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth > 520 ? 4 : 2;
        final w = (c.maxWidth - (cols - 1) * 8) / cols;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < f.waves.length; i++)
              SizedBox(
                width: w,
                child: Material(
                  color: p.at(i).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => AudioService.instance.playOnce(
                      renderNotes(
                        [220],
                        SynthPatch(wave: f.waves[i], cutoff: 16000, amp: const Adsr(attack: 0.01, decay: 0.1, sustain: 0.8, release: 0.1)),
                        hold: 0.6,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                      child: Column(
                        children: [
                          _canvas(54, (cv, sz) {
                            final mid = sz.height / 2;
                            cv.drawLine(Offset(0, mid), Offset(sz.width, mid), _stroke(p.grid, 1));
                            final path = Path();
                            for (var x = 0; x <= sz.width; x++) {
                              final ph = (x / sz.width * 2) % 1.0;
                              final y = mid - oscillator(f.waves[i], ph, 0) * (mid - 4);
                              x == 0 ? path.moveTo(0, y) : path.lineTo(x.toDouble(), y);
                            }
                            cv.drawPath(path, _stroke(p.at(i), 2.4));
                          }),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_circle_fill_rounded, size: 16, color: p.at(i)),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  f.waves[i].label,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // --- Sóng sine chồng/xếp làn.
  Widget _sines(_Pal p, SinesFig f) {
    double y(SineLine l, double x) => l.$3 * math.sin(2 * math.pi * (l.$2 * x + l.$4));
    final lanes = f.stacked ? f.lines.length + (f.sum ? 1 : 0) : 1;
    const laneH = 58.0;
    return _canvas(lanes * laneH + (f.stacked ? 0 : 20), (c, s) {
      const left = 70.0;
      final w = s.width - left;
      void lane(int idx, String label, Color col, double Function(double) fn, {bool bold = false}) {
        final top = idx * laneH;
        final mid = top + laneH / 2;
        c.drawLine(Offset(left, mid), Offset(s.width, mid), _stroke(p.grid, 1));
        _text(c, label, Offset(0, mid), color: col, align: Alignment.centerLeft, maxWidth: left - 6);
        final path = Path();
        for (var x = 0; x <= w; x++) {
          final v = fn(x / w);
          final py = mid - v * (laneH / 2 - 5);
          x == 0 ? path.moveTo(left, py) : path.lineTo(left + x, py);
        }
        c.drawPath(path, _stroke(col, bold ? 2.8 : 2.2));
      }

      if (f.stacked) {
        for (var i = 0; i < f.lines.length; i++) {
          lane(i, f.lines[i].$1, p.at(i), (x) => y(f.lines[i], x));
        }
        if (f.sum) {
          final n = math.max(1, f.lines.length);
          lane(f.lines.length, tr('Tổng'), p.text, (x) => f.lines.fold(0.0, (a, l) => a + y(l, x)) / n * 1.0, bold: true);
        }
      } else {
        final mid = laneH / 2 + 10;
        c.drawLine(Offset(0, mid), Offset(s.width, mid), _stroke(p.grid, 1));
        for (var i = 0; i < f.lines.length; i++) {
          final path = Path();
          for (var x = 0; x <= s.width; x++) {
            final py = mid - y(f.lines[i], x / s.width) * (laneH / 2 + 4);
            x == 0 ? path.moveTo(0, py) : path.lineTo(x.toDouble(), py);
          }
          c.drawPath(path, _stroke(p.at(i), 2.2));
          _text(c, f.lines[i].$1, Offset(4 + i * (s.width / f.lines.length), 4), color: p.at(i), align: Alignment.topLeft);
        }
      }
    });
  }

  // --- Lấy mẫu số.
  Widget _sample(_Pal p, SampleFig f) => _canvas(150, (c, s) {
    final mid = s.height / 2 - 6;
    final amp = mid - 10;
    double fn(double x) => math.sin(2 * math.pi * x * 1.0) * 0.85 + math.sin(2 * math.pi * x * 3) * 0.12;
    // lưới mức lượng tử
    for (var l = 0; l <= f.levels; l++) {
      final yy = mid - amp + 2 * amp * l / f.levels;
      c.drawLine(Offset(0, yy), Offset(s.width, yy), _stroke(p.grid, 1));
    }
    final smooth = Path();
    for (var x = 0; x <= s.width; x++) {
      final yy = mid - fn(x / s.width) * amp;
      x == 0 ? smooth.moveTo(0, yy) : smooth.lineTo(x.toDouble(), yy);
    }
    c.drawPath(smooth, _stroke(p.muted.withValues(alpha: 0.6), 2));
    final stair = Path();
    final dx = s.width / f.samples;
    for (var i = 0; i < f.samples; i++) {
      final x = i * dx;
      final v = fn(i / f.samples);
      final q = (((v + 1) / 2) * f.levels).round() / f.levels * 2 - 1;
      final yy = mid - q * amp;
      i == 0 ? stair.moveTo(x, yy) : stair.lineTo(x, yy);
      stair.lineTo(x + dx, yy);
      c.drawLine(Offset(x, mid), Offset(x, yy), _stroke(p.secondary.withValues(alpha: 0.5), 1.2));
      c.drawCircle(Offset(x, yy), 3.2, _fill(p.secondary));
    }
    c.drawPath(stair, _stroke(p.primary, 2.2));
    _text(c, tr('Sóng gốc (analog)'), Offset(4, s.height - 4), color: p.muted, align: Alignment.bottomLeft);
    _text(c, tr('Mẫu số (sample rate × bit depth)'), Offset(s.width - 4, s.height - 4), color: p.primary, align: Alignment.bottomRight);
  });

  // --- Clipping.
  Widget _clip(_Pal p, ClipFig f) => _canvas(150, (c, s) {
    final mid = s.height / 2;
    final ceil = mid * 0.55;
    final red = _stroke(_Pal.red, 1.4);
    _dash(c, Offset(0, mid - ceil), Offset(s.width, mid - ceil), red);
    _dash(c, Offset(0, mid + ceil), Offset(s.width, mid + ceil), red);
    _text(c, '0 dBFS', Offset(s.width - 2, mid - ceil - 3), color: _Pal.red, align: Alignment.bottomRight);
    final orig = Path();
    final clipped = Path();
    for (var x = 0; x <= s.width; x++) {
      final v = math.sin(2 * math.pi * x / s.width * 2) * f.drive * ceil;
      final yo = mid - v;
      final yc = mid - v.clamp(-ceil, ceil);
      x == 0 ? orig.moveTo(0, yo) : orig.lineTo(x.toDouble(), yo);
      x == 0 ? clipped.moveTo(0, yc) : clipped.lineTo(x.toDouble(), yc);
      if (v.abs() > ceil && x % 3 == 0) {
        c.drawLine(Offset(x.toDouble(), yc), Offset(x.toDouble(), yo), _stroke(_Pal.red.withValues(alpha: 0.35), 1.5));
      }
    }
    c.drawPath(orig, _stroke(p.muted.withValues(alpha: 0.5), 1.6));
    c.drawPath(clipped, _stroke(p.primary, 2.6));
    _text(c, tr('Phần bị “cắt cụt” → méo'), Offset(s.width * 0.125, mid - ceil - 18), color: _Pal.red, align: Alignment.center);
  });

  // --- Phổ tần.
  Widget _spectrum(_Pal p, SpectrumFig f) {
    const bandsDef = [
      ('Sub', 20.0, 60.0),
      ('Bass', 60.0, 250.0),
      ('Low-mid', 250.0, 500.0),
      ('Mid', 500.0, 2000.0),
      ('High-mid', 2000.0, 4000.0),
      ('Presence', 4000.0, 6000.0),
      ('Air', 6000.0, 20000.0),
    ];
    const rowH = 22.0;
    final top = f.bands ? 22.0 : 4.0;
    return _canvas(top + f.ranges.length * rowH + 24, (c, s) {
      final w = s.width;
      final bottom = s.height - 18;
      if (f.bands) {
        for (var i = 0; i < bandsDef.length; i++) {
          final (n, lo, hi) = bandsDef[i];
          final x0 = _logX(lo, w), x1 = _logX(hi, w);
          c.drawRect(Rect.fromLTRB(x0, 0, x1, bottom), _fill(p.at(i).withValues(alpha: i.isEven ? 0.07 : 0.13)));
          if (x1 - x0 > _textWidth(n, 9.5) + 2) _text(c, n, Offset((x0 + x1) / 2, 10), color: p.muted, size: 9.5);
        }
      }
      for (final t in [20.0, 50.0, 100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0, 20000.0]) {
        final x = _logX(t, w);
        c.drawLine(Offset(x, top - 2), Offset(x, bottom), _stroke(p.grid, 1));
        _text(c, _hz(t), Offset(x.clamp(8, w - 10), bottom + 9), color: p.muted, size: 9.5, align: Alignment.center);
      }
      for (var i = 0; i < f.ranges.length; i++) {
        final (label, lo, hi) = f.ranges[i];
        final x0 = _logX(lo.clamp(20, 20000), w), x1 = _logX(hi.clamp(20, 20000), w);
        final yy = top + i * rowH + 2;
        final r = RRect.fromRectAndRadius(Rect.fromLTRB(x0, yy, math.max(x1, x0 + 6), yy + rowH - 5), const Radius.circular(6));
        c.drawRRect(r, _fill(p.at(i).withValues(alpha: 0.85)));
        final tw = _textWidth(label, 10.5);
        if (x1 - x0 > tw + 8) {
          _text(c, label, Offset((x0 + x1) / 2, yy + (rowH - 5) / 2), color: Colors.white);
        } else if (x1 + tw + 6 < w) {
          _text(c, label, Offset(x1 + 4, yy + (rowH - 5) / 2), color: p.at(i), align: Alignment.centerLeft);
        } else {
          _text(c, label, Offset(x0 - 4, yy + (rowH - 5) / 2), color: p.at(i), align: Alignment.centerRight);
        }
      }
    });
  }

  // --- EQ.
  static double eqDb(EqBand b, double f) {
    const sr = 48000.0;
    final w0 = 2 * math.pi * b.freq / sr;
    final cs = math.cos(w0), sn = math.sin(w0);
    final alpha = sn / (2 * b.q);
    final a = math.pow(10, b.gain / 40).toDouble();
    final sa = math.sqrt(a);
    late double b0, b1, b2, a0, a1, a2;
    switch (b.type) {
      case EqType.bell:
        (b0, b1, b2, a0, a1, a2) = (1 + alpha * a, -2 * cs, 1 - alpha * a, 1 + alpha / a, -2 * cs, 1 - alpha / a);
      case EqType.lowShelf:
        b0 = a * ((a + 1) - (a - 1) * cs + 2 * sa * alpha);
        b1 = 2 * a * ((a - 1) - (a + 1) * cs);
        b2 = a * ((a + 1) - (a - 1) * cs - 2 * sa * alpha);
        a0 = (a + 1) + (a - 1) * cs + 2 * sa * alpha;
        a1 = -2 * ((a - 1) + (a + 1) * cs);
        a2 = (a + 1) + (a - 1) * cs - 2 * sa * alpha;
      case EqType.highShelf:
        b0 = a * ((a + 1) + (a - 1) * cs + 2 * sa * alpha);
        b1 = -2 * a * ((a - 1) + (a + 1) * cs);
        b2 = a * ((a + 1) + (a - 1) * cs - 2 * sa * alpha);
        a0 = (a + 1) - (a - 1) * cs + 2 * sa * alpha;
        a1 = 2 * ((a - 1) - (a + 1) * cs);
        a2 = (a + 1) - (a - 1) * cs - 2 * sa * alpha;
      case EqType.highPass:
        (b0, b1, b2, a0, a1, a2) = ((1 + cs) / 2, -(1 + cs), (1 + cs) / 2, 1 + alpha, -2 * cs, 1 - alpha);
      case EqType.lowPass:
        (b0, b1, b2, a0, a1, a2) = ((1 - cs) / 2, 1 - cs, (1 - cs) / 2, 1 + alpha, -2 * cs, 1 - alpha);
      case EqType.notch:
        (b0, b1, b2, a0, a1, a2) = (1, -2 * cs, 1, 1 + alpha, -2 * cs, 1 - alpha);
    }
    final w = 2 * math.pi * f / sr;
    final nr = b0 + b1 * math.cos(w) + b2 * math.cos(2 * w), ni = -(b1 * math.sin(w) + b2 * math.sin(2 * w));
    final dr = a0 + a1 * math.cos(w) + a2 * math.cos(2 * w), di = -(a1 * math.sin(w) + a2 * math.sin(2 * w));
    final mag = math.sqrt(nr * nr + ni * ni) / math.sqrt(dr * dr + di * di);
    return mag <= 1e-9 ? -120 : 20 * math.log(mag) / math.ln10;
  }

  Widget _eq(_Pal p, EqFig f) => _canvas(170, (c, s) {
    const left = 28.0;
    final w = s.width - left, h = s.height - 16;
    double yOf(double db) => h / 2 - db.clamp(-f.range - 4, f.range + 4) / f.range * (h / 2 - 8);
    for (final db in [-f.range, -f.range / 2, 0.0, f.range / 2, f.range]) {
      c.drawLine(Offset(left, yOf(db)), Offset(s.width, yOf(db)), _stroke(db == 0 ? p.muted.withValues(alpha: 0.35) : p.grid, 1));
      _text(c, '${db > 0 ? '+' : ''}${db.round()}', Offset(left - 4, yOf(db)), color: p.muted, size: 9, align: Alignment.centerRight);
    }
    for (final t in [50.0, 100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0]) {
      final x = left + _logX(t, w);
      c.drawLine(Offset(x, 0), Offset(x, h), _stroke(p.grid, 1));
      _text(c, _hz(t), Offset(x, h + 8), color: p.muted, size: 9);
    }
    double total(double fr) => f.bands.fold(0.0, (a, b) => a + eqDb(b, fr));
    final path = Path(), area = Path()..moveTo(left, yOf(0));
    for (var x = 0; x <= w; x += 2) {
      final fr = 20 * math.pow(1000, x / w).toDouble();
      final yy = yOf(total(fr));
      x == 0 ? path.moveTo(left, yy) : path.lineTo(left + x, yy);
      area.lineTo(left + x, yy);
    }
    area
      ..lineTo(left + w, yOf(0))
      ..close();
    c.drawPath(area, _fill(p.primary.withValues(alpha: 0.16)));
    c.drawPath(path, _stroke(p.primary, 2.6));
    for (var i = 0; i < f.bands.length; i++) {
      final b = f.bands[i];
      final x = left + _logX(b.freq, w);
      final yy = yOf(total(b.freq));
      c.drawCircle(Offset(x, yy), 5, _fill(p.at(i + 1)));
      c.drawCircle(Offset(x, yy), 5, _stroke(p.card, 1.5));
      final label = b.label ?? _hz(b.freq);
      final above = yy > 26;
      _text(
        c,
        label,
        Offset(x.clamp(left + 24, s.width - 24), above ? yy - 9 : yy + 9),
        color: p.at(i + 1),
        align: above ? Alignment.bottomCenter : Alignment.topCenter,
      );
    }
  });

  // --- Compressor transfer.
  Widget _comp(_Pal p, CompFig f) => _canvas(200, (c, s) {
    const lo = -60.0;
    final side = math.min(s.height - 22, s.width * 0.62);
    final ox = 34.0, oy = 4.0;
    Offset pt(double inp, double out) => Offset(ox + (inp - lo) / -lo * side, oy + (1 - (out - lo) / -lo) * side);
    c.drawRect(Rect.fromLTWH(ox, oy, side, side), _stroke(p.grid, 1));
    for (final db in [-48.0, -36.0, -24.0, -12.0]) {
      c.drawLine(pt(db, lo), pt(db, 0), _stroke(p.grid, 1));
      c.drawLine(pt(lo, db), pt(0, db), _stroke(p.grid, 1));
    }
    _text(c, '−60', pt(lo, lo) + const Offset(0, 8), color: p.muted, size: 9);
    _text(c, '0 dB', pt(0, lo) + const Offset(-6, 8), color: p.muted, size: 9);
    _text(c, tr('Vào →'), pt(-30, lo) + const Offset(0, 9), color: p.muted, size: 9.5);
    _text(c, tr('Ra'), pt(lo, -30) + const Offset(-16, 0), color: p.muted, size: 9.5);
    _dash(c, pt(lo, lo), pt(0, 0), _stroke(p.muted.withValues(alpha: 0.6), 1.4));
    double out(double i) {
      final t = f.threshold, k = f.knee;
      if (k > 0 && (i - t).abs() <= k / 2) {
        final x = i - t + k / 2;
        return i + (1 / f.ratio - 1) * x * x / (2 * k);
      }
      return i < t ? i : t + (i - t) / f.ratio;
    }

    final area = Path()..moveTo(pt(f.threshold, f.threshold).dx, pt(f.threshold, f.threshold).dy);
    final curve = Path()..moveTo(pt(lo, lo).dx, pt(lo, lo).dy);
    for (var i = lo; i <= 0.001; i += 0.5) {
      final o = pt(i, out(i));
      curve.lineTo(o.dx, o.dy);
      if (i >= f.threshold) area.lineTo(o.dx, o.dy);
    }
    area
      ..lineTo(pt(0, 0).dx, pt(0, 0).dy)
      ..close();
    c.drawPath(area, _fill(p.tertiary.withValues(alpha: 0.22)));
    c.drawPath(curve, _stroke(p.primary, 2.8));
    _dash(c, pt(f.threshold, lo), pt(f.threshold, 0), _stroke(p.secondary, 1.4));
    final tx = ox + side + 12;
    _text(c, tr('Ngưỡng {0} dB', [f.threshold.round()]), Offset(tx, oy + 6), color: p.secondary, align: Alignment.topLeft);
    _text(
      c,
      f.ratio >= 20 ? tr('Tỉ lệ ∞:1 (limiter)') : tr('Tỉ lệ {0}:1', [f.ratio % 1 == 0 ? f.ratio.round() : f.ratio]),
      Offset(tx, oy + 26),
      color: p.primary,
      align: Alignment.topLeft,
    );
    _text(
      c,
      tr('Vùng bị nén\n(gain reduction)'),
      Offset(tx, oy + 48),
      color: p.tertiary,
      align: Alignment.topLeft,
      maxWidth: s.width - tx - 2,
    );
    _text(
      c,
      tr('Nét đứt: 1:1 (không nén)'),
      Offset(tx, oy + 86),
      color: p.muted,
      align: Alignment.topLeft,
      maxWidth: s.width - tx - 2,
      weight: FontWeight.w500,
    );
  });

  // --- Bao động trước/sau nén.
  Widget _dyn(_Pal p, DynFig f) {
    const hits = [0.95, 0.42, 0.7, 0.3, 0.88, 0.5, 0.36, 0.8];
    double env(double x) {
      final pos = x * hits.length;
      final i = pos.floor().clamp(0, hits.length - 1);
      final t = pos - i;
      return hits[i] * math.exp(-t * 2.2) * (t < 0.04 ? t / 0.04 : 1);
    }

    double comp(double e) => e < f.threshold ? e : f.threshold + (e - f.threshold) / f.ratio;
    final maxC = hits.map(comp).reduce(math.max);
    final makeup = 0.92 / maxC;
    return _canvas(170, (c, s) {
      const laneH = 75.0;
      void lane(double top, String label, double Function(double) fn, Color col, {bool thr = false}) {
        final mid = top + laneH / 2 + 4;
        final half = laneH / 2 - 4;
        _text(c, label, Offset(0, top), color: col, align: Alignment.topLeft);
        for (var x = 0; x < s.width; x += 2) {
          final e = fn(x / s.width) * half;
          final osc = 0.55 + 0.45 * math.sin(x * 0.9).abs();
          c.drawLine(Offset(x.toDouble(), mid - e * osc), Offset(x.toDouble(), mid + e * osc), _stroke(col.withValues(alpha: 0.75), 1.4));
        }
        if (thr) {
          _dash(c, Offset(0, mid - f.threshold * half), Offset(s.width, mid - f.threshold * half), _stroke(_Pal.red, 1.2));
          _text(c, tr('Ngưỡng'), Offset(s.width, mid - f.threshold * half - 3), color: _Pal.red, size: 9.5, align: Alignment.bottomRight);
        }
      }

      lane(0, tr('Trước khi nén: to nhỏ chênh nhiều'), env, p.muted, thr: true);
      lane(laneH + 18, tr('Sau khi nén + makeup gain: đều và “dày” hơn'), (x) => comp(env(x)) * makeup, p.primary);
    });
  }

  // --- ADSR.
  Widget _adsr(_Pal p, AdsrFig f) => _canvas(160, (c, s) {
    final hold = _adsrHold(f);
    final total = f.attack + f.decay + hold + f.release;
    final top = 18.0, bottom = s.height - 34;
    double x(double t) => t / total * (s.width - 8) + 4;
    double y(double v) => bottom - v * (bottom - top);
    final pts = [
      Offset(x(0), y(0)),
      Offset(x(f.attack), y(1)),
      Offset(x(f.attack + f.decay), y(f.sustain)),
      Offset(x(f.attack + f.decay + hold), y(f.sustain)),
      Offset(x(total), y(0)),
    ];
    final area = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final q in pts.skip(1)) {
      area.lineTo(q.dx, q.dy);
    }
    c.drawPath(area, _fill(p.primary.withValues(alpha: 0.15)));
    c.drawPath(area, _stroke(p.primary, 2.6));
    c.drawLine(Offset(0, bottom), Offset(s.width, bottom), _stroke(p.grid, 1));
    const names = ['Attack', 'Decay', 'Sustain', 'Release'];
    final dur = [f.attack, f.decay, hold, f.release];
    for (var i = 0; i < 4; i++) {
      final a = pts[i].dx, b = pts[i + 1].dx;
      if (i > 0) _dash(c, Offset(a, top - 6), Offset(a, bottom), _stroke(p.grid, 1));
      final label = i == 2 ? 'Sustain ${(f.sustain * 100).round()}%' : '${names[i]} ${(dur[i] * 1000).round()} ms';
      _text(c, label, Offset((a + b) / 2, bottom + (i.isOdd ? 24 : 10)), color: p.at(i), size: 9.5, maxWidth: math.max(60, b - a + 40));
    }
    _text(c, tr('Nhấn phím'), Offset(pts[0].dx, top - 10), color: p.muted, size: 9, align: Alignment.centerLeft);
    _text(c, tr('Thả phím'), Offset(pts[3].dx, top - 10), color: p.muted, size: 9);
  });

  // --- Phím đàn.
  Widget _keys(BuildContext context, _Pal p, KeysFig f) {
    final labels = f.labels ?? [for (final n in f.notes) noteNames[n % 12]];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PianoKeyboard(
          startMidi: f.start,
          octaves: f.octaves,
          height: 110,
          showLabels: false,
          highlights: {for (var i = 0; i < f.notes.length; i++) f.notes[i]: p.primary},
          onTap: (m) => AudioService.instance.playOnce(renderNotes([midiToFreq(m)], _keysPatch, hold: 0.4)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < labels.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: p.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  labels[i],
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.style.ink(p.primary)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // --- Lưới bước.
  Widget _grid(_Pal p, GridFig f) {
    const rowH = 26.0;
    return _canvas(18 + f.rows.length * rowH, (c, s) {
      const left = 66.0;
      final w = s.width - left;
      for (var r = 0; r < f.rows.length; r++) {
        final row = f.rows[r];
        final n = row.steps.length;
        final cw = w / n;
        final top = 18 + r * rowH;
        _text(c, row.label, Offset(0, top + rowH / 2 - 2), color: p.text, align: Alignment.centerLeft, maxWidth: left - 4);
        for (var i = 0; i < n; i++) {
          final group = n % 4 == 0 && n >= 8 ? (i ~/ (n ~/ 4)).isEven : true;
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(left + i * cw + 1.5, top + 1, cw - 3, rowH - 6),
            Radius.circular(math.min(5, cw / 4)),
          );
          final ch = row.steps[i];
          final col = p.at(r);
          c.drawRRect(
            rect,
            _fill(
              ch == 'x'
                  ? col
                  : ch == 'o'
                  ? col.withValues(alpha: 0.45)
                  : p.text.withValues(alpha: group ? 0.06 : 0.11),
            ),
          );
        }
      }
      // số phách
      final first = f.rows.isEmpty ? 16 : f.rows.first.steps.length;
      if (first == 16) {
        for (var b = 0; b < 4; b++) {
          _text(c, '${b + 1}', Offset(left + (b * 4 + 0.5) * w / 16, 8), color: p.muted, size: 10);
        }
      } else {
        _text(c, tr('{0} bước', [first]), Offset(left, 8), color: p.muted, size: 10, align: Alignment.centerLeft);
      }
    });
  }

  // --- Piano roll.
  Widget _roll(_Pal p, RollFig f) {
    final lo = f.notes.map((n) => n.$3).reduce(math.min) - 1;
    final hi = f.notes.map((n) => n.$3).reduce(math.max) + 1;
    final rows = hi - lo + 1;
    final rowH = (190 / rows).clamp(9.0, 16.0);
    return _canvas(rows * rowH + 16, (c, s) {
      const left = 34.0;
      final w = s.width - left;
      final cw = w / f.steps;
      for (var m = lo; m <= hi; m++) {
        final top = (hi - m) * rowH;
        c.drawRect(Rect.fromLTWH(left, top, w, rowH), _fill(isBlack(m) ? p.text.withValues(alpha: 0.07) : p.text.withValues(alpha: 0.02)));
        if (rows <= 16 || m % 12 == 0) {
          _text(c, midiName(m), Offset(left - 4, top + rowH / 2), color: p.muted, size: 8.5, align: Alignment.centerRight);
        }
      }
      for (var i = 0; i <= f.steps; i++) {
        c.drawLine(
          Offset(left + i * cw, 0),
          Offset(left + i * cw, rows * rowH),
          _stroke(i % 4 == 0 ? p.muted.withValues(alpha: 0.3) : p.grid, 1),
        );
      }
      for (final (st, len, m) in f.notes) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(left + st * cw + 1, (hi - m) * rowH + 1, len * cw - 2, rowH - 2),
          const Radius.circular(3),
        );
        c.drawRRect(r, _fill(p.primary));
      }
      for (var b = 0; b < f.steps / 4; b++) {
        _text(c, '${b + 1}', Offset(left + b * 4 * cw + 3, rows * rowH + 8), color: p.muted, size: 9, align: Alignment.centerLeft);
      }
    });
  }

  // --- Chuỗi tín hiệu.
  Widget _flow(BuildContext context, _Pal p, FlowFig f) {
    final tt = Theme.of(context).textTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      runSpacing: 8,
      children: [
        for (var i = 0; i < f.nodes.length; i++) ...[
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: p.at(i).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.at(i).withValues(alpha: 0.6), width: 1.4),
                ),
                child: Text(
                  f.nodes[i],
                  style: tt.labelLarge?.copyWith(color: p.text, fontWeight: FontWeight.w700),
                ),
              ),
              if (f.notes != null && i < f.notes!.length && f.notes![i].isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      f.notes![i],
                      textAlign: TextAlign.center,
                      style: tt.labelSmall?.copyWith(color: p.muted),
                    ),
                  ),
                ),
            ],
          ),
          if (i < f.nodes.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Icon(Icons.arrow_forward_rounded, size: 18, color: p.muted),
            ),
        ],
      ],
    );
  }

  // --- Bus & send.
  Widget _bus(_Pal p, BusFig f) {
    final n = f.tracks.length;
    return _canvas(math.max(150, n * 34 + 16).toDouble(), (c, s) {
      final bw = math.min(96.0, s.width * 0.27);
      const bh = 26.0;
      final colX = [0.0, (s.width - bw) / 2, s.width - bw];
      RRect box(double x, double cy) => RRect.fromRectAndRadius(Rect.fromLTWH(x, cy - bh / 2, bw, bh), const Radius.circular(8));
      void drawBox(RRect r, String t, Color col) {
        c.drawRRect(r, _fill(col.withValues(alpha: 0.14)));
        c.drawRRect(r, _stroke(col, 1.4));
        _text(c, t, r.center, color: p.text, maxWidth: bw - 4);
      }

      final busY = f.send == null ? s.height / 2 : s.height * 0.34;
      final sendY = s.height * 0.78;
      final master = box(colX[2], s.height / 2);
      final bus = box(colX[1], busY);
      for (var i = 0; i < n; i++) {
        final cy = 8 + bh / 2 + i * (s.height - 16 - bh) / math.max(1, n - 1);
        final r = box(colX[0], n == 1 ? s.height / 2 : cy);
        c.drawLine(Offset(r.right, r.center.dy), Offset(bus.left, bus.center.dy), _stroke(p.primary.withValues(alpha: 0.6), 1.6));
        if (f.send != null) {
          _dash(c, Offset(r.right, r.center.dy), Offset(bus.left, sendY), _stroke(p.tertiary.withValues(alpha: 0.7), 1.3));
        }
        drawBox(r, f.tracks[i], p.at(i + 3));
      }
      c.drawLine(Offset(bus.right, bus.center.dy), Offset(master.left, master.center.dy), _stroke(p.primary, 2));
      drawBox(bus, f.bus, p.primary);
      if (f.send != null) {
        final sr = box(colX[1], sendY);
        c.drawLine(Offset(sr.right, sr.center.dy), Offset(master.left, master.center.dy), _stroke(p.tertiary, 2));
        drawBox(sr, f.send!, p.tertiary);
        _text(c, tr('send (nét đứt)'), Offset(sr.center.dx, sr.bottom + 8), color: p.tertiary, size: 9);
      }
      drawBox(master, 'Master', p.secondary);
    });
  }

  // --- Đồng hồ mức.
  Widget _meter(_Pal p, MeterFig f) => _canvas(190, (c, s) {
    const lo = -60.0, hi = 6.0;
    const left = 34.0, top = 16.0;
    final bottom = s.height - 22;
    double y(double db) => top + (hi - db.clamp(lo, hi)) / (hi - lo) * (bottom - top);
    for (final db in [6.0, 0.0, -6.0, -12.0, -18.0, -30.0, -60.0]) {
      c.drawLine(
        Offset(left, y(db)),
        Offset(s.width, y(db)),
        _stroke(db == 0 ? _Pal.red.withValues(alpha: 0.6) : p.grid, db == 0 ? 1.4 : 1),
      );
      _text(
        c,
        db == 0 ? '0' : db.round().toString(),
        Offset(left - 5, y(db)),
        color: db == 0 ? _Pal.red : p.muted,
        size: 9,
        align: Alignment.centerRight,
      );
    }
    final n = f.meters.length;
    final right = f.target == null ? 0.0 : 58.0;
    final slot = (s.width - left - right) / n;
    final bw = math.min(34.0, slot * 0.5);
    for (var i = 0; i < n; i++) {
      final (label, db) = f.meters[i];
      final cx = left + slot * (i + 0.5);
      final col = db > 0
          ? _Pal.red
          : db > -6
          ? _Pal.amber
          : _Pal.green;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(cx - bw / 2, top, cx + bw / 2, bottom), const Radius.circular(5)),
        _fill(p.text.withValues(alpha: 0.06)),
      );
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(cx - bw / 2, y(db), cx + bw / 2, bottom), const Radius.circular(5)), _fill(col));
      _text(c, '${db > 0 ? '+' : ''}${db % 1 == 0 ? db.round() : db}', Offset(cx, y(db) - 7), color: col, size: 10);
      _text(c, label, Offset(cx, bottom + 10), color: p.text, size: 10, maxWidth: slot - 2);
    }
    if (f.target != null) {
      _dash(c, Offset(left, y(f.target!)), Offset(s.width, y(f.target!)), _stroke(p.primary, 1.4));
      _text(
        c,
        tr('Mục tiêu\n{0} dB', [f.target!.round()]),
        Offset(s.width, y(f.target!) + 3),
        color: p.primary,
        size: 9,
        align: Alignment.topRight,
      );
    }
  });

  // --- Sân khấu stereo.
  Widget _pan(_Pal p, PanFig f) => _canvas(190, (c, s) {
    final cx = s.width / 2;
    const top = 14.0;
    final bottom = s.height - 34;
    final half = math.min(s.width / 2 - 20, 170.0);
    final stage = Path()
      ..moveTo(cx - half * 0.7, top)
      ..lineTo(cx + half * 0.7, top)
      ..lineTo(cx + half, bottom)
      ..lineTo(cx - half, bottom)
      ..close();
    c.drawPath(stage, _fill(p.primary.withValues(alpha: 0.06)));
    c.drawPath(stage, _stroke(p.primary.withValues(alpha: 0.25), 1.2));
    _dash(c, Offset(cx, top), Offset(cx, bottom), _stroke(p.grid, 1));
    _text(c, 'L', Offset(cx - half - 10, bottom), color: p.muted, size: 12, weight: FontWeight.w800);
    _text(c, 'R', Offset(cx + half + 10, bottom), color: p.muted, size: 12, weight: FontWeight.w800);
    _text(c, tr('xa (nhỏ, nhiều reverb)'), Offset(cx, top - 6), color: p.muted, size: 9);
    // người nghe
    final head = Offset(cx, s.height - 14);
    c.drawCircle(head, 10, _fill(p.text.withValues(alpha: 0.7)));
    c.drawCircle(head + const Offset(-11, 0), 3.5, _fill(p.text.withValues(alpha: 0.7)));
    c.drawCircle(head + const Offset(11, 0), 3.5, _fill(p.text.withValues(alpha: 0.7)));
    final items = [...f.items]..sort((a, b) => b.$3.compareTo(a.$3));
    for (final (label, pan, depth) in items) {
      final i = f.items.indexWhere((e) => e.$1 == label);
      final y = bottom - 16 - depth * (bottom - top - 30);
      final width = half * (1 - depth * 0.3) - 18;
      final x = cx + pan.clamp(-1, 1) * width;
      final r = 17 * (1 - depth * 0.4);
      c.drawCircle(Offset(x, y), r, _fill(p.at(i).withValues(alpha: 0.85)));
      _text(c, label, Offset(x, y + r + 7), color: p.text, size: 9.5, maxWidth: 90);
    }
  });

  // --- Delay / reverb.
  Widget _echo(_Pal p, EchoFig f) => _canvas(150, (c, s) {
    final bottom = s.height - 22;
    const top = 18.0;
    c.drawLine(Offset(0, bottom), Offset(s.width, bottom), _stroke(p.grid, 1.2));
    _text(c, tr('thời gian →'), Offset(s.width, bottom + 10), color: p.muted, size: 9, align: Alignment.centerRight);
    void spike(double x, double v, Color col, [double w = 4]) =>
        c.drawLine(Offset(x, bottom), Offset(x, bottom - v * (bottom - top)), _stroke(col, w));
    if (!f.reverb) {
      final gap = (s.width - 20) / (f.repeats + 1);
      for (var i = 0; i <= f.repeats; i++) {
        final x = 10 + i * gap;
        final v = math.pow(f.feedback, i).toDouble();
        spike(x, v, i == 0 ? p.primary : p.secondary, 6);
        if (i == 0) _text(c, tr('Âm gốc'), Offset(x + 4, top - 8), color: p.primary, size: 9.5, align: Alignment.centerLeft);
      }
      _text(
        c,
        tr('mỗi lần lặp = feedback × lần trước'),
        Offset(10 + gap * 1.2, top + 18),
        color: p.secondary,
        size: 9.5,
        align: Alignment.centerLeft,
      );
      final a = 10 + gap, b = 10 + 2 * gap;
      c.drawLine(Offset(a, bottom + 6), Offset(b, bottom + 6), _stroke(p.muted, 1));
      _text(c, tr('thời gian delay'), Offset((a + b) / 2, bottom + 14), color: p.muted, size: 9);
    } else {
      final rnd = math.Random(3);
      spike(10, 1, p.primary, 6);
      _text(c, tr('Âm gốc'), Offset(14, top - 8), color: p.primary, size: 9.5, align: Alignment.centerLeft);
      final pre = s.width * 0.14;
      c.drawLine(Offset(12, bottom + 6), Offset(10 + pre, bottom + 6), _stroke(p.muted, 1));
      _text(c, 'Pre-delay', Offset(10 + pre / 2, bottom + 14), color: p.muted, size: 9);
      for (var i = 0; i < 6; i++) {
        spike(10 + pre + i * s.width * 0.035, 0.55 - i * 0.05 + rnd.nextDouble() * 0.1, p.tertiary, 3);
      }
      _text(c, tr('Phản xạ sớm'), Offset(10 + pre, top + 18), color: p.tertiary, size: 9.5, align: Alignment.centerLeft);
      final start = 10 + pre + s.width * 0.22;
      for (var x = start; x < s.width - 6; x += 2.2) {
        final t = (x - start) / (s.width - start);
        spike(x, 0.42 * math.exp(-t * 3.2) * (0.5 + rnd.nextDouble() * 0.5), p.secondary.withValues(alpha: 0.8), 1.4);
      }
      _text(c, tr('Đuôi reverb (decay)'), Offset(start + 30, top + 40), color: p.secondary, size: 9.5, align: Alignment.centerLeft);
    }
  });

  // --- Bố cục / năng lượng.
  Widget _energy(_Pal p, EnergyFig f) => _canvas(140, (c, s) {
    final total = f.sections.fold(0, (a, e) => a + e.$2);
    final bottom = s.height - 34;
    var x = 0.0;
    for (var i = 0; i < f.sections.length; i++) {
      final (name, bars, energy) = f.sections[i];
      final w = bars / total * s.width;
      final h = 14 + energy / 5 * (bottom - 22);
      final col = Color.lerp(p.secondary, p.primary, (energy - 1) / 4)!;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 1.5, bottom - h, w - 3, h), const Radius.circular(6)),
        _fill(col.withValues(alpha: 0.85)),
      );
      final label = _textWidth(name, 9.5) < w - 2 ? name : name.substring(0, math.min(3, name.length));
      _text(c, label, Offset(x + w / 2, bottom + 9), color: p.text, size: 9.5, maxWidth: w + 6);
      _text(c, '$bars', Offset(x + w / 2, bottom + 23), color: p.muted, size: 8.5);
      x += w;
    }
    _text(c, tr('năng lượng ↑'), Offset(2, 2), color: p.muted, size: 9, align: Alignment.topLeft);
  });

  // --- Sidechain.
  Widget _duck(_Pal p, DuckFig f) => _canvas(150, (c, s) {
    const laneTop = 22.0;
    final beat = s.width / f.kicks;
    _text(c, 'Kick', Offset(0, 6), color: p.primary, align: Alignment.centerLeft);
    for (var i = 0; i < f.kicks; i++) {
      final x = i * beat + 4;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, laneTop - 6, 10, 26), const Radius.circular(3)), _fill(p.primary));
    }
    final top = 66.0, bottom = s.height - 6;
    _text(c, tr('Âm lượng bass'), Offset(0, top - 10), color: p.secondary, align: Alignment.centerLeft);
    _dash(c, Offset(0, top + 4), Offset(s.width, top + 4), _stroke(p.muted.withValues(alpha: 0.5), 1));
    final path = Path(), area = Path()..moveTo(0, bottom);
    for (var x = 0; x <= s.width; x++) {
      final t = ((x - 4) % beat) / beat;
      final g = 1 - f.depth * math.exp(-t * 5.5);
      final yy = bottom - g * (bottom - top - 4);
      x == 0 ? path.moveTo(0, yy) : path.lineTo(x.toDouble(), yy);
      area.lineTo(x.toDouble(), yy);
    }
    area
      ..lineTo(s.width, bottom)
      ..close();
    c.drawPath(area, _fill(p.secondary.withValues(alpha: 0.18)));
    c.drawPath(path, _stroke(p.secondary, 2.4));
    _text(c, tr('không sidechain'), Offset(s.width, top - 2), color: p.muted, size: 9, align: Alignment.bottomRight);
  });

  // --- Hài âm.
  Widget _harmonics(_Pal p, HarmonicsFig f) => _canvas(140, (c, s) {
    final top = f.title == null ? 6.0 : 22.0;
    if (f.title != null) _text(c, f.title!, Offset(0, 8), color: p.text, align: Alignment.centerLeft);
    final bottom = s.height - 18;
    final n = f.amps.length;
    final slot = s.width / n;
    for (var i = 0; i < n; i++) {
      final h = f.amps[i].clamp(0, 1) * (bottom - top);
      final x = slot * i + slot * 0.2;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, bottom - h, slot * 0.6, h), const Radius.circular(4)),
        _fill(i == 0 ? p.primary : p.secondary.withValues(alpha: 0.8)),
      );
      _text(c, i == 0 ? 'f' : '${i + 1}f', Offset(x + slot * 0.3, bottom + 9), color: p.muted, size: 9.5);
    }
  });

  // --- Automation.
  Widget _auto(_Pal p, AutoFig f) => _canvas(140, (c, s) {
    final top = f.sections.isEmpty ? 18.0 : 34.0;
    final bottom = s.height - 6;
    if (f.sections.isNotEmpty) {
      final w = s.width / f.sections.length;
      for (var i = 0; i < f.sections.length; i++) {
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(i * w + 1, 0, w - 2, 20), const Radius.circular(6)),
          _fill(p.at(i).withValues(alpha: 0.18)),
        );
        _text(c, f.sections[i], Offset(i * w + w / 2, 10), color: p.text, size: 9.5, maxWidth: w - 4);
        if (i > 0) _dash(c, Offset(i * w, 22), Offset(i * w, bottom), _stroke(p.grid, 1));
      }
    }
    c.drawRect(Rect.fromLTRB(0, top, s.width, bottom), _fill(p.text.withValues(alpha: 0.03)));
    _text(c, f.param, Offset(4, top + 4), color: p.muted, size: 9.5, align: Alignment.topLeft);
    Offset pt((double, double) q) => Offset(q.$1 * s.width, bottom - q.$2 * (bottom - top - 4));
    final path = Path(), area = Path()..moveTo(0, bottom);
    for (var i = 0; i < f.points.length; i++) {
      final o = pt(f.points[i]);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      area.lineTo(o.dx, o.dy);
    }
    area
      ..lineTo(pt(f.points.last).dx, bottom)
      ..close();
    c.drawPath(area, _fill(p.primary.withValues(alpha: 0.15)));
    c.drawPath(path, _stroke(p.primary, 2.4));
    for (final q in f.points) {
      c.drawCircle(pt(q), 4.5, _fill(p.card));
      c.drawCircle(pt(q), 4.5, _stroke(p.primary, 2));
    }
  });

  // --- Saturation.
  Widget _shaper(_Pal p, ShaperFig f) => _canvas(160, (c, s) {
    final side = math.min(s.height - 20, s.width * 0.42);
    final ox = 4.0, oy = 4.0;
    Offset pt(double x, double y) => Offset(ox + (x + 1) / 2 * side, oy + (1 - (y + 1) / 2) * side);
    double soft(double x) => _tanh(f.drive * x) / _tanh(f.drive);
    double hard(double x) => (x * f.drive * 0.8).clamp(-1, 1).toDouble();
    c.drawRect(Rect.fromLTWH(ox, oy, side, side), _stroke(p.grid, 1));
    _dash(c, pt(-1, -1), pt(1, 1), _stroke(p.muted.withValues(alpha: 0.6), 1.2));
    Path curve(double Function(double) fn, Offset Function(double, double) at, int steps) {
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final x = -1 + 2 * i / steps;
        final o = at(x, fn(x));
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      return path;
    }

    c.drawPath(curve(soft, pt, 80), _stroke(p.secondary, 2.4));
    c.drawPath(curve(hard, pt, 80), _stroke(p.tertiary, 2.4));
    _text(c, tr('vào → ra'), Offset(ox + side / 2, oy + side + 9), color: p.muted, size: 9);
    // sóng ra
    final x0 = ox + side + 18, w = s.width - x0;
    final mid = oy + side / 2;
    c.drawLine(Offset(x0, mid), Offset(s.width, mid), _stroke(p.grid, 1));
    for (final (fn, col) in [((double v) => v * 0.85, p.muted.withValues(alpha: 0.5)), (soft, p.secondary), (hard, p.tertiary)]) {
      final path = Path();
      for (var x = 0; x <= w; x++) {
        final v = fn(math.sin(2 * math.pi * x / w * 2) * 0.85);
        final yy = mid - v * (side / 2 - 4);
        x == 0 ? path.moveTo(x0, yy) : path.lineTo(x0 + x, yy);
      }
      c.drawPath(path, _stroke(col, 2));
    }
    _text(c, tr('Mềm (tape/tube)'), Offset(x0, oy + side + 9), color: p.secondary, size: 9.5, align: Alignment.centerLeft);
    _text(c, tr('Cứng (clip)'), Offset(s.width, oy + side + 9), color: p.tertiary, size: 9.5, align: Alignment.centerRight);
  });

  static double _tanh(double x) {
    final e = math.exp(2 * x);
    return (e - 1) / (e + 1);
  }

  // --- Đặt loa.
  Widget _room(_Pal p) => _canvas(210, (c, s) {
    final cx = s.width / 2;
    final room = Rect.fromLTWH(cx - math.min(170, s.width / 2 - 4), 4, math.min(340, s.width - 8), s.height - 8);
    c.drawRRect(RRect.fromRectAndRadius(room, const Radius.circular(8)), _stroke(p.muted.withValues(alpha: 0.5), 1.4));
    _text(c, tr('Tường trước'), Offset(cx, room.top + 9), color: p.muted, size: 9);
    final side = math.min(150.0, s.height - 70);
    final l = Offset(cx - side / 2, room.top + 40), r = Offset(cx + side / 2, room.top + 40);
    final ear = Offset(cx, l.dy + side * math.sqrt(3) / 2);
    final tri = Path()
      ..moveTo(l.dx, l.dy)
      ..lineTo(r.dx, r.dy)
      ..lineTo(ear.dx, ear.dy)
      ..close();
    c.drawPath(tri, _fill(p.primary.withValues(alpha: 0.08)));
    _dash(c, l, r, _stroke(p.primary, 1.4));
    _dash(c, l, ear, _stroke(p.primary, 1.4));
    _dash(c, r, ear, _stroke(p.primary, 1.4));
    for (final (o, ang) in [(l, -math.pi / 6), (r, math.pi / 6)]) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(-ang);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-12, -14, 24, 28), const Radius.circular(4)), _fill(p.secondary));
      c.drawCircle(const Offset(0, 4), 6, _fill(p.card));
      c.restore();
    }
    c.drawCircle(ear, 11, _fill(p.text.withValues(alpha: 0.75)));
    _text(c, tr('Bạn'), Offset(ear.dx, ear.dy + 20), color: p.text, size: 10);
    _text(c, '60°', Offset(ear.dx, ear.dy - 30), color: p.primary, size: 10.5);
    _text(c, tr('cách tường\n≥ 30–50 cm'), Offset(l.dx - 16, l.dy - 2), color: p.muted, size: 9, align: Alignment.centerRight);
    _text(c, tr('cạnh bằng nhau'), Offset(cx, l.dy - 12), color: p.primary, size: 9);
    _text(c, tr('Tweeter ngang tai'), Offset(r.dx + 18, r.dy + 26), color: p.secondary, size: 9, align: Alignment.centerLeft);
  });

  // --- Đường đồng mức âm lượng.
  Widget _loudness(_Pal p) => _canvas(190, (c, s) {
    const left = 30.0;
    final w = s.width - left, bottom = s.height - 16;
    double y(double db) => bottom - db.clamp(-10, 120) / 120 * (bottom - 6);
    double tq(double f) {
      final k = f / 1000;
      return 3.64 * math.pow(k, -0.8) - 6.5 * math.exp(-0.6 * math.pow(k - 3.3, 2)) + 1e-3 * math.pow(k, 4);
    }

    for (final db in [0.0, 20.0, 40.0, 60.0, 80.0, 100.0]) {
      c.drawLine(Offset(left, y(db)), Offset(s.width, y(db)), _stroke(p.grid, 1));
      _text(c, db.round().toString(), Offset(left - 4, y(db)), color: p.muted, size: 9, align: Alignment.centerRight);
    }
    for (final t in [50.0, 100.0, 500.0, 1000.0, 5000.0, 10000.0]) {
      _text(c, _hz(t), Offset(left + _logX(t, w), bottom + 8), color: p.muted, size: 9);
    }
    const phons = [0.0, 20.0, 40.0, 60.0, 80.0, 100.0];
    for (var i = 0; i < phons.length; i++) {
      final ph = phons[i];
      final path = Path();
      var first = true;
      for (var x = 0.0; x <= w; x += 2) {
        final fr = 20 * math.pow(1000, x / w).toDouble();
        if (fr > 14000) break;
        final db = ph + (tq(fr) - tq(1000)) * (1 - ph / 160) + (ph == 0 ? tq(1000) : 0);
        final o = Offset(left + x, y(db));
        if (first) {
          path.moveTo(o.dx, o.dy);
          first = false;
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      c.drawPath(path, _stroke(ph == 0 ? p.muted : p.at(i), ph == 0 ? 1.6 : 2));
      _text(
        c,
        ph == 0 ? tr('ngưỡng nghe') : '${ph.round()} phon',
        Offset(left + _logX(1000, w), y(ph + (ph == 0 ? tq(1000) : 0)) - 7),
        color: ph == 0 ? p.muted : p.at(i),
        size: 9,
      );
    }
    _text(c, 'dB SPL', Offset(2, 2), color: p.muted, size: 9, align: Alignment.topLeft);
  });
}
