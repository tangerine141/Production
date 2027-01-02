import '../services/dsp.dart';
import '../services/music_theory.dart';
import '../l10n/lang.dart';

/// Âm sắc cho kênh bass.
enum BassSound {
  sub808('808 Sub'),
  pluck('Pluck bass'),
  acid('Acid 303'),
  reese('Reese');

  final String label;
  const BassSound(this.label);
}

/// Âm sắc cho kênh hợp âm.
enum ChordSound {
  keys('Keys'),
  pad('Pad'),
  pluck('Pluck'),
  stab('Stab');

  final String label;
  const ChordSound(this.label);
}

/// Âm sắc cho kênh giai điệu.
enum LeadSound {
  bell('Bell'),
  saw('Saw lead'),
  flute('Sine flute'),
  pluck('Pluck');

  final String label;
  const LeadSound(this.label);
}

/// Các lớp nhạc cụ có thể bật/tắt theo từng đoạn của bài.
enum Layer {
  drums('Trống'),
  bass('Bass'),
  chords('Hợp âm'),
  melody('Giai điệu');

  final String _label;
  String get label => tr(_label);
  const Layer(this._label);
}

/// Automation cho cả đoạn: bộ lọc quét dần từ đầu tới cuối đoạn.
enum SectionAuto {
  none('Không', 'Đoạn chơi bình thường.'),
  filterOpen('Lọc mở dần', 'Low-pass mở từ ~250 Hz lên trọn dải: tiếng “bí” rồi sáng dần — chuẩn cho Intro, Build-up.'),
  filterClose('Lọc đóng dần', 'Low-pass đóng dần về ~250 Hz: nhạc tối và xa dần — hợp với Outro, Breakdown.'),
  highPassRise('Cắt trầm dần', 'High-pass leo từ 20 Hz lên ~1 kHz: bass và kick mỏng dần, tạo cảm giác “hút” trước Drop.');

  final String _label;
  String get label => tr(_label);
  final String _tip;
  String get tip => tr(_tip);
  const SectionAuto(this._label, this._tip);
}

/// Thời gian delay theo nốt nhạc (tính bằng phách).
enum DelayTime {
  eighth('1/8', 0.5),
  dotted('1/8 chấm', 0.75),
  quarter('1/4', 1.0);

  final String _label;
  String get label => tr(_label);
  final double beats;
  const DelayTime(this._label, this.beats);
}

/// Tên kênh dùng cho mixer (6 kênh trống + bass + hợp âm + giai điệu).
const bassTrack = 'bass';
const chordTrack = 'chords';
const melodyTrack = 'melody';
String trackKey(DrumSound d) => d.name;

/// Một pattern: 1 ô nhịp trống/bass/giai điệu, lặp trên vòng hợp âm 1–4 ô nhịp.
class Pattern {
  static const steps = 16;
  static const bassRows = 8; // bậc 1..8 tính từ nốt gốc của hợp âm
  static const melodyRows = 10; // bậc âm giai tính từ chủ âm (1 quãng tám rưỡi)
  static const maxChords = 4;

  String name;
  final Map<DrumSound, List<double>> drums;

  /// Bass: -1 = nghỉ, 0..7 = bậc tính từ nốt gốc của hợp âm đang chơi (0 = nốt gốc, 7 = gốc cao).
  final List<int> bass;

  /// Nhịp đánh hợp âm: true = đánh hợp âm ở bước này (ngân tới lần đánh kế tiếp).
  final List<bool> chordHits;

  /// Giai điệu: -1 = nghỉ, 0..9 = bậc âm giai tính từ chủ âm.
  final List<int> melody;

  /// Vòng hợp âm: bậc 0..6 (I..VII), mỗi hợp âm 1 ô nhịp.
  final List<int> progression;

  Pattern({
    this.name = 'A',
    Map<DrumSound, List<double>>? drums,
    List<int>? bass,
    List<bool>? chordHits,
    List<int>? melody,
    List<int>? progression,
  }) : drums = drums ?? {for (final d in DrumSound.values) d: List.filled(steps, 0.0)},
       bass = bass ?? List.filled(steps, -1),
       chordHits = chordHits ?? List.filled(steps, false),
       melody = melody ?? List.filled(steps, -1),
       progression = progression ?? [0];

