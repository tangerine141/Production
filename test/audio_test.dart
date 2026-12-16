import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/tools/compressor_tool.dart';

/// Kiểm tra tín hiệu hợp lệ: không NaN/Infinity, không vượt full scale, không im lặng.
void expectHealthy(Float32List s, String name) {
  var peak = 0.0;
  for (final v in s) {
    expect(v.isFinite, isTrue, reason: '$name có giá trị không hợp lệ');
    peak = math.max(peak, v.abs());
  }
  expect(peak, lessThanOrEqualTo(1.0), reason: '$name bị clip (peak $peak)');
  expect(peak, greaterThan(0.05), reason: '$name gần như im lặng (peak $peak)');
}

/// Ước lượng tần số cơ bản bằng số lần cắt qua 0.
double zeroCrossFreq(Float32List s, {int from = 0, int? to}) {
  to ??= s.length;
  var n = 0;
  for (var i = from + 1; i < to; i++) {
    if (s[i - 1] < 0 && s[i] >= 0) n++;
  }
  return n / ((to - from) / kSampleRate);
}

double rms(Float32List s) => math.sqrt(s.fold<double>(0, (a, v) => a + v * v) / s.length);

const presets = {
  'sub_bass': SynthPatch(wave: Wave.sine, amp: Adsr(attack: 0.005, decay: 0.1, sustain: 1, release: 0.08), cutoff: 20000),
  'pluck': SynthPatch(
    wave: Wave.saw,
    unison: 2,
    detuneCents: 10,
    cutoff: 400,
    resonance: 2,
    filterEnvAmount: 4,
    amp: Adsr(attack: 0.001, decay: 0.4, sustain: 0, release: 0.2),
  ),
  'supersaw': SynthPatch(wave: Wave.saw, unison: 7, detuneCents: 25, cutoff: 8000, amp: Adsr(attack: 0.005, sustain: 1, release: 0.25)),
  'pad': SynthPatch(
    wave: Wave.saw,
    unison: 4,
    detuneCents: 14,
    cutoff: 1500,
    resonance: 0.9,
    amp: Adsr(attack: 0.8, decay: 0.5, sustain: 0.8, release: 1.5),
  ),
  'acid_reso8': SynthPatch(
    wave: Wave.saw,
    cutoff: 300,
    resonance: 8,
    filterEnvAmount: 3.5,
    amp: Adsr(attack: 0.001, decay: 0.25, sustain: 0.6, release: 0.1),
  ),
  'square_bass': SynthPatch(
    wave: Wave.square,
    cutoff: 600,
    resonance: 1.5,
    filterEnvAmount: 2,
    amp: Adsr(attack: 0.002, decay: 0.25, sustain: 0.5, release: 0.1),
  ),
};

