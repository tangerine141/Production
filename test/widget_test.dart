import 'package:flutter_test/flutter_test.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/services/music_theory.dart';
import 'package:music_production_academy/tools/compressor_tool.dart';

void main() {
  test('Mọi câu hỏi quiz có đáp án hợp lệ', () {
    for (final (_, lesson) in allLessons()) {
      expect(lesson.quiz, isNotEmpty, reason: lesson.id);
      expect(lesson.practice, isNotEmpty, reason: lesson.id);
      for (final q in lesson.quiz) {
        expect(q.answer, inInclusiveRange(0, q.options.length - 1), reason: q.question);
      }
    }
  });

  test('ID bài học là duy nhất', () {
    final ids = allLessons().map((e) => e.$2.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('Hợp âm trong giọng C trưởng', () {
    final c = diatonicChords(0, scales[0]);
    expect(c.map((e) => e.name).toList(), ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'Bdim']);
    expect(c.map((e) => e.roman).toList(), ['I', 'ii', 'iii', 'IV', 'V', 'vi', 'vii°']);
  });

  test('Tần số nốt', () {
    expect(midiToFreq(69), closeTo(440, 1e-9));
    expect(midiToFreq(57), closeTo(220, 1e-9));
    expect(midiToFreq(33), closeTo(55, 1e-9));
  });

  test('Compressor khớp ví dụ trong bài', () {
    final p = CompParams()
      ..threshold = -20
      ..ratio = 4;
    expect(p.staticOut(-8), closeTo(-17, 1e-9));
  });

  test('EQ peak có đúng gain tại tần số trung tâm', () {
    final f = Biquad.peak(1000, 9, q: 1.4);
    expect(f.magnitudeDb(1000), closeTo(9, 0.05));
  });

  test('WAV header hợp lệ', () {
    final w = encodeWav(drum(DrumSound.kick));
    expect(String.fromCharCodes(w.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(w.sublist(8, 12)), 'WAVE');
  });
}
