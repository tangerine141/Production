import 'package:material_ui/material_ui.dart';

import '../services/dsp.dart';
import 'beat.dart';

/// Nhóm dòng nhạc lớn.
enum GenreFamily {
  pop('Pop & V-pop', Icons.mic_external_on_rounded, Color(0xFFEC4899)),
  indie('Indie & Rock', Icons.electric_bolt_rounded, Color(0xFF8B5CF6)),
  rnb('R&B, Soul & Funk', Icons.nightlife_rounded, Color(0xFFF59E0B)),
  hiphop('Hip-hop', Icons.speaker_rounded, Color(0xFFEF4444)),
  electronic('Electronic', Icons.equalizer_rounded, Color(0xFF06B6D4)),
  world('Latin, Afro & World', Icons.public_rounded, Color(0xFF22C55E));

  final String label;
  final IconData icon;
  final Color color;
  const GenreFamily(this.label, this.icon, this.color);
}

/// Beat mẫu cho một dòng nhạc: dựng được thành [Beat] để mở trong Beat Studio.
///
/// Chuỗi 16 ký tự cho mỗi bước: trống 'x' = mạnh, 'o' = nhẹ, '.' = tắt;
/// bass '0'..'7' = bậc tính từ nốt gốc của hợp âm; giai điệu '0'..'9' = bậc âm giai; hợp âm 'x' = đánh.
class BeatRecipe {
  final int bpm;
  final double swing;
  final int key; // 0 = C … 11 = B
  final bool minor;
  final bool chord7;
  final List<int> progression;
  final String chords;
  final ChordSound chordSound;
  final String bass;
  final BassSound bassSound;
  final String melody;
  final LeadSound lead;
  final Map<DrumSound, String> drums;

  /// Trống cho pattern B (điệp khúc/drop). Thiếu = dùng lại trống của A.
  final Map<DrumSound, String>? drumsB;

  /// Giai điệu cho pattern B. Thiếu = dùng lại của A.
  final String? melodyB;
  final double sidechain, reverb, chordReverb, delay;
  final DelayTime delayTime;

  const BeatRecipe({
    required this.bpm,
    this.swing = 0,
    required this.key,
    required this.minor,
    this.chord7 = false,
    required this.progression,
    required this.chords,
    required this.chordSound,
    required this.bass,
    required this.bassSound,
    this.melody = '................',
    this.lead = LeadSound.bell,
    required this.drums,
    this.drumsB,
    this.melodyB,
    this.sidechain = 0.2,
    this.reverb = 0.3,
    this.chordReverb = 0.15,
    this.delay = 0.15,
    this.delayTime = DelayTime.dotted,
  });

  static void _fill(Pattern p, Map<DrumSound, String> drums, String bass, String chords, String melody) {
    for (final d in DrumSound.values) {
      final row = drums[d] ?? '................';
      for (var i = 0; i < Pattern.steps; i++) {
        p.drums[d]![i] = switch (row[i]) {
          'x' => 1.0,
          'o' => 0.55,
          _ => 0.0,
        };
      }
    }
    for (var i = 0; i < Pattern.steps; i++) {
      p.bass[i] = int.tryParse(bass[i]) ?? -1;
      p.chordHits[i] = chords[i] == 'x';
      p.melody[i] = int.tryParse(melody[i]) ?? -1;
    }
  }

  /// Dựng beat: pattern A (verse), pattern B (điệp khúc) và bố cục bài theo [arrangement].
  Beat toBeat(String name, List<(String, int)> arrangement) {
    final b = Beat(
      name: name,
      bpm: bpm.toDouble(),
      swing: swing,
      keyRoot: key,
      minor: minor,
      chord7: chord7,
      bassSound: bassSound,
      chordSound: chordSound,
      leadSound: lead,
      sidechain: sidechain,
      leadReverb: reverb,
      chordReverb: chordReverb,
      leadDelay: delay,
      delayTime: delayTime,
    );
    final a = b.patterns.first;
    _fill(a, drums, bass, chords, melody);
    a.progression
      ..clear()
      ..addAll(progression);
    final pb = a.copy(name: 'B');
    _fill(pb, drumsB ?? drums, bass, chords, melodyB ?? melody);
    b.patterns.add(pb);
    b.song.addAll([for (final (s, bars) in arrangement) SongSection.forName(s, bars, patternCount: 2)]);
    return b;
  }
}

/// Hướng dẫn production cho một dòng nhạc (thường là sub-genre).
class GenreGuide {
  final String id;
  final String name;
  final GenreFamily family;

  /// Một câu mô tả “chất” của dòng nhạc.
  final String tagline;

  /// Nguồn gốc: nơi chốn, thời kỳ.
  final String origin;
  final (int, int) bpm;

  /// Cảm giác nhịp, giọng/không khí thường gặp.
  final String feel;

  /// 1 = dễ bắt đầu, 2 = vừa, 3 = khó.
  final int difficulty;

  /// Nghệ sĩ tiêu biểu để nghe tham khảo.
  final List<String> artists;
  final List<String> signature;
  final List<String> drums;
  final List<String> bass;
  final List<String> harmony;
  final List<String> melody;
  final List<String> sound;
  final List<String> mix;

  /// Bố cục điển hình: (tên đoạn, số ô nhịp).
  final List<(String, int)> arrangement;

  /// Công thức làm thử từng bước.
  final List<String> steps;
  final List<String> mistakes;
  final List<String> related;
  final BeatRecipe recipe;

  const GenreGuide({
    required this.id,
    required this.name,
    required this.family,
    required this.tagline,
    required this.origin,
    required this.bpm,
    required this.feel,
    required this.difficulty,
    required this.artists,
    required this.signature,
    required this.drums,
    required this.bass,
    required this.harmony,
    required this.melody,
    required this.sound,
    required this.mix,
    required this.arrangement,
    required this.steps,
    required this.mistakes,
    this.related = const [],
    required this.recipe,
  });

  String get bpmLabel => bpm.$1 == bpm.$2 ? '${bpm.$1} BPM' : '${bpm.$1}–${bpm.$2} BPM';

  int get songBars => arrangement.fold(0, (a, s) => a + s.$2);

  /// Thời lượng (giây) của bố cục điển hình ở BPM của beat mẫu.
  double get songSeconds => songBars * 4 * 60 / recipe.bpm;

  Beat toBeat() => recipe.toBeat(name, arrangement);

  /// Chuỗi tìm kiếm (không dấu, chữ thường).
  String get searchText => foldVietnamese([name, family.label, tagline, origin, feel, ...artists].join(' '));
}

/// Bỏ dấu tiếng Việt và về chữ thường — để tìm kiếm “shoegaze”, “neo soul”, “nhac buon”…
String foldVietnamese(String s) {
  const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
  const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  final sb = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final ch = String.fromCharCode(r);
    final i = from.indexOf(ch);
    sb.write(i >= 0 ? to[i] : (ch == '-' ? ' ' : ch));
  }
  return sb.toString();
}
