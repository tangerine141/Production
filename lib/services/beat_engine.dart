import 'dart:math' as math;
import 'dart:typed_data';

import '../models/beat.dart';
import 'dsp.dart';

/// Một ô nhịp sẽ được phát: pattern nào, ô thứ mấy trong vòng hợp âm, lớp nào bật.
class BarPlay {
  final Pattern pattern;
  final int bar; // vị trí trong vòng hợp âm
  final Set<Layer> layers;
  final int section; // chỉ số đoạn trong bài (-1 = không thuộc bài)
  const BarPlay(this.pattern, this.bar, this.layers, {this.section = -1});
}

/// Dựng âm thanh và xuất file cho [Beat].
abstract final class BeatEngine {
  static const _drumGain = {
    DrumSound.kick: 0.9,
    DrumSound.snare: 0.6,
    DrumSound.clap: 0.55,
    DrumSound.closedHat: 0.35,
    DrumSound.openHat: 0.3,
    DrumSound.perc: 0.35,
  };

  static double stepSec(Beat b) => 60 / b.bpm / 4;
  static double barSec(Beat b) => 60 / b.bpm * 4;
  static int barSamples(Beat b) => (barSec(b) * kSampleRate).round();

  /// Vị trí (giây) của bước [i] trong ô nhịp, đã tính swing (bước lẻ bị đẩy trễ).
  static double stepTime(Beat b, int i) => (i + (i.isOdd ? b.swing * 0.5 : 0)) * stepSec(b);

  /// Độ dài (số bước) của nốt ở bước [i] trong [line]: kéo tới nốt kế tiếp, tối đa [max] bước, dừng ở cuối ô nhịp.
  static int noteLength(List<int> line, int i, {int max = 4}) {
    var n = 1;
    while (n < max && i + n < Pattern.steps && line[i + n] < 0) {
      n++;
    }
    return n;
  }

  /// Giữ tương thích: độ dài nốt bass của pattern đang chỉnh.
  static int bassLength(Beat b, int i) => noteLength(b.bass, i);

  /// Hợp âm đánh ở bước [i] ngân tới lần đánh kế tiếp (hoặc hết ô nhịp).
  static int chordLength(Pattern p, int i) {
    var n = 1;
    while (i + n < Pattern.steps && !p.chordHits[i + n]) {
      n++;
    }
    return n;
  }

  // ---------------------------------------------------------------- âm sắc
  static final Map<String, Float32List> _cache = {};

  static Float32List _cached(String key, Float32List Function() make) {
    if (_cache.length > 512) _cache.clear();
    return _cache.putIfAbsent(key, make);
  }

  /// Một nốt bass đã dựng sẵn (có cache).
  static Float32List bassNote(BassSound sound, int midi, double seconds) =>
      _cached('b:${sound.name}:$midi:${seconds.toStringAsFixed(3)}', () => _renderBass(sound, midi, seconds));

  static Float32List chordNote(ChordSound sound, List<int> notes, double seconds) =>
      _cached('c:${sound.name}:${notes.join(',')}:${seconds.toStringAsFixed(3)}', () {
        final patch = switch (sound) {
          ChordSound.keys => const SynthPatch(
            wave: Wave.triangle,
            cutoff: 3500,
            amp: Adsr(attack: 0.004, decay: 0.9, sustain: 0.35, release: 0.25),
          ),
          ChordSound.pad => const SynthPatch(
            wave: Wave.saw,
            unison: 3,
            detuneCents: 12,
            cutoff: 1400,
            resonance: 0.8,
            amp: Adsr(attack: 0.25, decay: 0.4, sustain: 0.85, release: 0.6),
          ),
          ChordSound.pluck => const SynthPatch(
            wave: Wave.saw,
            unison: 2,
            detuneCents: 8,
            cutoff: 600,
            resonance: 1.4,
            filterEnvAmount: 3.5,
            filterEnv: Adsr(attack: 0.001, decay: 0.25, sustain: 0, release: 0.15),
            amp: Adsr(attack: 0.001, decay: 0.35, sustain: 0.1, release: 0.15),
          ),
          ChordSound.stab => const SynthPatch(
            wave: Wave.saw,
            unison: 3,
            detuneCents: 15,
            cutoff: 1200,
            resonance: 1.2,
            filterEnvAmount: 2.5,
            filterEnv: Adsr(attack: 0.001, decay: 0.12, sustain: 0, release: 0.08),
            amp: Adsr(attack: 0.002, decay: 0.15, sustain: 0.0, release: 0.08),
          ),
        };
        final hold = sound == ChordSound.stab ? math.min(seconds, 0.22) : seconds;
        return renderNotes([for (final n in notes) midiToFreq(n)], patch, hold: hold);
      });