  /// Số ô nhịp của một vòng pattern (= số hợp âm).
  int get bars => progression.isEmpty ? 1 : progression.length;

  int chordAt(int bar) => progression.isEmpty ? 0 : progression[bar % progression.length];

  bool get isEmpty =>
      bass.every((b) => b < 0) &&
      melody.every((m) => m < 0) &&
      !chordHits.contains(true) &&
      drums.values.every((r) => r.every((v) => v <= 0));

  Pattern copy({String? name}) => Pattern.fromJson(toJson())..name = name ?? this.name;

  Map<String, dynamic> toJson() => {
    'name': name,
    'drums': {for (final e in drums.entries) e.key.name: e.value},
    'bass': bass,
    'chordHits': [for (final h in chordHits) h ? 1 : 0],
    'melody': melody,
    'progression': progression,
  };

  factory Pattern.fromJson(Map<String, dynamic> j) {
    final drums = {for (final d in DrumSound.values) d: List.filled(steps, 0.0)};
    (j['drums'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
      final d = DrumSound.values.where((e) => e.name == k).firstOrNull;
      if (d == null) return;
      final list = (v as List).map((e) => (e as num).toDouble()).toList();
      for (var i = 0; i < steps && i < list.length; i++) {
        drums[d]![i] = list[i];
      }
    });
    List<int> ints(String key, int max) {
      final out = List.filled(steps, -1);
      final src = (j[key] as List?) ?? const [];
      for (var i = 0; i < steps && i < src.length; i++) {
        out[i] = (src[i] as num).toInt().clamp(-1, max - 1);
      }
      return out;
    }

    final hits = List.filled(steps, false);
    final h = (j['chordHits'] as List?) ?? const [];
    for (var i = 0; i < steps && i < h.length; i++) {
      hits[i] = (h[i] as num) != 0;
    }
    final prog = [
      for (final d in (j['progression'] as List?) ?? const [0]) (d as num).toInt().clamp(0, 6),
    ];
    return Pattern(
      name: j['name'] as String? ?? 'A',
      drums: drums,
      bass: ints('bass', bassRows),
      chordHits: hits,
      melody: ints('melody', melodyRows),
      progression: prog.isEmpty ? [0] : prog.take(maxChords).toList(),
    );
  }
}

/// Một đoạn trong bài: chơi pattern nào, bao nhiêu ô nhịp, lớp nào bật.
class SongSection {
  String label;
  int pattern;
  int bars;
  final Set<Layer> layers;

  /// Automation bộ lọc trên cả đoạn.
  SectionAuto auto;

  /// Thêm tiếng riser (noise quét lên) ở tối đa 4 ô nhịp cuối đoạn.
  bool riser;

  SongSection({required this.label, this.pattern = 0, this.bars = 8, Set<Layer>? layers, this.auto = SectionAuto.none, this.riser = false})
    : layers = layers ?? {...Layer.values};

  SongSection copy() => SongSection(label: label, pattern: pattern, bars: bars, layers: {...layers}, auto: auto, riser: riser);

  bool get hasFx => auto != SectionAuto.none || riser;

  Map<String, dynamic> toJson() => {
    'label': label,
    'pattern': pattern,
    'bars': bars,
    'layers': layers.map((e) => e.name).toList(),
    'auto': auto.name,
    'riser': riser,
  };

  factory SongSection.fromJson(Map<String, dynamic> j) => SongSection(
    label: j['label'] as String? ?? tr('Đoạn'),
    pattern: (j['pattern'] as num?)?.toInt() ?? 0,
    bars: ((j['bars'] as num?)?.toInt() ?? 8).clamp(1, 64),
    layers: {for (final n in (j['layers'] as List?) ?? Layer.values.map((e) => e.name)) ...Layer.values.where((e) => e.name == n)},
    auto: SectionAuto.values.where((e) => e.name == j['auto']).firstOrNull ?? SectionAuto.none,
    riser: j['riser'] as bool? ?? false,
  );

