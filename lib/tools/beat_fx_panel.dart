import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../services/beat_engine.dart';
import '../services/dsp.dart';
import '../theme/app_style.dart';
import '../l10n/lang.dart';

/// Gói hiệu ứng nhanh: (tên, sidechain, reverb giai điệu, reverb hợp âm, delay).
const fxPresets = [
  ('Khô', 0.0, 0.0, 0.0, 0.0),
  ('Vừa', 0.3, 0.3, 0.15, 0.2),
  ('Club / EDM', 0.65, 0.35, 0.25, 0.3),
  ('Không gian', 0.2, 0.6, 0.45, 0.35),
];

/// Bảng hiệu ứng của beat: sidechain, reverb, delay.
class FxPanel extends StatelessWidget {
  final Beat beat;
  final VoidCallback onChanged;
  const FxPanel({super.key, required this.beat, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final delayMs = (60 / beat.bpm * beat.delayTime.beats * 1000).round();

    Widget slider(String label, double value, ValueChanged<double> set, {String? key}) => Row(
      children: [
        SizedBox(width: 92, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(
            key: key == null ? null : ValueKey(key),
            value: value,
            divisions: 20,
            label: '${(value * 100).round()}%',
            onChanged: (v) {
              set(v);
              onChanged();
            },
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(value == 0 ? tr('Tắt') : '${(value * 100).round()}%', textAlign: TextAlign.right, style: tt.bodySmall),
        ),
      ],
    );

    Widget heading(IconData icon, String title, String tip) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: s.secondary),
          const SizedBox(width: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 4),
          Tooltip(
            message: tip,
            triggerMode: TooltipTriggerMode.tap,
            showDuration: const Duration(seconds: 6),
            child: Icon(Icons.info_outline_rounded, size: 16, color: s.textMuted),
          ),
        ],
      ),
    );

    final kicks = [
      for (var i = 0; i < Pattern.steps; i++)
        if (beat.pattern.drums[DrumSound.kick]![i] > 0) (i, beat.pattern.drums[DrumSound.kick]![i]),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: s.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Hiệu ứng (FX)'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Sidechain · Reverb · Delay', style: tt.bodySmall?.copyWith(color: s.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (name, sc, lr, cr, dl) in fxPresets)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(tr(name)),
                    selected: beat.sidechain == sc && beat.leadReverb == lr && beat.chordReverb == cr && beat.leadDelay == dl,
                    onSelected: (_) {
                      beat
                        ..sidechain = sc
                        ..leadReverb = lr
                        ..chordReverb = cr
                        ..leadDelay = dl;
                      onChanged();
                    },
                  ),
              ],
            ),
            heading(
              Icons.compress_rounded,
              'Sidechain',
              tr(
                'Bass và hợp âm tự nhỏ lại mỗi khi kick đánh rồi hồi lên trong khoảng nửa phách. Kick nghe rõ hơn, không “đánh nhau” với bass, và cả beat “thở” theo nhịp — đặc trưng của House/EDM.',
              ),
            ),
            slider(tr('Mức nhún'), beat.sidechain, (v) => beat.sidechain = v, key: 'fx-sidechain'),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(
                painter: _SidechainPainter(
                  curve: _curve(beat, kicks),
                  kicks: kicks.map((k) => k.$1).toList(),
                  line: s.secondary,
                  kick: s.primary,
                  grid: s.cardBorder,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                kicks.isEmpty
                    ? tr('Pattern này chưa có kick nên sidechain chưa có tác dụng.')
                    : tr('Đường tím: âm lượng bass & hợp âm trong 1 ô nhịp · vạch hồng: kick.'),
                style: tt.bodySmall?.copyWith(color: s.textMuted),
              ),
            ),
            heading(
              Icons.blur_on_rounded,
              'Reverb',
              tr(
                'Tiếng vang của căn phòng: đẩy nhạc cụ ra xa và tạo không gian. Giai điệu thường nhiều reverb hơn; bass và kick giữ khô để low-end gọn.',
              ),
            ),
            slider(tr('Giai điệu'), beat.leadReverb, (v) => beat.leadReverb = v, key: 'fx-lead-reverb'),
            slider(tr('Hợp âm'), beat.chordReverb, (v) => beat.chordReverb = v, key: 'fx-chord-reverb'),
            heading(
              Icons.graphic_eq_rounded,
              'Delay',
              tr(
                'Tiếng vọng lặp lại theo đúng nhịp bài. 1/8 chấm (dotted) tạo cảm giác “đuổi bắt” rất phổ biến; mỗi lần vọng tối và nhỏ dần.',
              ),
            ),
            slider(tr('Giai điệu'), beat.leadDelay, (v) => beat.leadDelay = v, key: 'fx-lead-delay'),
            Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(tr('Nhịp vọng'), style: tt.bodySmall?.copyWith(color: s.textMuted)),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final d in DelayTime.values)
                        ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(d.label),
                          selected: beat.delayTime == d,
                          onSelected: (_) {
                            beat.delayTime = d;
                            onChanged();
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(tr('= {0} ms ở {1} BPM', [delayMs, beat.bpm.round()]), style: tt.bodySmall?.copyWith(color: s.textMuted)),
            ),
          ],
        ),
      ),
    );
  }

  /// Đường âm lượng sidechain cho 1 ô nhịp, lấy mẫu thưa để vẽ.
  static List<double> _curve(Beat b, List<(int, double)> kicks) {
    final bar = BeatEngine.barSamples(b);
    final env = BeatEngine.sidechainCurve(b, [for (final (i, v) in kicks) ((BeatEngine.stepTime(b, i) * kSampleRate).round(), v)], bar);
    const points = 160;
    return [for (var i = 0; i < points; i++) env[(i * bar / points).floor()].toDouble()];
  }
}

class _SidechainPainter extends CustomPainter {
  final List<double> curve;
  final List<int> kicks;
  final Color line, kick, grid;
  _SidechainPainter({required this.curve, required this.kicks, required this.line, required this.kick, required this.grid});

  @override
  void paint(Canvas canvas, Size size) {
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var beat = 0; beat <= 4; beat++) {
      final x = size.width * beat / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), g);
    }
    final k = Paint()
      ..color = kick
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final i in kicks) {
      final x = size.width * i / Pattern.steps;
      canvas.drawLine(Offset(x + 1.5, size.height - 2), Offset(x + 1.5, size.height - 12), k);
    }
    final path = Path();
    final fill = Path()..moveTo(0, size.height);
    for (var i = 0; i < curve.length; i++) {
      final x = size.width * i / (curve.length - 1);
      final y = 4 + (size.height - 8) * (1 - curve[i]);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      fill.lineTo(x, y);
    }
    fill
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = line.withValues(alpha: 0.15));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SidechainPainter old) => old.curve != curve || old.line != line;
}