  static Float32List leadNote(LeadSound sound, int midi, double seconds) =>
      _cached('l:${sound.name}:$midi:${seconds.toStringAsFixed(3)}', () {
        final f = midiToFreq(midi);
        if (sound == LeadSound.bell) {
          // Chuông FM đơn giản: sine điều chế bởi sine tỉ lệ 3.5, tắt dần.
          final n = ((seconds + 0.6) * kSampleRate).round();
          final out = Float32List(n);
          for (var i = 0; i < n; i++) {
            final t = i / kSampleRate;
            final env = math.min(1.0, t / 0.002) * math.exp(-t * 3.2);
            final mod = math.sin(2 * math.pi * f * 3.5 * t) * 2.2 * math.exp(-t * 6);
            out[i] = math.sin(2 * math.pi * f * t + mod) * env;
          }
          normalize(out, peakDb: -3);
          return out;
        }
        final patch = switch (sound) {
          LeadSound.saw => const SynthPatch(
            wave: Wave.saw,
            unison: 2,
            detuneCents: 10,
            cutoff: 3000,
            amp: Adsr(attack: 0.005, decay: 0.2, sustain: 0.7, release: 0.12),
          ),
          LeadSound.flute => const SynthPatch(
            wave: Wave.sine,
            cutoff: 20000,
            amp: Adsr(attack: 0.04, decay: 0.2, sustain: 0.8, release: 0.15),
          ),
          _ => const SynthPatch(
            wave: Wave.square,
            cutoff: 900,
            filterEnvAmount: 3,
            filterEnv: Adsr(attack: 0.001, decay: 0.2, sustain: 0, release: 0.1),
            amp: Adsr(attack: 0.001, decay: 0.3, sustain: 0.15, release: 0.12),
          ),
        };
        return renderNotes([f], patch, hold: seconds);
      });

  static Float32List _renderBass(BassSound sound, int midi, double hold) {
    final f = midiToFreq(midi);
    switch (sound) {
      case BassSound.sub808:
        // Sine có “pitch drop” ở đầu nốt + bão hòa nhẹ — tiếng 808 kinh điển.
        const rel = 0.06;
        final n = ((hold + rel) * kSampleRate).round();
        final out = Float32List(n);
        var phase = 0.0;
        for (var i = 0; i < n; i++) {
          final t = i / kSampleRate;
          final freq = f * (1 + 1.2 * math.exp(-t * 45));
          phase += freq / kSampleRate;
          final env =
              math.min(1.0, t / 0.002) * (t < hold ? math.exp(-t * 1.2) : math.exp(-hold * 1.2) * math.max(0, 1 - (t - hold) / rel));
          final x = math.sin(2 * math.pi * phase) * 1.6;
          out[i] = (x / (1 + x.abs())) * env;
        }
        normalize(out, peakDb: -3);
        return out;
      case BassSound.pluck:
        return renderNotes(
          [f],
          const SynthPatch(
            wave: Wave.saw,
            cutoff: 300,
            resonance: 1.2,
            filterEnvAmount: 3,
            filterEnv: Adsr(attack: 0.001, decay: 0.18, sustain: 0, release: 0.1),
            amp: Adsr(attack: 0.002, decay: 0.3, sustain: 0.3, release: 0.06),
          ),
          hold: hold,
        );
      case BassSound.acid:
        return renderNotes(
          [f],
          const SynthPatch(
            wave: Wave.saw,
            cutoff: 350,
            resonance: 7,
            filterEnvAmount: 3.5,
            filterEnv: Adsr(attack: 0.001, decay: 0.16, sustain: 0, release: 0.08),
            amp: Adsr(attack: 0.002, decay: 0.2, sustain: 0.7, release: 0.05),
          ),
          hold: hold,
        );
      case BassSound.reese:
        return renderNotes(
          [f],
          const SynthPatch(
            wave: Wave.saw,
            unison: 2,
            detuneCents: 18,
            cutoff: 900,
            resonance: 0.9,
            amp: Adsr(attack: 0.005, decay: 0.2, sustain: 0.9, release: 0.08),
          ),
          hold: hold,
        );
    }
  }

