import 'dart:math' as math;
import 'dart:typed_data';

/// Các hàm xử lý tín hiệu đơn giản để tạo âm thanh ngay trong app
/// (không cần file mẫu). Tất cả mẫu là double trong khoảng [-1, 1].
const int kSampleRate = 44100;

/// Mã hóa mẫu mono thành WAV PCM 16-bit.
Uint8List encodeWav(Float32List samples, {int sampleRate = kSampleRate}) {
  final dataLen = samples.length * 2;
  final bytes = ByteData(44 + dataLen);
  void str(int off, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(off + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  bytes.setUint32(4, 36 + dataLen, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, 1, Endian.little); // mono
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  str(36, 'data');
  bytes.setUint32(40, dataLen, Endian.little);
  var off = 44;
  for (final s in samples) {
    final v = (s.clamp(-1.0, 1.0) * 32767).round();
    bytes.setInt16(off, v, Endian.little);
    off += 2;
  }
  return bytes.buffer.asUint8List();
}

double dbToGain(double db) => math.pow(10, db / 20).toDouble();
double gainToDb(double g) => g <= 0 ? -120 : 20 * math.log(g) / math.ln10;

/// Chuẩn hóa đỉnh về [peakDb] dBFS.
void normalize(Float32List s, {double peakDb = -1}) {
  var peak = 0.0;
  for (final v in s) {
    if (v.abs() > peak) peak = v.abs();
  }
  if (peak == 0) return;
  final g = dbToGain(peakDb) / peak;
  for (var i = 0; i < s.length; i++) {
    s[i] *= g;
  }
}

/// Bộ lọc biquad (theo RBJ Audio EQ Cookbook).
class Biquad {
  double b0 = 1, b1 = 0, b2 = 0, a1 = 0, a2 = 0;
  double _x1 = 0, _x2 = 0, _y1 = 0, _y2 = 0;

  Biquad.lowPass(double freq, {double q = 0.707, int sr = kSampleRate}) {
    setLowPass(freq, q: q, sr: sr);
  }

  Biquad.highPass(double freq, {double q = 0.707, int sr = kSampleRate}) {
    setHighPass(freq, q: q, sr: sr);
  }

  /// Đổi tần số cắt mà vẫn giữ trạng thái — dùng cho automation (filter sweep).
  void setLowPass(double freq, {double q = 0.707, int sr = kSampleRate}) {
    final w = 2 * math.pi * freq.clamp(10, sr * 0.45) / sr;
    final alpha = math.sin(w) / (2 * q);
    final c = math.cos(w);
    _set((1 - c) / 2, 1 - c, (1 - c) / 2, 1 + alpha, -2 * c, 1 - alpha);
  }

  void setHighPass(double freq, {double q = 0.707, int sr = kSampleRate}) {
    final w = 2 * math.pi * freq.clamp(10, sr * 0.45) / sr;
    final alpha = math.sin(w) / (2 * q);
    final c = math.cos(w);
    _set((1 + c) / 2, -(1 + c), (1 + c) / 2, 1 + alpha, -2 * c, 1 - alpha);
  }

  void reset() => _x1 = _x2 = _y1 = _y2 = 0;

  Biquad.peak(double freq, double gainDb, {double q = 1.0, int sr = kSampleRate}) {
    final a = math.pow(10, gainDb / 40).toDouble();
    final w = 2 * math.pi * freq / sr;
    final alpha = math.sin(w) / (2 * q);
    final c = math.cos(w);
    _set(1 + alpha * a, -2 * c, 1 - alpha * a, 1 + alpha / a, -2 * c, 1 - alpha / a);
  }

  void _set(double nb0, double nb1, double nb2, double na0, double na1, double na2) {
    b0 = nb0 / na0;
    b1 = nb1 / na0;
    b2 = nb2 / na0;
    a1 = na1 / na0;
    a2 = na2 / na0;
  }

  double process(double x) {
    final y = b0 * x + b1 * _x1 + b2 * _x2 - a1 * _y1 - a2 * _y2;
    _x2 = _x1;
    _x1 = x;
    _y2 = _y1;
    _y1 = y;
    return y;
  }

  void processBuffer(Float32List s) {
    for (var i = 0; i < s.length; i++) {
      s[i] = process(s[i]);
    }
  }

  /// Đáp ứng biên độ (dB) tại tần số f — dùng để vẽ đường cong EQ.
  double magnitudeDb(double f, {int sr = kSampleRate}) {
    final w = 2 * math.pi * f / sr;
    final cw = math.cos(w), sw = math.sin(w);
    final c2w = math.cos(2 * w), s2w = math.sin(2 * w);
    final nr = b0 + b1 * cw + b2 * c2w;
    final ni = -(b1 * sw + b2 * s2w);
    final dr = 1 + a1 * cw + a2 * c2w;
    final di = -(a1 * sw + a2 * s2w);
    final mag = math.sqrt((nr * nr + ni * ni) / (dr * dr + di * di));
    return gainToDb(mag);
  }
}

enum Wave { sine, triangle, saw, square }

extension WaveName on Wave {
  String get label => switch (this) {
    Wave.sine => 'Sine',
    Wave.triangle => 'Triangle',
    Wave.saw => 'Saw',
    Wave.square => 'Square',
  };
}

/// Giá trị dao động tại pha p (0..1). Saw/square dùng PolyBLEP để giảm aliasing.
double oscillator(Wave w, double p, double dt) {
  double blep(double t) {
    if (t < dt) {
      t /= dt;
      return t + t - t * t - 1;
    } else if (t > 1 - dt) {
      t = (t - 1) / dt;
      return t * t + t + t + 1;
    }
    return 0;
  }

  switch (w) {
    case Wave.sine:
      return math.sin(2 * math.pi * p);
    case Wave.triangle:
      return 1 - 4 * (p - 0.5).abs();
    case Wave.saw:
      return (2 * p - 1) - blep(p);
    case Wave.square:
      var v = p < 0.5 ? 1.0 : -1.0;
      v += blep(p);
      v -= blep((p + 0.5) % 1);
      return v;
  }
}

class Adsr {
  final double attack, decay, sustain, release;
  const Adsr({this.attack = 0.01, this.decay = 0.2, this.sustain = 0.7, this.release = 0.3});

  /// Giá trị bao (0..1) tại thời điểm t với nốt giữ trong [hold] giây.
  double at(double t, double hold) {
    double before(double t) {
      if (t < attack) return attack == 0 ? 1 : t / attack;
      if (t < attack + decay) {
        final k = (t - attack) / decay;
        return 1 - (1 - sustain) * k;
      }
      return sustain;
    }

    if (t < hold) return before(t);
    final lvl = before(hold);
    final r = t - hold;
    if (release <= 0 || r >= release) return 0;
    return lvl * (1 - r / release);
  }
}

/// Thông số cho synth subtractive nhỏ trong app.
class SynthPatch {
  final Wave wave;
  final Adsr amp;
  final double cutoff; // Hz
  final double resonance; // Q
  final double filterEnvAmount; // octaves
  final Adsr filterEnv;
  final int unison;
  final double detuneCents;

  const SynthPatch({
    this.wave = Wave.saw,
    this.amp = const Adsr(),
    this.cutoff = 2000,
    this.resonance = 0.707,
    this.filterEnvAmount = 0,
    this.filterEnv = const Adsr(attack: 0.001, decay: 0.3, sustain: 0, release: 0.2),
    this.unison = 1,
    this.detuneCents = 0,
  });

  SynthPatch copyWith({
    Wave? wave,
    Adsr? amp,
    double? cutoff,
    double? resonance,
    double? filterEnvAmount,
    int? unison,
    double? detuneCents,
  }) => SynthPatch(
    wave: wave ?? this.wave,
    amp: amp ?? this.amp,
    cutoff: cutoff ?? this.cutoff,
    resonance: resonance ?? this.resonance,
    filterEnvAmount: filterEnvAmount ?? this.filterEnvAmount,
    filterEnv: filterEnv,
    unison: unison ?? this.unison,
    detuneCents: detuneCents ?? this.detuneCents,
  );
}

double midiToFreq(num midi, {double a4 = 440}) => a4 * math.pow(2, (midi - 69) / 12);

/// Render một hoặc nhiều nốt (hợp âm) với patch.
Float32List renderNotes(List<double> freqs, SynthPatch patch, {double hold = 0.8}) {
  final total = hold + patch.amp.release + 0.02;
  final n = (total * kSampleRate).round();
  final out = Float32List(n);
  final voices = <double>[];
  for (final f in freqs) {
    final u = patch.unison.clamp(1, 7);
    for (var v = 0; v < u; v++) {
      final spread = u == 1 ? 0.0 : (v / (u - 1) - 0.5) * 2 * patch.detuneCents;
      voices.add(f * math.pow(2, spread / 1200));
    }
  }
  final rnd = math.Random(7);
  final phases = List<double>.generate(voices.length, (_) => voices.length > 1 ? rnd.nextDouble() : 0);
  final useFilter = patch.cutoff < 19000 || patch.filterEnvAmount != 0;
  // Bộ lọc được cập nhật theo khối 32 mẫu để mô phỏng filter envelope.
  Biquad filter = Biquad.lowPass(patch.cutoff.clamp(30, 18000), q: patch.resonance);
  for (var i = 0; i < n; i++) {
    final t = i / kSampleRate;
    if (useFilter && i % 32 == 0 && patch.filterEnvAmount != 0) {
      final env = patch.filterEnv.at(t, hold);
      final fc = (patch.cutoff * math.pow(2, patch.filterEnvAmount * env)).clamp(30.0, 18000.0);
      final nf = Biquad.lowPass(fc.toDouble(), q: patch.resonance);
      filter
        ..b0 = nf.b0
        ..b1 = nf.b1
        ..b2 = nf.b2
        ..a1 = nf.a1
        ..a2 = nf.a2;
    }
    var s = 0.0;
    for (var v = 0; v < voices.length; v++) {
      final dt = voices[v] / kSampleRate;
      s += oscillator(patch.wave, phases[v], dt);
      phases[v] += dt;
      if (phases[v] >= 1) phases[v] -= 1;
    }
    s /= math.sqrt(voices.length.toDouble());
    if (useFilter) s = filter.process(s);
    out[i] = s * patch.amp.at(t, hold);
  }
  normalize(out, peakDb: -3);
  return out;
}

/// ===== Trống tổng hợp =====
enum DrumSound { kick, snare, clap, closedHat, openHat, perc }

extension DrumName on DrumSound {
  String get label => switch (this) {
    DrumSound.kick => 'Kick',
    DrumSound.snare => 'Snare',
    DrumSound.clap => 'Clap',
    DrumSound.closedHat => 'Hi-hat',
    DrumSound.openHat => 'Open Hat',
    DrumSound.perc => 'Perc',
  };
}

final Map<DrumSound, Float32List> _drumCache = {};

Float32List drum(DrumSound d) => _drumCache.putIfAbsent(d, () => _renderDrum(d));

Float32List _renderDrum(DrumSound d) {
  final rnd = math.Random(d.index + 11);
  double noise() => rnd.nextDouble() * 2 - 1;
  switch (d) {
    case DrumSound.kick:
      final n = (0.5 * kSampleRate).round();
      final out = Float32List(n);
      var phase = 0.0;
      for (var i = 0; i < n; i++) {
        final t = i / kSampleRate;
        final f = 48 + 110 * math.exp(-t * 28);
        phase += f / kSampleRate;
        final body = math.sin(2 * math.pi * phase) * math.exp(-t * 6);
        final click = noise() * math.exp(-t * 400) * 0.3;
        out[i] = (body * 1.4 + click);
        out[i] = _softClip(out[i]);
      }
      return out;
    case DrumSound.snare:
      final n = (0.3 * kSampleRate).round();
      final out = Float32List(n);
      final hp = Biquad.highPass(1200);
      for (var i = 0; i < n; i++) {
        final t = i / kSampleRate;
        final tone = math.sin(2 * math.pi * 185 * t) * math.exp(-t * 30);
        final nz = hp.process(noise()) * math.exp(-t * 16);
        out[i] = tone * 0.6 + nz * 0.8;
      }
      normalize(out, peakDb: -2);
      return out;
    case DrumSound.clap:
      final n = (0.35 * kSampleRate).round();
      final out = Float32List(n);
      final bp = Biquad.peak(1500, 12, q: 1.2);
      final hp = Biquad.highPass(700);
      for (var i = 0; i < n; i++) {
        final t = i / kSampleRate;
        var env = 0.0;
        for (final o in [0.0, 0.011, 0.022]) {
          if (t >= o && t < o + 0.01) env = math.max(env, math.exp(-(t - o) * 180));
        }
        if (t >= 0.03) env = math.max(env, math.exp(-(t - 0.03) * 13));
        out[i] = hp.process(bp.process(noise())) * env;
      }
      normalize(out, peakDb: -3);
      return out;
    case DrumSound.closedHat:
    case DrumSound.openHat:
      final open = d == DrumSound.openHat;
      final n = ((open ? 0.45 : 0.08) * kSampleRate).round();
      final out = Float32List(n);
      final hp = Biquad.highPass(7000);
      final hp2 = Biquad.highPass(7000);
      // Kim loại: tổng các sóng vuông tần số không hài hòa + noise.
      const ratios = [2.0, 3.0, 4.16, 5.43, 6.79, 8.21];
      for (var i = 0; i < n; i++) {
        final t = i / kSampleRate;
        var m = 0.0;
        for (final r in ratios) {
          m += (math.sin(2 * math.pi * 40 * r * t * 10) >= 0 ? 1 : -1);
        }
        final s = m / ratios.length * 0.5 + noise() * 0.6;
        out[i] = hp2.process(hp.process(s)) * math.exp(-t * (open ? 8 : 60));
      }
      normalize(out, peakDb: open ? -6 : -7);
      return out;
    case DrumSound.perc:
      final n = (0.25 * kSampleRate).round();
      final out = Float32List(n);
      for (var i = 0; i < n; i++) {
        final t = i / kSampleRate;
        final f = 520 + 300 * math.exp(-t * 60);
        out[i] = math.sin(2 * math.pi * f * t) * math.exp(-t * 22) * 0.7;
      }
      return out;
  }
}

double _softClip(double x) => x / (1 + x.abs()) * 1.3;

/// Trộn một mẫu vào buffer tại vị trí [start] với độ lớn [gain].
void mixInto(Float32List dst, Float32List src, int start, double gain) {
  for (var i = 0; i < src.length; i++) {
    final j = start + i;
    if (j >= dst.length) {
      // Vòng lặp: phần đuôi quay về đầu để loop liền mạch.
      dst[j % dst.length] += src[i] * gain;
    } else {
      dst[j] += src[i] * gain;
    }
  }
}

/// Noise hồng (Paul Kellet) — dùng cho bài luyện tai EQ.
Float32List pinkNoise(double seconds, {int seed = 1}) {
  final n = (seconds * kSampleRate).round();
  final out = Float32List(n);
  final rnd = math.Random(seed);
  double b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
  for (var i = 0; i < n; i++) {
    final w = rnd.nextDouble() * 2 - 1;
    b0 = 0.99886 * b0 + w * 0.0555179;
    b1 = 0.99332 * b1 + w * 0.0750759;
    b2 = 0.96900 * b2 + w * 0.1538520;
    b3 = 0.86650 * b3 + w * 0.3104856;
    b4 = 0.55000 * b4 + w * 0.5329522;
    b5 = -0.7616 * b5 - w * 0.0168980;
    out[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362) * 0.11;
    b6 = w * 0.115926;
  }
  return out;
}

/// Áp fade in/out ngắn để tránh tiếng "click".
void fade(Float32List s, {double ms = 10}) {
  final n = math.min((ms / 1000 * kSampleRate).round(), s.length ~/ 2);
  for (var i = 0; i < n; i++) {
    final g = i / n;
    s[i] *= g;
    s[s.length - 1 - i] *= g;
  }
}

/// Reverb kiểu Schroeder/Freeverb (mono): 4 comb song song + 2 all-pass nối tiếp.
class Reverb {
  static const _combLen = [1116, 1188, 1277, 1356];
  static const _apLen = [556, 441];
  final List<Float32List> _comb;
  final List<int> _ci = [0, 0, 0, 0];
  final List<double> _store = [0, 0, 0, 0];
  final List<Float32List> _ap;
  final List<int> _ai = [0, 0];
  final double feedback;
  final double damp;

  Reverb({double size = 0.8, this.damp = 0.35})
    : feedback = 0.7 + 0.28 * size.clamp(0, 1),
      _comb = [for (final l in _combLen) Float32List(l)],
      _ap = [for (final l in _apLen) Float32List(l)];

  double process(double x) {
    var out = 0.0;
    for (var k = 0; k < 4; k++) {
      final buf = _comb[k];
      final y = buf[_ci[k]];
      _store[k] = y * (1 - damp) + _store[k] * damp;
      buf[_ci[k]] = x * 0.25 + _store[k] * feedback;
      if (++_ci[k] >= buf.length) _ci[k] = 0;
      out += y;
    }
    for (var k = 0; k < 2; k++) {
      final buf = _ap[k];
      final bo = buf[_ai[k]];
      buf[_ai[k]] = out + bo * 0.5;
      out = bo - out;
      if (++_ai[k] >= buf.length) _ai[k] = 0;
    }
    return out;
  }
}

/// Delay có feedback; tiếng vọng tối dần nhờ low-pass một cực trong vòng hồi tiếp.
class Delay {
  final Float32List _buf;
  int _i = 0;
  double _lp = 0;
  final double feedback;

  Delay(double seconds, {this.feedback = 0.4}) : _buf = Float32List(math.max(1, (seconds * kSampleRate).round()));

  double process(double x) {
    final y = _buf[_i];
    _lp = _lp * 0.35 + y * 0.65;
    _buf[_i] = x + _lp * feedback;
    if (++_i >= _buf.length) _i = 0;
    return y;
  }
}
