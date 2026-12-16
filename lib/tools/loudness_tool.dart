import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/dsp.dart';

class LoudnessTool extends StatefulWidget {
  const LoudnessTool({super.key});

  @override
  State<LoudnessTool> createState() => _LoudnessToolState();
}

class _Platform {
  final String name;
  final double target;
  final bool raises;
  const _Platform(this.name, this.target, this.raises);
}

const _platforms = [
  _Platform('Spotify (Normal)', -14, true),
  _Platform('Spotify (Loud)', -11, true),
  _Platform('YouTube', -14, false),
  _Platform('Apple Music', -16, true),
  _Platform('Tidal', -14, false),
  _Platform('Phát sóng EBU R128', -23, true),
];

class _LoudnessToolState extends State<LoudnessTool> {
  double db = 6;
  int sources = 2;
  double srcLevel = -18;
  bool correlated = false;
  double lufs = -9;
  double truePeak = -1;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final ratio = dbToGain(db);
    final power = math.pow(10, db / 10);
    final sum = correlated ? srcLevel + 20 * math.log(sources) / math.ln10 : srcLevel + 10 * math.log(sources) / math.ln10;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Decibel'),
              Tab(text: 'LUFS & Streaming'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Chuyển đổi dB', style: tt.titleMedium),
                    Slider(min: -60, max: 24, divisions: 168, value: db, onChanged: (v) => setState(() => db = v)),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${db >= 0 ? '+' : ''}${db.toStringAsFixed(1)} dB', style: tt.headlineSmall?.copyWith(color: cs.primary)),
                            Text('Hệ số biên độ: × ${ratio.toStringAsFixed(3)}  (${(ratio * 100).toStringAsFixed(1)} %)'),
                            Text('Hệ số công suất: × ${power.toStringAsFixed(3)}'),
                            Text('Cảm nhận âm lượng (≈ quy tắc 10 dB): × ${math.pow(2, db / 10).toStringAsFixed(2)}'),
                            const SizedBox(height: 4),
                            Text('Công thức: biên độ = 10^(dB/20) · công suất = 10^(dB/10)', style: tt.bodySmall),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Cộng nhiều nguồn', style: tt.titleMedium),
                    Text('Số nguồn: $sources'),
                    Slider(
                      min: 1,
                      max: 32,
                      divisions: 31,
                      value: sources.toDouble(),
                      onChanged: (v) => setState(() => sources = v.round()),
                    ),
                    Text('Mức mỗi nguồn: ${srcLevel.toStringAsFixed(0)} dBFS'),
                    Slider(min: -40, max: 0, divisions: 40, value: srcLevel, onChanged: (v) => setState(() => srcLevel = v)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tín hiệu giống hệt nhau (cùng pha)'),
                      subtitle: Text(
                        correlated ? 'Cộng biên độ: +6 dB mỗi lần gấp đôi' : 'Không tương quan (nhạc cụ khác nhau): +3 dB mỗi lần gấp đôi',
                      ),
                      value: correlated,
                      onChanged: (v) => setState(() => correlated = v),
                    ),
                    Card(
                      color: sum > 0 ? cs.errorContainer : null,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Tổng ≈ ${sum.toStringAsFixed(1)} dBFS${sum > 0 ? '  → CLIPPING! Hãy giảm mức từng track (gain staging).' : '  · headroom còn ${(-sum).toStringAsFixed(1)} dB'}',
                          style: tt.titleSmall,
                        ),
                      ),
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Bài master của bạn', style: tt.titleMedium),
                    Text('Integrated loudness: ${lufs.toStringAsFixed(1)} LUFS'),
                    Slider(min: -24, max: -4, divisions: 40, value: lufs, onChanged: (v) => setState(() => lufs = v)),
                    Text('True peak: ${truePeak.toStringAsFixed(1)} dBTP'),
                    Slider(min: -6, max: 0, divisions: 12, value: truePeak, onChanged: (v) => setState(() => truePeak = v)),
                    Text(
                      'PLR (độ “punch”): ${(truePeak - lufs).toStringAsFixed(1)} dB  ·  ${truePeak - lufs < 8
                          ? 'nén rất mạnh'
                          : truePeak - lufs < 11
                          ? 'đậm, thương mại'
                          : 'động tốt, tự nhiên'}',
                      style: tt.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Card(child: Column(children: [for (final p in _platforms) _platformRow(p, tt, cs)])),
                    const SizedBox(height: 12),
                    Text(
                      'Mô phỏng gần đúng: nền tảng giảm bài to về mức chuẩn; một số nền tảng tăng bài nhỏ nhưng chỉ đến khi đỉnh chạm khoảng −1 dBTP. '
                      'Thuật toán thực tế có thể thay đổi theo thời gian và thiết lập người nghe.',
                      style: tt.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    if (truePeak > -1)
                      Text('⚠ True peak > −1 dBTP: có nguy cơ méo khi chuyển sang MP3/AAC/Ogg.', style: TextStyle(color: cs.error)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _platformRow(_Platform p, TextTheme tt, ColorScheme cs) {
    var gain = p.target - lufs;
    var note = '';
    if (gain > 0) {
      if (!p.raises) {
        gain = 0;
        note = 'không tăng bài nhỏ';
      } else {
        final maxGain = -1 - truePeak;
        if (gain > maxGain) {
          gain = math.max(0, maxGain);
          note = 'tăng bị giới hạn bởi peak';
        }
      }
    }
    final result = lufs + gain;
    return ListTile(
      dense: true,
      title: Text('${p.name}  ·  ${p.target.toStringAsFixed(0)} LUFS'),
      subtitle: Text('Nghe thực tế ≈ ${result.toStringAsFixed(1)} LUFS${note.isNotEmpty ? ' ($note)' : ''}'),
      trailing: Text(
        '${gain >= 0 ? '+' : ''}${gain.toStringAsFixed(1)} dB',
        style: tt.titleSmall?.copyWith(color: gain < -0.05 ? cs.error : (gain > 0.05 ? Colors.green : null)),
      ),
    );
  }
}