  // ---------------------------------------------------------------- kế hoạch phát
  /// [bars] ô nhịp của pattern [p] (mặc định: pattern đang chỉnh), lặp vòng hợp âm.
  static List<BarPlay> patternPlan(Beat b, {Pattern? p, int? bars}) {
    final pat = p ?? b.pattern;
    return [
      for (var i = 0; i < (bars ?? pat.bars); i++) BarPlay(pat, i % pat.bars, {...Layer.values}),
    ];
  }

  /// Toàn bộ bài theo các đoạn.
  static List<BarPlay> songPlan(Beat b) => [
    for (var s = 0; s < b.song.length; s++)
      for (var i = 0; i < b.song[s].bars; i++)
        BarPlay(b.patterns[b.song[s].pattern.clamp(0, b.patterns.length - 1)], i, b.song[s].layers, section: s),
  ];

  /// Riêng đoạn [s] của bài (để nghe lặp khi chỉnh).
  static List<BarPlay> sectionPlan(Beat b, int s) => songPlan(b).where((p) => p.section == s).toList();

  static bool _on(Beat b, BarPlay play, Layer layer, String track) => play.layers.contains(layer) && !b.muted.contains(track);

  /// Trộn nguồn vào buffer; [wrap] = phần đuôi quay về đầu (dùng cho vòng lặp).
  static void _mix(Float32List dst, Float32List src, int start, double gain, bool wrap) {
    for (var i = 0; i < src.length; i++) {
      var j = start + i;
      if (j >= dst.length) {
        if (!wrap) return;
        j %= dst.length;
      }
      dst[j] += src[i] * gain;
    }
  }

  static void _renderBar(Beat b, BarPlay play, _Buses bus, int offset, bool wrap) {
    final p = play.pattern;
    final step = stepSec(b);
    int at(int i) => offset + (stepTime(b, i) * kSampleRate).round();
    // Trống (bus khô). Kick còn là nguồn kích sidechain.
    if (play.layers.contains(Layer.drums)) {
      for (final d in DrumSound.values) {
        final k = trackKey(d);
        if (b.muted.contains(k)) continue;
        final sample = drum(d);
        final g = _drumGain[d]! * b.vol(k) / 0.8;
        for (var i = 0; i < Pattern.steps; i++) {
          final v = p.drums[d]![i];
          if (v <= 0) continue;
          _mix(bus.dry, sample, at(i), v * g, wrap);
          if (d == DrumSound.kick) bus.kicks.add((at(i), v));
        }
      }
    }
    final chordDeg = p.chordAt(play.bar);
    // Bass đi theo nốt gốc của hợp âm (bus sidechain).
    if (_on(b, play, Layer.bass, bassTrack)) {
      final g = 0.55 * b.vol(bassTrack) / 0.8;
      for (var i = 0; i < Pattern.steps; i++) {
        final row = p.bass[i];
        if (row < 0) continue;
        final hold = noteLength(p.bass, i) * step * 0.92;
        _mix(bus.duck, bassNote(b.bassSound, b.bassMidi(row, chordDegree: chordDeg), hold), at(i), g, wrap);
      }
    }
    // Hợp âm (bus sidechain + gửi reverb)
    if (_on(b, play, Layer.chords, chordTrack)) {
      final g = 0.32 * b.vol(chordTrack) / 0.8;
      final notes = b.chordMidis(chordDeg);
      for (var i = 0; i < Pattern.steps; i++) {
        if (!p.chordHits[i]) continue;
        final hold = chordLength(p, i) * step * 0.95;
        final note = chordNote(b.chordSound, notes, hold);
        _mix(bus.duck, note, at(i), g, wrap);
        if (b.chordReverb > 0) _mix(bus.reverb, note, at(i), g * b.chordReverb, wrap);
      }
    }
    // Giai điệu (bus khô + gửi reverb/delay)
    if (_on(b, play, Layer.melody, melodyTrack)) {
      final g = 0.3 * b.vol(melodyTrack) / 0.8;
      for (var i = 0; i < Pattern.steps; i++) {
        final row = p.melody[i];
        if (row < 0) continue;
        final hold = noteLength(p.melody, i, max: 8) * step * 0.9;
        final note = leadNote(b.leadSound, b.melodyMidi(row), hold);
        _mix(bus.dry, note, at(i), g, wrap);
        if (b.leadReverb > 0) _mix(bus.reverb, note, at(i), g * b.leadReverb, wrap);
        if (b.leadDelay > 0) _mix(bus.delay, note, at(i), g * b.leadDelay, wrap);
      }
    }
  }