  /// Gợi ý pattern & lớp nhạc cụ cho từng loại đoạn (dùng khi áp mẫu bố cục).
  static SongSection forName(String name, int bars, {required int patternCount}) {
    final hi = patternCount > 1 ? 1 : 0;
    final (pattern, layers) = switch (name) {
      'Intro' => (0, {Layer.chords, Layer.melody}),
      'Verse' || 'A' => (0, {Layer.drums, Layer.bass, Layer.chords}),
      'Pre-chorus' => (0, {Layer.drums, Layer.bass, Layer.chords, Layer.melody}),
      'Build-up' => (hi, {Layer.drums, Layer.chords}),
      'Chorus' || 'Hook' || 'Drop' || 'B' => (hi, {...Layer.values}),
      'Bridge' || 'Breakdown' => (0, {Layer.chords, Layer.melody}),
      'Outro' => (0, {Layer.drums, Layer.chords}),
      _ => (0, {...Layer.values}),
    };
    final auto = switch (name) {
      'Intro' || 'Build-up' => SectionAuto.filterOpen,
      'Outro' => SectionAuto.filterClose,
      _ => SectionAuto.none,
    };
    return SongSection(label: name, pattern: pattern, bars: bars, layers: layers, auto: auto, riser: name == 'Build-up');
  }
}

/// Một beat/bài hát: nhiều pattern (A, B, C, D) + bố cục bài + mixer.
class Beat {
  static const steps = Pattern.steps;
  static const bassRows = Pattern.bassRows;
  static const maxPatterns = 4;

  String name;
  double bpm;
  double swing;
  final List<Pattern> patterns;
  int current;
  final List<SongSection> song;
  int keyRoot; // 0 = C … 11 = B
  bool minor;
  bool chord7;
  BassSound bassSound;
  ChordSound chordSound;
  LeadSound leadSound;

  /// Sidechain: mức “nhún” của bass & hợp âm mỗi khi kick đánh (0 = tắt, 1 = tụt hẳn).
  double sidechain;

  /// Lượng gửi vào reverb của giai điệu và hợp âm (0..1).
  double leadReverb;
  double chordReverb;

  /// Lượng gửi vào delay của giai điệu (0..1) và thời gian delay theo nốt.
  double leadDelay;
  DelayTime delayTime;
  final Map<String, double> volume;
  final Set<String> muted;
  DateTime savedAt;

  Beat({
    String? name,
    this.bpm = 120,
    this.swing = 0,
    List<Pattern>? patterns,
    this.current = 0,
    List<SongSection>? song,
    this.keyRoot = 9,
    this.minor = true,
    this.chord7 = false,
    this.bassSound = BassSound.sub808,
    this.chordSound = ChordSound.keys,
    this.leadSound = LeadSound.bell,
    this.sidechain = 0.35,
    this.leadReverb = 0.3,
    this.chordReverb = 0.15,
    this.leadDelay = 0.2,
    this.delayTime = DelayTime.dotted,
    Map<String, double>? volume,
    Set<String>? muted,
    DateTime? savedAt,
  }) : name = name ?? tr('Beat mới'),
       patterns = patterns ?? [Pattern()],
       song = song ?? [],
       volume = volume ?? {},
       muted = muted ?? {},
       savedAt = savedAt ?? DateTime.now();

  /// Pattern đang chỉnh.
  Pattern get pattern => patterns[current.clamp(0, patterns.length - 1)];
  Map<DrumSound, List<double>> get drums => pattern.drums;
  List<int> get bass => pattern.bass;

  double vol(String track) => volume[track] ?? 0.8;

  bool get isEmpty => patterns.every((p) => p.isEmpty);

  ScaleType get scale => minor ? scales[1] : scales[0];
  List<int> get scaleSteps => scale.steps;

  /// Số nửa cung của bậc [degree] (có thể > 6: lên quãng tám).
  int degreeSemis(int degree) => scaleSteps[degree % 7] + 12 * (degree ~/ 7);

  /// Nốt MIDI của hàng bass [row] khi đang chơi hợp âm bậc [chordDegree].
  int bassMidi(int row, {int chordDegree = 0}) {
    var m = 36 + keyRoot + degreeSemis(chordDegree + row);
    // Hợp âm bậc cao (V, VI, VII) hạ 1 quãng tám để bass không bị “lơ lửng”.
    if (degreeSemis(chordDegree) >= 7) m -= 12;
    return m;
  }

