import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../services/dsp.dart';
import '../widgets/piano_keyboard.dart';
import '../l10n/lang.dart';

class SynthTool extends StatefulWidget {
  const SynthTool({super.key});

  @override
  State<SynthTool> createState() => _SynthToolState();
}

class _SynthToolState extends State<SynthTool> {
  Wave wave = Wave.saw;
  int unison = 1;
  double detune = 0;
  double logCutoff = math.log(20000) / math.ln10;
  double reso = 0.707;
  double envAmt = 0;
  double a = 0.01, d = 0.3, s = 0.7, r = 0.3;
  int octave = 3;
  double hold = 0.6;

  double get cutoff => math.pow(10, logCutoff).toDouble();

  SynthPatch get patch => SynthPatch(
    wave: wave,
    unison: unison,
    detuneCents: detune,
    cutoff: cutoff,
    resonance: reso,
    filterEnvAmount: envAmt,
    filterEnv: Adsr(attack: 0.001, decay: math.max(d, 0.05), sustain: 0, release: r),
    amp: Adsr(attack: a, decay: d, sustain: s, release: r),
  );

  void _preset(String name) {
    setState(() {
      switch (name) {
        case 'Sub bass':
          wave = Wave.sine;
          unison = 1;
          detune = 0;
          logCutoff = 4.3;
          reso = 0.707;
          envAmt = 0;
          a = 0.005;
          d = 0.1;
          s = 1;
          r = 0.08;
          octave = 2;
          hold = 0.8;
        case 'Pluck':
          wave = Wave.saw;
          unison = 2;
          detune = 10;
          logCutoff = math.log(400) / math.ln10;
          reso = 2;
          envAmt = 4;
          a = 0.001;
          d = 0.4;
          s = 0;
          r = 0.2;
          octave = 4;
          hold = 0.3;
        case 'Supersaw':
          wave = Wave.saw;
          unison = 7;
          detune = 25;
          logCutoff = math.log(8000) / math.ln10;
          reso = 0.707;
          envAmt = 0;
          a = 0.005;
          d = 0.2;
          s = 1;
          r = 0.25;
          octave = 4;
          hold = 0.8;
        case 'Pad':
          wave = Wave.saw;
          unison = 4;
          detune = 14;
          logCutoff = math.log(1500) / math.ln10;
          reso = 0.9;
          envAmt = 0;
          a = 0.8;
          d = 0.5;
          s = 0.8;
          r = 1.5;
          octave = 3;
          hold = 1.6;
        case 'Square bass':
          wave = Wave.square;
          unison = 1;
          detune = 0;
          logCutoff = math.log(600) / math.ln10;
          reso = 1.5;
          envAmt = 2;
          a = 0.002;
          d = 0.25;
          s = 0.5;
          r = 0.1;
          octave = 2;
          hold = 0.4;
        case 'Acid':
          wave = Wave.saw;
          unison = 1;
          detune = 0;
          logCutoff = math.log(300) / math.ln10;
          reso = 8;
          envAmt = 3.5;
          a = 0.001;
          d = 0.25;
          s = 0.6;
          r = 0.1;
          octave = 2;
          hold = 0.3;
      }
    });
  }

