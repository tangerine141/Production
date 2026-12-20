import '../services/dsp.dart';

/// Hình minh hoạ vẽ bằng code (xem widgets/figures.dart). Một số hình có nút “Nghe”.
sealed class Figure {
  const Figure();
}

/// Các dạng sóng cơ bản, bấm để nghe từng dạng.
class WaveFig extends Figure {
  final List<Wave> waves;
  const WaveFig([this.waves = const [Wave.sine, Wave.triangle, Wave.saw, Wave.square]]);
}

/// Một làn sóng sine: (nhãn, số chu kỳ trong khung, biên độ 0..1, lệch pha 0..1).
typedef SineLine = (String label, double cycles, double amp, double phase);

/// Nhiều sóng sine chồng lên nhau (so sánh tần số/biên độ). [sum] = vẽ thêm sóng tổng (minh hoạ phase).
class SinesFig extends Figure {
  final List<SineLine> lines;
  final bool sum;
  final bool stacked;
  const SinesFig(this.lines, {this.sum = false, this.stacked = true});
}

/// Lấy mẫu: sóng analog và các điểm mẫu số hóa (bậc thang theo [levels] mức).
class SampleFig extends Figure {
  final int samples;
  final int levels;
  const SampleFig({this.samples = 16, this.levels = 8});
}

/// Sóng bị clipping khi vượt 0 dBFS.
class ClipFig extends Figure {
  final double drive;
  const ClipFig({this.drive = 1.6});
}

/// Một dải tần trên trục log: (nhãn, từ Hz, tới Hz).
typedef FreqRange = (String label, double lo, double hi);

/// Phổ tần 20 Hz – 20 kHz: các vùng tần số + thanh dải tần của nhạc cụ.
class SpectrumFig extends Figure {
  final List<FreqRange> ranges;
  final bool bands;
  const SpectrumFig(this.ranges, {this.bands = true});
}

enum EqType { bell, lowShelf, highShelf, highPass, lowPass, notch }

class EqBand {
  final EqType type;
  final double freq;
  final double gain;
  final double q;
  final String? label;
  const EqBand(this.type, this.freq, {this.gain = 0, this.q = 1, this.label});
}

/// Đường cong EQ/filter tính từ biquad thật.
class EqFig extends Figure {
  final List<EqBand> bands;
  final double range; // ± dB hiển thị
  const EqFig(this.bands, {this.range = 18});
}

/// Đường truyền compressor (vào → ra) với ngưỡng và tỉ lệ.
class CompFig extends Figure {
  final double threshold;
  final double ratio;
  final double knee;
  const CompFig({this.threshold = -18, this.ratio = 4, this.knee = 0});
}

/// Bao âm lượng trước/sau khi nén.
class DynFig extends Figure {
  final double threshold; // 0..1 theo biên độ
  final double ratio;
  const DynFig({this.threshold = 0.5, this.ratio = 4});
}

/// Đường bao ADSR (giây; sustain 0..1). Bấm để nghe một nốt với bao này.
class AdsrFig extends Figure {
  final double attack, decay, sustain, release;
  const AdsrFig({this.attack = 0.05, this.decay = 0.2, this.sustain = 0.6, this.release = 0.4});
}

/// Phím đàn tô sáng các nốt (MIDI). [chord] = nghe cùng lúc, ngược lại nghe lần lượt. Bấm phím để nghe.
class KeysFig extends Figure {
  final List<int> notes;
  final int start;
  final int octaves;
  final bool chord;
  final List<String>? labels;
  const KeysFig(this.notes, {this.start = 60, this.octaves = 1, this.chord = false, this.labels});
}

/// Một hàng lưới bước: 'x' mạnh, 'o' nhẹ, '.' tắt. Độ dài chuỗi = số bước của hàng.
class GridRow {
  final String label;
  final String steps;
  final DrumSound? sound;
  const GridRow(this.label, this.steps, {this.sound});
}

/// Lưới step sequencer (trống). Có [sound] ở mọi hàng 16 bước thì nghe được.
class GridFig extends Figure {
  final List<GridRow> rows;
  final double bpm;
  final double swing;
  const GridFig(this.rows, {this.bpm = 100, this.swing = 0});
}

/// Một nốt trong piano roll: (bước bắt đầu, độ dài theo bước, MIDI).
typedef RollNote = (int start, int length, int midi);

/// Piano roll: nốt theo thời gian. Bấm “Nghe” để phát giai điệu.
class RollFig extends Figure {
  final List<RollNote> notes;
  final int steps;
  final double bpm;
  const RollFig(this.notes, {this.steps = 16, this.bpm = 100});
}

/// Sơ đồ chuỗi tín hiệu: các khối nối bằng mũi tên.
class FlowFig extends Figure {
  final List<String> nodes;
  final List<String>? notes;
  const FlowFig(this.nodes, {this.notes});
}

/// Định tuyến: các track → bus → master, kèm send tới kênh FX.
class BusFig extends Figure {
  final List<String> tracks;
  final String bus;
  final String? send;
  const BusFig(this.tracks, {this.bus = 'Bus', this.send});
}

/// Đồng hồ mức (dBFS): (nhãn, mức đỉnh dB).
class MeterFig extends Figure {
  final List<(String, double)> meters;
  final double? target;
  const MeterFig(this.meters, {this.target});
}

/// Sân khấu stereo: (nhãn, pan −1..1, độ sâu 0 gần..1 xa).
class PanFig extends Figure {
  final List<(String, double, double)> items;
  const PanFig(this.items);
}

/// Tiếng vọng của delay (các lần lặp giảm dần) hoặc đuôi reverb.
class EchoFig extends Figure {
  final bool reverb;
  final int repeats;
  final double feedback;
  const EchoFig({this.reverb = false, this.repeats = 6, this.feedback = 0.6});
}

/// Bố cục bài: (tên đoạn, số ô nhịp, năng lượng 1..5).
class EnergyFig extends Figure {
  final List<(String, int, int)> sections;
  const EnergyFig(this.sections);
}

/// Sidechain: bass “nhún” xuống mỗi lần kick đánh.
class DuckFig extends Figure {
  final int kicks;
  final double depth;
  const DuckFig({this.kicks = 4, this.depth = 0.7});
}

/// Hài âm: biên độ của các bội số tần số gốc.
class HarmonicsFig extends Figure {
  final List<double> amps;
  final String? title;
  const HarmonicsFig(this.amps, {this.title});
}

/// Đường automation: các điểm (thời gian 0..1, giá trị 0..1), kèm nhãn đoạn.
class AutoFig extends Figure {
  final List<(double, double)> points;
  final String param;
  final List<String> sections;
  const AutoFig(this.points, {required this.param, this.sections = const []});
}

/// Saturation: đường truyền mềm (tanh) so với cứng (clip) và sóng ra.
class ShaperFig extends Figure {
  final double drive;
  const ShaperFig({this.drive = 3});
}

/// Đặt loa kiểm âm: tam giác đều, nhìn từ trên xuống.
class RoomFig extends Figure {
  const RoomFig();
}

/// Đường đồng mức âm lượng (Fletcher–Munson) gần đúng.
class LoudnessCurveFig extends Figure {
  const LoudnessCurveFig();
}