  /// Nốt MIDI của hàng giai điệu [row] (bậc tính từ chủ âm, quãng 4–5).
  int melodyMidi(int row) => 60 + keyRoot - (keyRoot >= 6 ? 12 : 0) + degreeSemis(row);

  /// Các nốt của hợp âm bậc [degree], xếp gọn trong khoảng E3–F4 (voice leading đơn giản).
  List<int> chordMidis(int degree) {
    final tones = [0, 2, 4, if (chord7) 6];
    final out = <int>[];
    for (final t in tones) {
      var n = 48 + keyRoot + degreeSemis(degree + t);
      while (n < 52) {
        n += 12;
      }
      while (n > 65 + (chord7 ? 2 : 0)) {
        n -= 12;
      }
      out.add(n);
    }
    out.sort();
    return out;
  }

  List<DiatonicChord> get chords => diatonicChords(keyRoot, scale, sevenths: chord7);
  String chordName(int degree) => chords[degree % 7].name;
  String chordRoman(int degree) => chords[degree % 7].roman;

  /// Tổng số ô nhịp của bài.
  int get songBars => song.fold(0, (a, s) => a + s.bars);

  Beat copy() => Beat.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'v': 2,
    'name': name,
    'bpm': bpm,
    'swing': swing,
    'patterns': patterns.map((p) => p.toJson()).toList(),
    'current': current,
    'song': song.map((s) => s.toJson()).toList(),
    'key': keyRoot,
    'minor': minor,
    'chord7': chord7,
    'bassSound': bassSound.name,
    'chordSound': chordSound.name,
    'leadSound': leadSound.name,
    'fx': {
      'sidechain': sidechain,
      'leadReverb': leadReverb,
      'chordReverb': chordReverb,
      'leadDelay': leadDelay,
      'delayTime': delayTime.name,
    },
    'volume': volume,
    'muted': muted.toList(),
    'savedAt': savedAt.toIso8601String(),
  };

  factory Beat.fromJson(Map<String, dynamic> j) {
    // Bản cũ (v1) chỉ có một pattern: drums/bass ở cấp ngoài cùng.
    final patterns = j['patterns'] is List
        ? [for (final p in j['patterns'] as List) Pattern.fromJson(p as Map<String, dynamic>)]
        : [
            Pattern.fromJson({'name': 'A', 'drums': j['drums'], 'bass': j['bass']}),
          ];
    if (patterns.isEmpty) patterns.add(Pattern());
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) => values.where((e) => e.name == name).firstOrNull ?? fallback;
    final fx = (j['fx'] as Map<String, dynamic>?) ?? const {};
    double fxv(String k, double d) => ((fx[k] as num?)?.toDouble() ?? d).clamp(0, 1).toDouble();
    final songSections = [for (final s in (j['song'] as List?) ?? const []) SongSection.fromJson(s as Map<String, dynamic>)]
      ..removeWhere((s) => s.pattern >= patterns.length);
    return Beat(
      name: j['name'] as String? ?? 'Beat',
      bpm: (j['bpm'] as num?)?.toDouble() ?? 120,
      swing: (j['swing'] as num?)?.toDouble() ?? 0,
      patterns: patterns.take(maxPatterns).toList(),
      current: ((j['current'] as num?)?.toInt() ?? 0).clamp(0, patterns.length - 1),
      song: songSections,
      keyRoot: (j['key'] as num?)?.toInt() ?? 9,
      minor: j['minor'] as bool? ?? true,
      chord7: j['chord7'] as bool? ?? false,
      bassSound: pick(BassSound.values, j['bassSound'], BassSound.sub808),
      chordSound: pick(ChordSound.values, j['chordSound'], ChordSound.keys),
      leadSound: pick(LeadSound.values, j['leadSound'], LeadSound.bell),
      sidechain: fxv('sidechain', 0.35),
      leadReverb: fxv('leadReverb', 0.3),
      chordReverb: fxv('chordReverb', 0.15),
      leadDelay: fxv('leadDelay', 0.2),
      delayTime: pick(DelayTime.values, fx['delayTime'], DelayTime.dotted),
      volume: {for (final e in ((j['volume'] as Map<String, dynamic>?) ?? {}).entries) e.key: (e.value as num).toDouble()},
      muted: {...((j['muted'] as List?) ?? const []).cast<String>()},
      savedAt: DateTime.tryParse(j['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