  static void _limit(Float32List buf) {
    for (var i = 0; i < buf.length; i++) {
      buf[i] = (2 / math.pi) * math.atan(buf[i] * 1.4);
    }
  }

  // ---------------------------------------------------------------- hiệu ứng
  /// Đường “nhún” sidechain: hệ số âm lượng (0..1) cho từng mẫu, tụt khi kick đánh rồi hồi lại trong ~nửa phách.
  static Float32List sidechainCurve(Beat b, List<(int, double)> kicks, int length, {bool wrap = true}) {
    final env = Float32List(length)..fillRange(0, length, 1);
    if (b.sidechain <= 0 || kicks.isEmpty) return env;
    final attack = (0.004 * kSampleRate).round();
    final release = (60 / b.bpm * 0.55 * kSampleRate).round();
    for (final (pos, vel) in kicks) {
      final depth = b.sidechain * math.min(1.0, vel);
      for (var k = 0; k < attack + release; k++) {
        var j = pos + k;
        if (j >= length) {
          if (!wrap) break;
          j %= length;
        }
        final double g;
        if (k < attack) {
          g = 1 - depth * (k / attack);
        } else {
          final t = (k - attack) / release;
          g = 1 - depth * (1 - math.pow(t, 0.7).toDouble());
        }
        if (g < env[j]) env[j] = g;
      }
    }
    return env;
  }

  /// Chạy hiệu ứng có “đuôi” trên [input]. Với vòng lặp chạy 2 lượt để đuôi của vòng trước tràn sang đầu vòng.
  static Float32List _runFx(Float32List input, double Function(double) process, bool loop) {
    if (loop) {
      for (var i = 0; i < input.length; i++) {
        process(input[i]);
      }
    }
    final out = Float32List(input.length);
    for (var i = 0; i < input.length; i++) {
      out[i] = process(input[i]);
    }
    return out;
  }

  /// Tần số cắt (Hz) của automation [auto] tại tiến độ [t] (0..1) trong đoạn.
  static double autoCutoff(SectionAuto auto, double t) => switch (auto) {
    SectionAuto.filterOpen => 250 * math.pow(18000 / 250, math.pow(t, 1.4)).toDouble(),
    SectionAuto.filterClose => 250 * math.pow(18000 / 250, math.pow(1 - t, 1.4)).toDouble(),
    SectionAuto.highPassRise => 20 * math.pow(1000 / 20, t * t).toDouble(),
    SectionAuto.none => 0,
  };

