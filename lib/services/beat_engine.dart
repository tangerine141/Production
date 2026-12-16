import 'dart:math' as math;
import 'dart:typed_data';

import '../models/beat.dart';
import 'dsp.dart';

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

  /// Vị trí (giây) của bước [i], đã tính swing (bước lẻ bị đẩy trễ).
  static double stepTime(Beat b, int i) => (i + (i.isOdd ? b.swing * 0.5 : 0)) * stepSec(b);

  /// Độ dài (số bước) của nốt bass ở bước [i]: kéo tới nốt kế tiếp, tối đa 4 bước.
  static int bassLength(Beat b, int i) {
    var n = 1;
    while (n < 4 && b.bass[(i + n) % Beat.steps] < 0 && i + n < Beat.steps) {
      n++;
    }
    return n;
  }

  static final Map<String, Float32List> _bassCache = {};

  /// Một nốt bass đã dựng sẵn (có cache).
  static Float32List bassNote(BassSound sound, int midi, double seconds) {
    final key = '${sound.name}:$midi:${seconds.toStringAsFixed(3)}';
    if (_bassCache.length > 256) _bassCache.clear();
    return _bassCache.putIfAbsent(key, () => _renderBass(sound, midi, seconds));
  }

  static Float32List _renderBass(BassSound sound, int midi, double hold) {
    final f = midiToFreq(midi);
    switch (sound) {
      case BassSound.sub808:
        // Sine có “pitch drop” ở đầu nốt + bão hòa nhẹ — tiếng 808 kinh điển.
        final rel = 0.06;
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

  /// Dựng 1 ô nhịp (16 bước). Phần đuôi âm thanh vòng về đầu để lặp liền mạch.
  static Float32List renderBar(Beat b) {
    final step = stepSec(b);
    final len = (step * Beat.steps * kSampleRate).round();
    final buf = Float32List(len);
    for (final d in DrumSound.values) {
      final k = trackKey(d);
      if (b.muted.contains(k)) continue;
      final sample = drum(d);
      final g = _drumGain[d]! * b.vol(k) / 0.8;
      for (var i = 0; i < Beat.steps; i++) {
        final v = b.drums[d]![i];
        if (v <= 0) continue;
        mixInto(buf, sample, (stepTime(b, i) * kSampleRate).round(), v * g);
      }
    }
    if (!b.muted.contains(bassTrack)) {
      final g = 0.55 * b.vol(bassTrack) / 0.8;
      for (var i = 0; i < Beat.steps; i++) {
        final row = b.bass[i];
        if (row < 0) continue;
        final hold = bassLength(b, i) * step * 0.92;
        mixInto(buf, bassNote(b.bassSound, b.bassMidi(row), hold), (stepTime(b, i) * kSampleRate).round(), g);
      }
    }
    // Limiter mềm để tránh clipping.
    for (var i = 0; i < buf.length; i++) {
      buf[i] = (2 / math.pi) * math.atan(buf[i] * 1.4);
    }
    return buf;
  }

  /// Dựng [bars] ô nhịp liên tiếp (file loop chuẩn, độ dài chính xác theo BPM).
  static Float32List render(Beat b, {int bars = 1}) {
    final bar = renderBar(b);
    if (bars == 1) return bar;
    final out = Float32List(bar.length * bars);
    for (var i = 0; i < bars; i++) {
      out.setAll(i * bar.length, bar);
    }
    return out;
  }

  static Uint8List exportWav(Beat b, {int bars = 4}) => encodeWav(render(b, bars: bars));

  // =================================================================
  // MIDI (Standard MIDI File, format 1): track tempo, track trống (kênh 10), track bass.
  static const ppq = 96;
  static const _gmDrum = {
    DrumSound.kick: 36,
    DrumSound.snare: 38,
    DrumSound.clap: 39,
    DrumSound.closedHat: 42,
    DrumSound.openHat: 46,
    DrumSound.perc: 37,
  };

  static int _tick(Beat b, int bar, int i) => bar * Beat.steps * (ppq ~/ 4) + ((i + (i.isOdd ? b.swing * 0.5 : 0)) * (ppq ~/ 4)).round();

  static Uint8List exportMidi(Beat b, {int bars = 4}) {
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
    const stepTicks = ppq ~/ 4;
    for (var bar = 0; bar < bars; bar++) {
      for (final d in DrumSound.values) {
        if (b.muted.contains(trackKey(d))) continue;
        for (var i = 0; i < Beat.steps; i++) {
          final v = b.drums[d]![i];
          if (v <= 0) continue;
          final t = _tick(b, bar, i);
          final vel = (v * 110 * b.vol(trackKey(d)) / 0.8).round().clamp(1, 127);
          drums
            ..add(_Ev(t, [0x99, _gmDrum[d]!, vel]))
            ..add(_Ev(t + stepTicks ~/ 2, [0x89, _gmDrum[d]!, 0]));
        }
      }
      if (!b.muted.contains(bassTrack)) {
        for (var i = 0; i < Beat.steps; i++) {
          final row = b.bass[i];
          if (row < 0) continue;
          final t = _tick(b, bar, i);
          final note = b.bassMidi(row);
          bass
            ..add(_Ev(t, [0x90, note, 100]))
            ..add(_Ev(t + bassLength(b, i) * stepTicks - 2, [0x80, note, 0]));
        }
      }
    }
    final out = BytesBuilder()
      ..add(_text('MThd', raw: true))
      ..add(_u32(6))
      ..add([0, 1, 0, 3, ppq >> 8, ppq & 0xFF]);
    for (final tr in [tempoTrack, drums, bass]) {
      out.add(_track(tr));
    }
    return out.toBytes();
  }

  static List<int> _track(List<_Ev> evs) {
    // Sắp theo thời gian; note-off trước note-on khi trùng thời điểm.
    evs.sort((a, b) {
      final c = a.tick.compareTo(b.tick);
      if (c != 0) return c;
      return _isOff(a).compareTo(_isOff(b)) * -1;
    });
    final data = <int>[];
    var last = 0;
    for (final e in evs) {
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

  static String fileName(Beat b, String ext) {
    final base = asciiName(b.name).replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    return '${base.isEmpty ? 'beat' : base}_${b.bpm.round()}bpm.$ext';
  }
}

class _Ev {
  final int tick;
  final List<int> bytes;
  _Ev(this.tick, this.bytes);
}
