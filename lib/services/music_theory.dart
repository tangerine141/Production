import '../l10n/lang.dart';

/// Tiện ích lý thuyết âm nhạc: tên nốt, âm giai, hợp âm.
const noteNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
const noteNamesFlat = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'];
const solfege = ['Đô', 'Đô#', 'Rê', 'Rê#', 'Mi', 'Fa', 'Fa#', 'Sol', 'Sol#', 'La', 'La#', 'Si'];

String midiName(int midi) => '${noteNames[midi % 12]}${midi ~/ 12 - 1}';

bool isBlack(int midi) => const {1, 3, 6, 8, 10}.contains(midi % 12);

class ScaleType {
  final String name;
  final String _vi;
  String get vi => tr(_vi);
  final List<int> steps; // bán cung tính từ chủ âm
  /// Chỉ số (trong steps) của nốt đặc trưng cần tô sáng, nếu có.
  final int? characteristic;
  const ScaleType(this.name, this._vi, this.steps, {this.characteristic});
}

const scales = [
  ScaleType('Major (Ionian)', 'Trưởng', [0, 2, 4, 5, 7, 9, 11]),
  ScaleType('Natural minor (Aeolian)', 'Thứ tự nhiên', [0, 2, 3, 5, 7, 8, 10]),
  ScaleType('Harmonic minor', 'Thứ hòa âm', [0, 2, 3, 5, 7, 8, 11], characteristic: 6),
  ScaleType('Dorian', 'Dorian – thứ #6', [0, 2, 3, 5, 7, 9, 10], characteristic: 5),
  ScaleType('Phrygian', 'Phrygian – thứ b2', [0, 1, 3, 5, 7, 8, 10], characteristic: 1),
  ScaleType('Lydian', 'Lydian – trưởng #4', [0, 2, 4, 6, 7, 9, 11], characteristic: 3),
  ScaleType('Mixolydian', 'Mixolydian – trưởng b7', [0, 2, 4, 5, 7, 9, 10], characteristic: 6),
  ScaleType('Locrian', 'Locrian – b2 b5', [0, 1, 3, 5, 6, 8, 10], characteristic: 4),
  ScaleType('Major pentatonic', 'Ngũ cung trưởng', [0, 2, 4, 7, 9]),
  ScaleType('Minor pentatonic', 'Ngũ cung thứ', [0, 3, 5, 7, 10]),
  ScaleType('Blues', 'Blues', [0, 3, 5, 6, 7, 10], characteristic: 3),
];

class ChordType {
  final String symbol;
  final String _vi;
  String get vi => tr(_vi);
  final List<int> intervals;
  const ChordType(this.symbol, this._vi, this.intervals);
}

const chordTypes = [
  ChordType('', 'Trưởng', [0, 4, 7]),
  ChordType('m', 'Thứ', [0, 3, 7]),
  ChordType('dim', 'Giảm', [0, 3, 6]),
  ChordType('aug', 'Tăng', [0, 4, 8]),
  ChordType('sus2', 'Sus2', [0, 2, 7]),
  ChordType('sus4', 'Sus4', [0, 5, 7]),
  ChordType('maj7', 'Major 7', [0, 4, 7, 11]),
  ChordType('m7', 'Minor 7', [0, 3, 7, 10]),
  ChordType('7', 'Dominant 7', [0, 4, 7, 10]),
  ChordType('m7b5', 'Half-dim', [0, 3, 6, 10]),
  ChordType('add9', 'Add 9', [0, 4, 7, 14]),
  ChordType('maj9', 'Major 9', [0, 4, 7, 11, 14]),
  ChordType('m9', 'Minor 9', [0, 3, 7, 10, 14]),
];

class DiatonicChord {
  final int root; // pitch class
  final ChordType type;
  final String roman;
  final List<int> notes; // midi
  const DiatonicChord(this.root, this.type, this.roman, this.notes);
  String get name => '${noteNames[root]}${type.symbol}';
}

const _romans = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];

/// Tạo các hợp âm 3 hoặc 4 nốt từ âm giai 7 nốt.
List<DiatonicChord> diatonicChords(int tonic, ScaleType scale, {bool sevenths = false, int baseMidi = 60}) {
  if (scale.steps.length != 7) return [];
  final s = scale.steps;
  final res = <DiatonicChord>[];
  for (var i = 0; i < 7; i++) {
    final degrees = [0, 2, 4, if (sevenths) 6];
    final notes = <int>[];
    for (final d in degrees) {
      final idx = i + d;
      final semis = s[idx % 7] + 12 * (idx ~/ 7);
      notes.add(baseMidi + tonic + semis);
    }
    final ints = notes.map((n) => n - notes.first).toList();
    final type = chordTypes.firstWhere((c) => _listEq(c.intervals, ints), orElse: () => ChordType('?', '?', ints));
    final minorish = ints[1] == 3;
    var roman = _romans[i];
    if (minorish) roman = roman.toLowerCase();
    if (type.symbol == 'dim') roman = '$roman°';
    if (type.symbol == 'm7b5') roman = '$romanø7';
    if (type.symbol == 'aug') roman = '$roman+';
    if (sevenths && type.symbol == 'maj7') roman = '${roman}maj7';
    if (sevenths && (type.symbol == '7' || type.symbol == 'm7')) roman = '${roman}7';
    res.add(DiatonicChord((tonic + s[i]) % 12, type, roman, notes));
  }
  return res;
}

bool _listEq(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

const intervalNames = {
  0: 'Đồng âm',
  1: 'Quãng 2 thứ',
  2: 'Quãng 2 trưởng',
  3: 'Quãng 3 thứ',
  4: 'Quãng 3 trưởng',
  5: 'Quãng 4 đúng',
  6: 'Quãng 4 tăng / 5 giảm (tritone)',
  7: 'Quãng 5 đúng',
  8: 'Quãng 6 thứ',
  9: 'Quãng 6 trưởng',
  10: 'Quãng 7 thứ',
  11: 'Quãng 7 trưởng',
  12: 'Quãng 8',
};