  /// Áp automation bộ lọc của từng đoạn lên bản mix và thêm riser.
  static void _automate(Beat b, List<BarPlay> plan, Float32List mix, int bar) {
    var start = 0;
    while (start < plan.length) {
      final sec = plan[start].section;
      var end = start;
      while (end < plan.length && plan[end].section == sec) {
        end++;
      }
      if (sec >= 0 && sec < b.song.length) {
        final s = b.song[sec];
        final int a = start * bar, z = math.min(mix.length, end * bar), n = z - a;
        if (s.auto != SectionAuto.none && n > 0) {
          final lp = s.auto == SectionAuto.highPassRise ? null : Biquad.lowPass(18000, q: 1.1);
          final hp = s.auto == SectionAuto.highPassRise ? Biquad.highPass(20, q: 0.9) : null;
          for (var i = a; i < z; i++) {
            if ((i - a) % 32 == 0) {
              final f = autoCutoff(s.auto, (i - a) / n);
              lp?.setLowPass(f, q: 1.1);
              hp?.setHighPass(f, q: 0.9);
            }
            mix[i] = (lp ?? hp)!.process(mix[i]);
          }
        }
        if (s.riser && n > 0) {
          final int rb = math.min(4, end - start) * bar;
          final int r0 = z - math.min(rb, n);
          final f = Biquad.lowPass(400, q: 2.5);
          final rnd = math.Random(sec + 7);
          final len = z - r0;
          for (var i = r0; i < z; i++) {
            final t = (i - r0) / len;
            if ((i - r0) % 32 == 0) f.setLowPass(400 * math.pow(30, t).toDouble(), q: 2.5);
            mix[i] += f.process(rnd.nextDouble() * 2 - 1) * 0.22 * t * t;
          }
        }
      }
      start = end;
    }
  }

  /// Dựng một danh sách ô nhịp. [loop] = độ dài đúng bằng số ô nhịp, đuôi vòng về đầu;
  /// ngược lại thêm 2 giây đuôi cho reverb/release rồi fade.
  static Float32List renderPlan(Beat b, List<BarPlay> plan, {bool loop = true}) {
    final bar = barSamples(b);
    final tail = loop ? 0 : 2 * kSampleRate;
    final bus = _Buses(math.max(1, plan.length * bar + tail));
    for (var i = 0; i < plan.length; i++) {
      _renderBar(b, plan[i], bus, i * bar, loop);
    }
    final mix = bus.dry;
    // Sidechain: bass + hợp âm nhún theo kick.
    final env = sidechainCurve(b, bus.kicks, mix.length, wrap: loop);
    for (var i = 0; i < mix.length; i++) {
      mix[i] += bus.duck[i] * env[i];
    }
    // Delay (vọng theo nốt) rồi reverb; tiếng vọng cũng được gửi nhẹ vào reverb.
    if (b.leadDelay > 0) {
      final d = Delay(60 / b.bpm * b.delayTime.beats, feedback: 0.42);
      final wet = _runFx(bus.delay, d.process, loop);
      for (var i = 0; i < mix.length; i++) {
        mix[i] += wet[i] * 0.8;
        bus.reverb[i] += wet[i] * 0.25;
      }
    }
    if (b.leadReverb > 0 || b.chordReverb > 0) {
      final r = Reverb(size: 0.82);
      final wet = _runFx(bus.reverb, r.process, loop);
      for (var i = 0; i < mix.length; i++) {
        mix[i] += wet[i] * 0.9;
      }
    }
    _automate(b, plan, mix, bar);
    _limit(mix);
    if (!loop) {
      // Fade nhẹ phần đuôi để tránh click.
      final n = math.min(tail, mix.length);
      for (var i = 0; i < n; i++) {
        mix[mix.length - 1 - i] *= i / n;
      }
    }
    return mix;
  }

  /// Vòng lặp của pattern đang chỉnh (độ dài = số hợp âm × 1 ô nhịp).
  static Float32List renderLoop(Beat b, {Pattern? p}) => renderPlan(b, patternPlan(b, p: p));

  /// 1 ô nhịp đầu của pattern đang chỉnh (giữ cho tương thích).
  static Float32List renderBar(Beat b) => renderPlan(b, patternPlan(b, bars: 1));

  /// Dựng [bars] ô nhịp pattern liên tiếp (file loop chuẩn, độ dài chính xác theo BPM).
  static Float32List render(Beat b, {int bars = 1}) => renderPlan(b, patternPlan(b, bars: bars));

