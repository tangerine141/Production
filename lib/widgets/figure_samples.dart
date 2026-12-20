import '../models/course.dart';

/// Mẫu của mọi loại hình minh hoạ (xem trước & kiểm thử).
const figureSamples = <Fig>[
  Fig(WaveFig(), 'Bốn dạng sóng cơ bản — bấm từng ô để nghe.'),
  Fig(SinesFig([('Trầm 100 Hz', 2, 0.9, 0), ('Cao 400 Hz', 8, 0.9, 0), ('Nhỏ hơn', 2, 0.35, 0)]), 'Tần số và biên độ.'),
  Fig(SinesFig([('Sóng A', 2, 0.8, 0), ('Sóng B lệch 180°', 2, 0.8, 0.5)], sum: true), 'Ngược pha triệt tiêu.'),
  Fig(SampleFig(), 'Lấy mẫu.'),
  Fig(ClipFig(), 'Clipping.'),
  Fig(SpectrumFig([('Kick', 40, 120), ('Bass', 40, 400), ('Vocal', 150, 8000), ('Hi-hat', 6000, 16000)]), 'Phổ tần.'),
  Fig(
    EqFig([
      EqBand(EqType.highPass, 80, q: 0.7, label: 'HPF 80'),
      EqBand(EqType.bell, 350, gain: -4, q: 1.4, label: 'Cắt đục'),
      EqBand(EqType.highShelf, 8000, gain: 4, q: 0.7, label: 'Air'),
    ]),
    'EQ.',
  ),
  Fig(CompFig(threshold: -20, ratio: 4, knee: 6), 'Compressor.'),
  Fig(DynFig(), 'Trước/sau nén.'),
  Fig(AdsrFig(), 'ADSR.'),
  Fig(KeysFig([60, 64, 67], chord: true, labels: ['C', 'E', 'G']), 'Hợp âm C.'),
  Fig(
    GridFig([
      GridRow('Kick', 'x...x...x...x...', sound: DrumSound.kick),
      GridRow('Clap', '....x.......x...', sound: DrumSound.clap),
      GridRow('Hi-hat', '..x...x...x...x.', sound: DrumSound.closedHat),
    ], bpm: 124),
    'Four-on-the-floor.',
  ),
  Fig(GridFig([GridRow('3', 'x..x..x..x..'), GridRow('4', 'x..x..x..x..x..x')]), 'Polyrhythm.'),
  Fig(RollFig([(0, 2, 64), (2, 2, 67), (4, 4, 69), (8, 2, 67), (10, 2, 64), (12, 4, 62)]), 'Piano roll.'),
  Fig(FlowFig(['Micro', 'Preamp', 'Interface', 'DAW'], notes: ['âm → điện', 'khuếch đại', 'analog → số', '']), 'Chuỗi tín hiệu.'),
  Fig(BusFig(['Kick', 'Snare', 'Hat', 'Tom'], bus: 'Drum Bus', send: 'Reverb'), 'Bus & send.'),
  Fig(MeterFig([('Kick', -8), ('Bass', -10), ('Vocal', -6), ('Master', -1), ('Clip!', 2)], target: -6), 'Đồng hồ mức.'),
  Fig(PanFig([('Vocal', 0, 0.1), ('Kick', 0, 0.2), ('Guitar', -0.7, 0.4), ('Keys', 0.6, 0.5), ('Pad', -0.3, 0.9)]), 'Sân khấu stereo.'),
  Fig(EchoFig(), 'Delay.'),
  Fig(EchoFig(reverb: true), 'Reverb.'),
  Fig(
    EnergyFig([('Intro', 8, 1), ('Verse', 16, 2), ('Pre-chorus', 8, 3), ('Chorus', 16, 5), ('Bridge', 8, 2), ('Outro', 8, 1)]),
    'Bố cục.',
  ),
  Fig(DuckFig(), 'Sidechain.'),
  Fig(HarmonicsFig([1, 0.5, 0.33, 0.25, 0.2, 0.16, 0.14, 0.12], title: 'Saw'), 'Hài âm.'),
  Fig(
    AutoFig([(0, 0.1), (0.5, 0.2), (0.75, 0.9), (1, 0.9)], param: 'Filter cutoff', sections: ['Verse', 'Build-up', 'Drop']),
    'Automation.',
  ),
  Fig(ShaperFig(), 'Saturation.'),
  Fig(RoomFig(), 'Đặt loa.'),
  Fig(LoudnessCurveFig(), 'Fletcher–Munson.'),
];