  void _play(List<int> midis) {
    AudioService.instance.playOnce(renderNotes(midis.map((m) => midiToFreq(m)).toList(), patch, hold: hold));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    Widget sl(String label, String val, double v, double min, double max, ValueChanged<double> on) => Row(
      children: [
        SizedBox(width: 132, child: Text('$label: $val', style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(min: min, max: max, value: v.clamp(min, max), onChanged: (x) => setState(() => on(x))),
        ),
      ],
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in ['Sub bass', 'Pluck', 'Supersaw', 'Pad', 'Square bass', 'Acid'])
              ActionChip(label: Text(p), onPressed: () => _preset(p)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Dạng sóng'), style: tt.labelMedium),
                  SizedBox(
                    height: 70,
                    child: CustomPaint(painter: _WavePainter(wave, cs), size: Size.infinite),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Amp envelope (ADSR)', style: tt.labelMedium),
                  SizedBox(
                    height: 70,
                    child: CustomPaint(painter: _AdsrPainter(a, d, s, r, hold, cs), size: Size.infinite),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<Wave>(
          segments: [for (final w in Wave.values) ButtonSegment(value: w, label: Text(w.label))],
          selected: {wave},
          onSelectionChanged: (v) => setState(() => wave = v.first),
        ),
        const SizedBox(height: 8),
        Text('OSCILLATOR', style: tt.labelLarge?.copyWith(color: cs.primary)),
        sl('Unison', '$unison', unison.toDouble(), 1, 7, (v) => unison = v.round()),
        sl('Detune', '${detune.round()} cent', detune, 0, 50, (v) => detune = v),
        Text('FILTER (Low-pass)', style: tt.labelLarge?.copyWith(color: cs.primary)),
        sl(
          'Cutoff',
          cutoff >= 1000 ? '${(cutoff / 1000).toStringAsFixed(1)} kHz' : '${cutoff.round()} Hz',
          logCutoff,
          math.log(60) / math.ln10,
          math.log(20000) / math.ln10,
          (v) => logCutoff = v,
        ),
        sl('Resonance', reso.toStringAsFixed(2), reso, 0.5, 10, (v) => reso = v),
        sl('Env amount', '${envAmt.toStringAsFixed(1)} oct', envAmt, 0, 6, (v) => envAmt = v),
        Text('AMP ENVELOPE', style: tt.labelLarge?.copyWith(color: cs.primary)),
        sl('Attack', '${(a * 1000).round()} ms', a, 0.001, 2, (v) => a = v),
        sl('Decay', '${(d * 1000).round()} ms', d, 0.01, 2, (v) => d = v),
        sl('Sustain', '${(s * 100).round()} %', s, 0, 1, (v) => s = v),
        sl('Release', '${(r * 1000).round()} ms', r, 0.01, 3, (v) => r = v),
        sl(tr('Giữ phím'), '${(hold * 1000).round()} ms', hold, 0.1, 2.5, (v) => hold = v),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            IconButton(onPressed: octave > 1 ? () => setState(() => octave--) : null, icon: const Icon(Icons.chevron_left)),
            Text(tr('Quãng tám C{0}', [octave]), style: tt.titleSmall),
            IconButton(onPressed: octave < 6 ? () => setState(() => octave++) : null, icon: const Icon(Icons.chevron_right)),
            FilledButton.tonal(
              onPressed: () {
                final root = (octave + 1) * 12 + 9; // A
                _play([root, root + 3, root + 7]);
              },
              child: Text(tr('Hợp âm Am')),
            ),
          ],
        ),
        PianoKeyboard(startMidi: (octave + 1) * 12, octaves: 1, onTap: (m) => _play([m]), height: 130),
        const SizedBox(height: 12),
        Text(
          tr(
            'Mẹo: Âm thanh được tạo bằng chính synth subtractive viết trong app (oscillator → filter → amp). Đặt “Env amount” > 0 và Sustain = 0 để nghe filter envelope tạo tiếng pluck.',
          ),
          style: tt.bodySmall,
        ),
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  final Wave wave;
  final ColorScheme cs;
  _WavePainter(this.wave, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), Paint()..color = cs.surfaceContainerHigh);
    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), Paint()..color = cs.outlineVariant);
    final path = Path();
    for (var i = 0; i <= 200; i++) {
      final ph = (i / 100) % 1.0;
      final v = oscillator(wave, ph, 0.0001);
      final o = Offset(i / 200 * size.width, size.height / 2 - v * size.height * 0.4);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = cs.primary
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.wave != wave;
}

class _AdsrPainter extends CustomPainter {
  final double a, d, s, r, hold;
  final ColorScheme cs;
  _AdsrPainter(this.a, this.d, this.s, this.r, this.hold, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), Paint()..color = cs.surfaceContainerHigh);
    final env = Adsr(attack: a, decay: d, sustain: s, release: r);
    final total = hold + r;
    final path = Path();
    for (var i = 0; i <= 200; i++) {
      final t = total * i / 200;
      final v = env.at(t, hold);
      final o = Offset(i / 200 * size.width, size.height - 4 - v * (size.height - 8));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    final hx = hold / total * size.width;
    canvas.drawLine(Offset(hx, 0), Offset(hx, size.height), Paint()..color = cs.outline.withValues(alpha: 0.5));
    canvas.drawPath(
      path,
      Paint()
        ..color = cs.tertiary
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