  static Float32List renderSong(Beat b) => renderPlan(b, songPlan(b), loop: false);

  // Các bản một tham số để chạy được ở luồng nền (xem runInBackground).
  static Float32List renderSection((Beat, int) job) => renderPlan(job.$1, sectionPlan(job.$1, job.$2));
  static Float32List renderOnce((Beat, List<BarPlay>) job) => renderPlan(job.$1, job.$2, loop: false);
  static Uint8List exportWavJob((Beat, int, bool) job) => exportWav(job.$1, bars: job.$2, song: job.$3);

  static Uint8List exportWav(Beat b, {int bars = 4, bool song = false}) => encodeWav(song ? renderSong(b) : render(b, bars: bars));

  // =================================================================
  // MIDI (Standard MIDI File, format 1): tempo, trống (kênh 10), bass, hợp âm, giai điệu.
  static const ppq = 96;
  static const _gmDrum = {
    DrumSound.kick: 36,
    DrumSound.snare: 38,
    DrumSound.clap: 39,
    DrumSound.closedHat: 42,
    DrumSound.openHat: 46,
    DrumSound.perc: 37,
  };
  static const _chordProgram = {ChordSound.keys: 4, ChordSound.pad: 89, ChordSound.pluck: 46, ChordSound.stab: 62};
  static const _leadProgram = {LeadSound.bell: 10, LeadSound.saw: 81, LeadSound.flute: 73, LeadSound.pluck: 46};

  static int _tick(Beat b, int bar, int i) => bar * Pattern.steps * (ppq ~/ 4) + ((i + (i.isOdd ? b.swing * 0.5 : 0)) * (ppq ~/ 4)).round();

  static Uint8List exportMidi(Beat b, {int bars = 4, bool song = false}) =>
      midiFromPlan(b, song ? songPlan(b) : patternPlan(b, bars: bars));

