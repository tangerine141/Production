import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';

class _Range {
  final String _name;
  String get name => tr(_name);
  final double lo, hi; // dải cơ bản
  final double hhi; // giới hạn hài âm
  final Color color;
  const _Range(this._name, this.lo, this.hi, this.hhi, this.color);
}

const _ranges = [
  _Range('Kick', 40, 120, 8000, Color(0xFFE57373)),
  _Range('808 / Sub', 30, 100, 2000, Color(0xFFF06292)),
  _Range('Bass guitar', 41, 400, 5000, Color(0xFFBA68C8)),
  _Range('Snare', 150, 300, 12000, Color(0xFF9575CD)),
  _Range('Tom', 80, 400, 6000, Color(0xFF7986CB)),
  _Range('Hi-hat / Cymbal', 300, 1000, 20000, Color(0xFF64B5F6)),
  _Range('Piano', 27.5, 4186, 12000, Color(0xFF4FC3F7)),
  _Range('Guitar điện', 82, 1200, 6000, Color(0xFF4DD0E1)),
  _Range('Guitar mộc', 82, 1200, 12000, Color(0xFF4DB6AC)),
  _Range('Giọng nam', 85, 700, 12000, Color(0xFF81C784)),
  _Range('Giọng nữ', 165, 1100, 14000, Color(0xFFAED581)),
  _Range('Violin', 196, 3500, 14000, Color(0xFFDCE775)),
  _Range('Cello', 65, 1000, 8000, Color(0xFFFFF176)),
  _Range('Sáo / Flute', 262, 2400, 10000, Color(0xFFFFD54F)),
  _Range('Kèn Trumpet', 165, 1000, 10000, Color(0xFFFFB74D)),
  _Range('Pad / Synth', 100, 3000, 15000, Color(0xFFFF8A65)),
];

const _bands = [
  ('Sub', 20.0, 60.0, 'Cảm nhận rung, sức mạnh. Mono hóa.'),
  ('Bass', 60.0, 250.0, 'Độ dày của kick, bass. Quá nhiều → ù.'),
  ('Low-mid', 250.0, 500.0, 'Ấm áp. Thừa → đục, “bùn”.'),
  ('Mid', 500.0, 2000.0, 'Thân âm. Thừa → “hộp”, mũi, điện thoại.'),
  ('High-mid', 2000.0, 6000.0, 'Rõ nét, tấn công. Thừa → chói, mệt tai.'),
  ('Presence', 6000.0, 12000.0, 'Sáng, chi tiết, âm “s”.'),
  ('Air', 12000.0, 20000.0, 'Thoáng, lấp lánh.'),
];

class FreqChartTool extends StatelessWidget {
  const FreqChartTool({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    double pos(double f, double w) => math.log(f / 20) / math.log(1000) * w;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tr('Thanh đậm: dải tần cơ bản (nốt). Thanh mờ: hài âm quan trọng tạo âm sắc.'), style: tt.bodySmall),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            const labelW = 110.0;
            final w = c.maxWidth - labelW;
            return Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: labelW),
                    SizedBox(
                      width: w,
                      height: 16,
                      child: Stack(
                        children: [
                          for (final f in [20.0, 100, 500, 1000, 5000, 20000])
                            Positioned(
                              left: math.min(pos(f.toDouble(), w), w - 24),
                              child: Text(
                                f >= 1000 ? '${(f / 1000).round()}k' : '${f.round()}',
                                style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                for (final r in _ranges)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: labelW,
                          child: Text(r.name, style: const TextStyle(fontSize: 12)),
                        ),
                        SizedBox(
                          width: w,
                          height: 16,
                          child: Stack(
                            children: [
                              Positioned.fill(child: Container(color: cs.surfaceContainerHigh)),
                              Positioned(
                                left: pos(r.lo, w),
                                width: pos(r.hhi, w) - pos(r.lo, w),
                                top: 4,
                                bottom: 4,
                                child: Container(
                                  decoration: BoxDecoration(color: r.color.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                              Positioned(
                                left: pos(r.lo, w),
                                width: math.max(3, pos(r.hi, w) - pos(r.lo, w)),
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(color: r.color, borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(tr('Các dải tần & cảm nhận'), style: tt.titleMedium),
        const SizedBox(height: 8),
        for (final b in _bands)
          Card(
            child: ListTile(title: Text('${b.$1}  ·  ${_hz(b.$2)} – ${_hz(b.$3)}'), subtitle: Text(tr(b.$4))),
          ),
      ],
    );
  }

  static String _hz(double f) => f >= 1000 ? '${(f / 1000).toStringAsFixed(0)} kHz' : '${f.round()} Hz';
}
