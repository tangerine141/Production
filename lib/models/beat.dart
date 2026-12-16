import '../services/dsp.dart';

/// Âm sắc cho kênh bass.
enum BassSound {
  sub808('808 Sub'),
  pluck('Pluck bass'),
  acid('Acid 303'),
  reese('Reese');

  final String label;
  const BassSound(this.label);
}

/// Tên kênh dùng cho mixer (6 kênh trống + bass).
const bassTrack = 'bass';
String trackKey(DrumSound d) => d.name;

/// Một beat: 16 bước trống + bassline 16 bước + mixer.
class Beat {
  static const steps = 16;
  static const bassRows = 8; // 7 bậc của âm giai + quãng tám

  String name;
  double bpm;
  double swing;
  final Map<DrumSound, List<double>> drums;

  /// Mỗi bước: -1 = nghỉ, 0..7 = bậc âm giai (7 = chủ âm cao hơn 1 quãng tám).
  final List<int> bass;
  int keyRoot; // 0 = C … 11 = B
  bool minor;
  BassSound bassSound;
  final Map<String, double> volume;
  final Set<String> muted;
  DateTime savedAt;

  Beat({
    this.name = 'Beat mới',
    this.bpm = 120,
    this.swing = 0,
    Map<DrumSound, List<double>>? drums,
    List<int>? bass,
    this.keyRoot = 9,
    this.minor = true,
    this.bassSound = BassSound.sub808,
    Map<String, double>? volume,
    Set<String>? muted,
    DateTime? savedAt,
  }) : drums = drums ?? {for (final d in DrumSound.values) d: List.filled(steps, 0.0)},
       bass = bass ?? List.filled(steps, -1),
       volume = volume ?? {},
       muted = muted ?? {},
       savedAt = savedAt ?? DateTime.now();

  double vol(String track) => volume[track] ?? 0.8;

  bool get isEmpty => bass.every((b) => b < 0) && drums.values.every((r) => r.every((v) => v <= 0));

  List<int> get scaleSteps => minor ? const [0, 2, 3, 5, 7, 8, 10] : const [0, 2, 4, 5, 7, 9, 11];

  /// Nốt MIDI của hàng bass [row] (quãng 1–2 cho tiếng bass).
  int bassMidi(int row) {
    final base = 36 + keyRoot; // C2..B2
    return row >= 7 ? base + 12 : base + scaleSteps[row];
  }

  Beat copy() => Beat.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'name': name,
    'bpm': bpm,
    'swing': swing,
    'drums': {for (final e in drums.entries) e.key.name: e.value},
    'bass': bass,
    'key': keyRoot,
    'minor': minor,
    'bassSound': bassSound.name,
    'volume': volume,
    'muted': muted.toList(),
    'savedAt': savedAt.toIso8601String(),
  };

  factory Beat.fromJson(Map<String, dynamic> j) {
    final drums = {for (final d in DrumSound.values) d: List.filled(steps, 0.0)};
    (j['drums'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
      final d = DrumSound.values.where((e) => e.name == k).firstOrNull;
      if (d == null) return;
      final list = (v as List).map((e) => (e as num).toDouble()).toList();
      for (var i = 0; i < steps && i < list.length; i++) {
        drums[d]![i] = list[i];
      }
    });
    final bass = List.filled(steps, -1);
    final b = (j['bass'] as List?) ?? const [];
    for (var i = 0; i < steps && i < b.length; i++) {
      bass[i] = (b[i] as num).toInt().clamp(-1, bassRows - 1);
    }
    return Beat(
      name: j['name'] as String? ?? 'Beat',
      bpm: (j['bpm'] as num?)?.toDouble() ?? 120,
      swing: (j['swing'] as num?)?.toDouble() ?? 0,
      drums: drums,
      bass: bass,
      keyRoot: (j['key'] as num?)?.toInt() ?? 9,
      minor: j['minor'] as bool? ?? true,
      bassSound: BassSound.values.where((e) => e.name == j['bassSound']).firstOrNull ?? BassSound.sub808,
      volume: {for (final e in ((j['volume'] as Map<String, dynamic>?) ?? {}).entries) e.key: (e.value as num).toDouble()},
      muted: {...((j['muted'] as List?) ?? const []).cast<String>()},
      savedAt: DateTime.tryParse(j['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