  static Uint8List midiFromPlan(Beat b, List<BarPlay> plan) {
    final tempoTrack = <_Ev>[
      _Ev(0, [0xFF, 0x03, ..._text(b.name)]),
      _Ev(0, [0xFF, 0x51, 0x03, ..._u24((60000000 / b.bpm).round())]),
      _Ev(0, [0xFF, 0x58, 0x04, 4, 2, 24, 8]),
    ];
    final drums = <_Ev>[
      _Ev(0, [0xFF, 0x03, ..._text('Drums')]),
    ];
    final bass = <_Ev>[
      _Ev(0, [0xFF, 0x03, ..._text('Bass')]),
      _Ev(0, [0xC0, 38]), // GM: Synth Bass 1
    ];
    final chords = <_Ev>[
      _Ev(0, [0xFF, 0x03, ..._text('Chords')]),
      _Ev(0, [0xC1, _chordProgram[b.chordSound]!]),
    ];
    final melody = <_Ev>[
      _Ev(0, [0xFF, 0x03, ..._text('Melody')]),
      _Ev(0, [0xC2, _leadProgram[b.leadSound]!]),
      _Ev(0, [0xB2, 91, (b.leadReverb * 127).round()]), // CC91 = reverb send
    ];
    chords.add(_Ev(0, [0xB1, 91, (b.chordReverb * 127).round()]));
    const stepTicks = ppq ~/ 4;
    for (var bar = 0; bar < plan.length; bar++) {
      final play = plan[bar];
      final p = play.pattern;
      final chordDeg = p.chordAt(play.bar);
      if (play.layers.contains(Layer.drums)) {
        for (final d in DrumSound.values) {
          if (b.muted.contains(trackKey(d))) continue;
          for (var i = 0; i < Pattern.steps; i++) {
            final v = p.drums[d]![i];
            if (v <= 0) continue;
            final t = _tick(b, bar, i);
            final vel = (v * 110 * b.vol(trackKey(d)) / 0.8).round().clamp(1, 127);
            drums
              ..add(_Ev(t, [0x99, _gmDrum[d]!, vel]))
              ..add(_Ev(t + stepTicks ~/ 2, [0x89, _gmDrum[d]!, 0]));
          }
        }
      }
      if (_on(b, play, Layer.bass, bassTrack)) {
        for (var i = 0; i < Pattern.steps; i++) {
          final row = p.bass[i];
          if (row < 0) continue;
          final t = _tick(b, bar, i);
          final note = b.bassMidi(row, chordDegree: chordDeg);
          bass
            ..add(_Ev(t, [0x90, note, 100]))
            ..add(_Ev(t + noteLength(p.bass, i) * stepTicks - 2, [0x80, note, 0]));
        }
      }
      if (_on(b, play, Layer.chords, chordTrack)) {
        for (var i = 0; i < Pattern.steps; i++) {
          if (!p.chordHits[i]) continue;
          final t = _tick(b, bar, i);
          final len = chordLength(p, i) * stepTicks - 2;
          for (final n in b.chordMidis(chordDeg)) {
            chords
              ..add(_Ev(t, [0x91, n, 85]))
              ..add(_Ev(t + len, [0x81, n, 0]));
          }
        }
      }
      if (_on(b, play, Layer.melody, melodyTrack)) {
        for (var i = 0; i < Pattern.steps; i++) {
          final row = p.melody[i];
          if (row < 0) continue;
          final t = _tick(b, bar, i);
          final note = b.melodyMidi(row);
          melody
            ..add(_Ev(t, [0x92, note, 95]))
            ..add(_Ev(t + noteLength(p.melody, i, max: 8) * stepTicks - 2, [0x82, note, 0]));
        }
      }
    }
    // Automation lọc → CC74 (Brightness/cutoff) trên bass, hợp âm, giai điệu; 4 điểm mỗi ô nhịp.
    final barTicks = Pattern.steps * stepTicks;
    var automated = false;
    for (var bar = 0; bar < plan.length; bar++) {
      final sec = plan[bar].section;
      final auto = sec >= 0 && sec < b.song.length ? b.song[sec].auto : SectionAuto.none;
      final lowPass = auto == SectionAuto.filterOpen || auto == SectionAuto.filterClose;
      if (!lowPass) {
        if (automated) {
          for (final (ch, tr) in [(0, bass), (1, chords), (2, melody)]) {
            tr.add(_Ev(bar * barTicks, [0xB0 | ch, 74, 127]));
          }
          automated = false;
        }
        continue;
      }
      automated = true;
      var first = bar, last = bar;
      while (first > 0 && plan[first - 1].section == sec) {
        first--;
      }
      while (last + 1 < plan.length && plan[last + 1].section == sec) {
        last++;
      }
      final total = (last - first + 1) * 4;
      for (var q = 0; q < 4; q++) {
        final t = ((bar - first) * 4 + q) / total;
        final f = autoCutoff(auto, t);
        final v = (127 * math.log(f / 250) / math.log(18000 / 250)).round().clamp(0, 127);
        for (final (ch, tr) in [(0, bass), (1, chords), (2, melody)]) {
          tr.add(_Ev(bar * barTicks + q * barTicks ~/ 4, [0xB0 | ch, 74, v]));
        }
      }
    }
    final out = BytesBuilder()
      ..add(_text('MThd', raw: true))
      ..add(_u32(6))
      ..add([0, 1, 0, 5, ppq >> 8, ppq & 0xFF]);
    for (final tr in [tempoTrack, drums, bass, chords, melody]) {
      out.add(_track(tr));
    }
    return out.toBytes();
  }

  static List<int> _track(List<_Ev> evs) {
    // Sắp theo thời gian; note-off trước note-on khi trùng thời điểm (sort ổn định nhờ chỉ số gốc).
    final indexed = [for (var i = 0; i < evs.length; i++) (i, evs[i])];
    indexed.sort((a, b) {
      final c = a.$2.tick.compareTo(b.$2.tick);
      if (c != 0) return c;
      final o = _isOff(b.$2).compareTo(_isOff(a.$2));
      return o != 0 ? o : a.$1.compareTo(b.$1);
    });
    final data = <int>[];
    var last = 0;
    for (final (_, e) in indexed) {
      data
        ..addAll(_vlq(e.tick - last))
        ..addAll(e.bytes);
      last = e.tick;
    }
    data.addAll([0, 0xFF, 0x2F, 0]);
    return [..._text('MTrk', raw: true), ..._u32(data.length), ...data];
  }

