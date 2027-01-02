import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';

class TempoTool extends StatefulWidget {
  const TempoTool({super.key});

  @override
  State<TempoTool> createState() => _TempoToolState();
}

class _TempoToolState extends State<TempoTool> {
  double bpm = 120;
  final List<DateTime> taps = [];
  int bars = 64;

  void _tap() {
    final now = DateTime.now();
    if (taps.isNotEmpty && now.difference(taps.last).inMilliseconds > 2000) taps.clear();
    taps.add(now);
    if (taps.length > 8) taps.removeAt(0);
    if (taps.length >= 2) {
      final total = taps.last.difference(taps.first).inMicroseconds / 1e6;
      final avg = total / (taps.length - 1);
      setState(() => bpm = (60 / avg).clamp(40, 250).roundToDouble());
    } else {
      setState(() {});
    }
  }

  String _ms(double v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(2)} s' : '${v.toStringAsFixed(1)} ms';

  @override
  Widget build(BuildContext context) {
    final quarter = 60000 / bpm;
    const values = [
      ('1/1 (nốt tròn)', 4.0),
      ('1/2 (nốt trắng)', 2.0),
      ('1/4 (nốt đen)', 1.0),
      ('1/8 (móc đơn)', 0.5),
      ('1/16 (móc kép)', 0.25),
      ('1/32', 0.125),
      ('1/64', 0.0625),
    ];
    final tt = Theme.of(context).textTheme;
    final barSec = quarter * 4 / 1000;
    final total = barSec * bars;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('${bpm.round()} BPM', style: tt.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
                Slider(min: 40, max: 220, divisions: 180, value: bpm, onChanged: (v) => setState(() => bpm = v.roundToDouble())),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    IconButton.filledTonal(onPressed: () => setState(() => bpm = (bpm - 1).clamp(40, 220)), icon: const Icon(Icons.remove)),
                    FilledButton.icon(
                      onPressed: _tap,
                      icon: const Icon(Icons.touch_app),
                      label: Text(taps.length < 2 ? tr('TAP theo nhịp') : 'TAP (${taps.length})'),
                    ),
                    IconButton.filledTonal(onPressed: () => setState(() => bpm = (bpm + 1).clamp(40, 220)), icon: const Icon(Icons.add)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('Công thức: 1 phách = 60.000 / BPM = {0} ms', [quarter.toStringAsFixed(1)]), style: tt.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(tr('Thời gian delay theo nốt'), style: tt.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Table(
            columnWidths: const {0: FlexColumnWidth(1.6)},
            border: TableBorder(horizontalInside: BorderSide(color: Theme.of(context).dividerColor)),
            children: [
              _row([tr('Nốt'), tr('Thường'), tr('Chấm (×1.5)'), tr('Chùm ba (×⅔)')], header: true),
              for (final v in values) _row([tr(v.$1), _ms(quarter * v.$2), _ms(quarter * v.$2 * 1.5), _ms(quarter * v.$2 * 2 / 3)]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(tr('Tần số LFO đồng bộ (Hz)'), style: tt.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in values.take(6))
              Chip(label: Text('${tr(v.$1).split(' ').first}: ${(1000 / (quarter * v.$2)).toStringAsFixed(2)} Hz')),
          ],
        ),
        const SizedBox(height: 16),
        Text(tr('Gợi ý reverb'), style: tt.titleMedium),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• Pre-delay (1/64): ${_ms(quarter / 16)}  ·  (1/32): ${_ms(quarter / 8)}'),
                Text(tr('• Decay ngắn (1/2 nốt): {0}', [_ms(quarter * 2)])),
                Text(tr('• Decay vừa (1 ô nhịp): {0}', [_ms(quarter * 4)])),
                Text(tr('• Decay dài (2 ô nhịp): {0}', [_ms(quarter * 8)])),
                const SizedBox(height: 6),
                Text(tr('Reverb “thở” theo nhịp: tổng pre-delay + decay ≈ độ dài một nốt.'), style: tt.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(tr('Thời lượng bài'), style: tt.titleMedium),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('1 ô nhịp (4/4) = {0} s · 8 ô = {1} s · 16 ô = {2} s', [
                    barSec.toStringAsFixed(2),
                    (barSec * 8).toStringAsFixed(1),
                    (barSec * 16).toStringAsFixed(1),
                  ]),
                ),
                const SizedBox(height: 8),
                Text(tr('Số ô nhịp: {0}  →  {1} phút {2} giây', [bars, total ~/ 60, (total % 60).toStringAsFixed(0)])),
                Slider(min: 8, max: 160, divisions: 19, value: bars.toDouble(), onChanged: (v) => setState(() => bars = v.round())),
              ],
            ),
          ),
        ),
      ],
    );
  }

  TableRow _row(List<String> cells, {bool header = false}) => TableRow(
    children: [
      for (final c in cells)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(c, style: TextStyle(fontWeight: header ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
        ),
    ],
  );
}