void main() {
  final sampleDir = Platform.environment['AUDIO_SAMPLE_DIR'];
  void save(String name, Float32List s) {
    if (sampleDir == null) return;
    File('$sampleDir/$name.wav').writeAsBytesSync(encodeWav(s));
  }

  test('Sine A4 phát đúng 440 Hz', () {
    final s = renderNotes([440], const SynthPatch(wave: Wave.sine, cutoff: 20000), hold: 1);
    expectHealthy(s, 'sine');
    expect(zeroCrossFreq(s, from: 2000, to: 30000), closeTo(440, 3));
  });

  test('Mọi dạng sóng: đúng cao độ, không clip', () {
    for (final w in Wave.values) {
      final s = renderNotes([220], SynthPatch(wave: w, cutoff: 20000), hold: 0.6);
      expectHealthy(s, w.name);
      expect(zeroCrossFreq(s, from: 2000, to: 20000), closeTo(220, 6), reason: w.name);
    }
  });

  test('Preset synth (kể cả resonance cao) ổn định', () {
    for (final e in presets.entries) {
      for (final midi in [36, 48, 60, 72, 84]) {
        final s = renderNotes([midiToFreq(midi)], e.value, hold: 0.5);
        expectHealthy(s, '${e.key}@$midi');
      }
      save('synth_${e.key}', renderNotes([midiToFreq(e.key.contains('bass') || e.key.contains('acid') ? 36 : 57)], e.value, hold: 0.8));
    }
  });

  test('Hợp âm 5 nốt + unison 7 không clip', () {
    final s = renderNotes([57, 60, 64, 67, 71].map(midiToFreq).toList(), presets['supersaw']!, hold: 1);
    expectHealthy(s, 'chord');
    save('chord_supersaw_am9', s);
  });

  test('Âm thanh trống hợp lệ và đúng đặc tính tần số', () {
    for (final d in DrumSound.values) {
      final s = drum(d);
      expectHealthy(s, d.name);
      save('drum_${d.name}', s);
    }
    // Kick là âm trầm, hi-hat là âm cao.
    expect(zeroCrossFreq(drum(DrumSound.kick), from: 2000, to: 15000), lessThan(120));
    expect(zeroCrossFreq(drum(DrumSound.closedHat)), greaterThan(3000));
  });

  test('Vòng trống 1 ô nhịp có độ dài đúng theo BPM', () {
    const bpm = 120.0;
    final step = 60 / bpm / 4 * kSampleRate;
    final buf = Float32List((step * 16).round());
    for (var i = 0; i < 16; i++) {
      final p = (i * step).round();
      if (i % 4 == 0) mixInto(buf, drum(DrumSound.kick), p, 0.9);
      if (i % 8 == 4) mixInto(buf, drum(DrumSound.clap), p, 0.55);
      if (i % 4 == 2) mixInto(buf, drum(DrumSound.openHat), p, 0.3);
      mixInto(buf, drum(DrumSound.closedHat), p, 0.2);
    }
    for (var i = 0; i < buf.length; i++) {
      buf[i] = (2 / math.pi) * math.atan(buf[i] * 1.4);
    }
    expect(buf.length / kSampleRate, closeTo(2.0, 0.001)); // 120 BPM → 2 giây/ô nhịp
    expectHealthy(buf, 'loop');
    save('loop_house_120bpm', Float32List.fromList([...buf, ...buf, ...buf, ...buf]));
  });

  test('EQ peak +12 dB làm tăng năng lượng đúng dải', () {
    final noise = pinkNoise(2);
    final boosted = Float32List.fromList(noise);
    Biquad.peak(1000, 12, q: 1.4).processBuffer(boosted);
    for (final v in boosted) {
      expect(v.isFinite, isTrue);
    }
    // Lọc thông dải quanh 1 kHz để so năng lượng.
    Float32List band(Float32List x) {
      final y = Float32List.fromList(x);
      Biquad.highPass(700).processBuffer(y);
      Biquad.lowPass(1400).processBuffer(y);
      return y;
    }

    final gainDb = gainToDb(rms(band(boosted)) / rms(band(noise)));
    expect(gainDb, inInclusiveRange(7.0, 12.5));
  });

  test('Compressor giảm dải động, attack chậm giữ transient', () {
    final hits = Float32List(kSampleRate);
    mixInto(hits, drum(DrumSound.snare), 0, 1);
    mixInto(hits, drum(DrumSound.snare), kSampleRate ~/ 2, 0.25);
    final fast = CompParams()
      ..threshold = -24
      ..ratio = 8
      ..attackMs = 0.3
      ..releaseMs = 120;
    final slow = CompParams()
      ..threshold = -24
      ..ratio = 8
      ..attackMs = 30
      ..releaseMs = 120;
    final a = fast.processAudio(hits), b = slow.processAudio(hits);
    double peak(Float32List s, int from, int to) => s.sublist(from, to).fold(0.0, (m, v) => math.max(m, v.abs()));
    // Attack nhanh bóp đỉnh mạnh hơn attack chậm.
    expect(peak(a, 0, 2000), lessThan(peak(b, 0, 2000)));
    // Khoảng cách giữa tiếng to và tiếng nhỏ bị thu hẹp.
    final before = gainToDb(peak(hits, 0, 4000) / peak(hits, kSampleRate ~/ 2, kSampleRate ~/ 2 + 4000));
    final after = gainToDb(peak(a, 0, 4000) / peak(a, kSampleRate ~/ 2, kSampleRate ~/ 2 + 4000));
    expect(after, lessThan(before - 3));
    save('snare_dry', hits);
    save('snare_comp_fast_attack', a);
    save('snare_comp_slow_attack', b);
  });
}