  static int _isOff(_Ev e) => (e.bytes[0] & 0xF0) == 0x80 ? 1 : 0;

  static List<int> _vlq(int v) {
    final bytes = [v & 0x7F];
    v >>= 7;
    while (v > 0) {
      bytes.insert(0, (v & 0x7F) | 0x80);
      v >>= 7;
    }
    return bytes;
  }

  static List<int> _u32(int v) => [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];
  static List<int> _u24(int v) => [(v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

  /// Meta text: độ dài + byte (ASCII, bỏ dấu tiếng Việt cho an toàn với DAW cũ).
  static List<int> _text(String s, {bool raw = false}) {
    final b = asciiName(s).codeUnits;
    return raw ? b : [..._vlq(b.length), ...b];
  }

  /// Bỏ dấu tiếng Việt, chỉ giữ ký tự ASCII (dùng cho tên file và tên track MIDI).
  static String asciiName(String s) {
    const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final sb = StringBuffer();
    for (final ch in s.runes.map(String.fromCharCode)) {
      final lower = ch.toLowerCase();
      final i = from.indexOf(lower);
      if (i >= 0) {
        sb.write(ch == lower ? to[i] : to[i].toUpperCase());
      } else if (ch.codeUnitAt(0) < 128) {
        sb.write(ch);
      }
    }
    return sb.toString();
  }

  static String fileName(Beat b, String ext, {bool song = false}) {
    final base = asciiName(b.name).replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    return '${base.isEmpty ? 'beat' : base}${song ? '_full' : ''}_${b.bpm.round()}bpm.$ext';
  }

  // =================================================================
  /// Gợi ý giai điệu: nhịp điệu mẫu + nốt ưu tiên nốt trong hợp âm đầu, đi liền bậc.
  static List<int> suggestMelody(Beat b, Pattern p, math.Random rnd) {
    const rhythms = [
      'x.x.x...x.x.x...',
      'x..x..x.x..x..x.',
      'x...x.x.x...x...',
      '..x.x..x..x.x...',
      'x.x...x.x.x.x...',
      'x..x....x..x.x..',
    ];
    final rhythm = rhythms[rnd.nextInt(rhythms.length)];
    final c = p.chordAt(0);
    // Các bậc thuộc hợp âm đầu, quy về khoảng 0..9.
    final chordTones = <int>{
      for (final t in [0, 2, 4, 7, 9]) (c + t) % 7,
      for (final t in [0, 2, 4]) (c + t) % 7 + 7,
    }.where((d) => d < Pattern.melodyRows).toList()..sort();
    final out = List.filled(Pattern.steps, -1);
    var cur = chordTones[rnd.nextInt(chordTones.length)];
    var count = 0;
    for (var i = 0; i < Pattern.steps; i++) {
      if (rhythm[i] != 'x') continue;
      final strong = i % 4 == 0;
      if (count > 0) {
        if (strong) {
          // Phách mạnh: nhảy tới nốt hợp âm gần nhất.
          chordTones.sort((a, b2) => (a - cur).abs().compareTo((b2 - cur).abs()));
          cur = chordTones[rnd.nextInt(math.min(2, chordTones.length))];
        } else {
          cur = (cur + (rnd.nextBool() ? 1 : -1) * (rnd.nextInt(3) == 0 ? 2 : 1)).clamp(0, Pattern.melodyRows - 1);
        }
      }
      out[i] = cur;
      count++;
    }
    return out;
  }
}

/// Các bus trộn: khô, bị sidechain, gửi reverb, gửi delay; cùng vị trí các nhát kick.
class _Buses {
  final Float32List dry, duck, reverb, delay;
  final kicks = <(int, double)>[];
  _Buses(int n) : dry = Float32List(n), duck = Float32List(n), reverb = Float32List(n), delay = Float32List(n);
}

class _Ev {
  final int tick;
  final List<int> bytes;
  _Ev(this.tick, this.bytes);
}
