import '../models/course.dart';
import 'curriculum.dart';
import 'lesson_guides.dart';
import 'level_advanced.dart';
import 'level_basic.dart';
import 'level_expert.dart';

final List<Level> allLevels = [
  basicLevel.arrange(basicChapters),
  advancedLevel.arrange(advancedChapters),
  expertLevel.arrange(expertChapters),
];

Iterable<(Level, Lesson)> allLessons() sync* {
  for (final l in allLevels) {
    for (final s in l.lessons) {
      yield (l, s);
    }
  }
}

const List<GlossaryTerm> glossary = [
  GlossaryTerm('ADSR', 'Attack – Decay – Sustain – Release: bốn giai đoạn của envelope điều khiển âm lượng hoặc tham số theo thời gian.'),
  GlossaryTerm('Arrangement', 'Sắp xếp cấu trúc bài hát và các lớp nhạc cụ theo thời gian.'),
  GlossaryTerm('Attack (compressor)', 'Thời gian compressor bắt đầu giảm âm lượng sau khi tín hiệu vượt ngưỡng.'),
  GlossaryTerm('Audio interface', 'Thiết bị chuyển đổi âm thanh analog ↔ digital, có cổng micro/loa, giảm độ trễ.'),
  GlossaryTerm('Automation', 'Ghi lại sự thay đổi tham số (âm lượng, filter…) theo thời gian.'),
  GlossaryTerm('Bounce / Export', 'Xuất âm thanh từ DAW thành file.'),
  GlossaryTerm('BPM', 'Beats Per Minute – số phách mỗi phút, đo tempo.'),
  GlossaryTerm('Buffer size', 'Số mẫu được xử lý mỗi lần; nhỏ = độ trễ thấp, lớn = nhẹ CPU.'),
  GlossaryTerm('Bus / Group', 'Kênh gộp nhiều track để xử lý chung.'),
  GlossaryTerm('Clipping', 'Méo tiếng khi tín hiệu vượt mức tối đa (0 dBFS).'),
  GlossaryTerm('Comping', 'Ghép những đoạn tốt nhất từ nhiều lần thu thành một bản.'),
  GlossaryTerm('Compressor', 'Thiết bị/plugin giảm dải động bằng cách hạ phần âm thanh vượt ngưỡng.'),
  GlossaryTerm('Cutoff', 'Tần số cắt của bộ lọc.'),
  GlossaryTerm('DAW', 'Digital Audio Workstation – phần mềm sản xuất âm nhạc.'),
  GlossaryTerm('dBFS', 'Decibel so với Full Scale; 0 dBFS là mức tối đa trong âm thanh số.'),
  GlossaryTerm('De-esser', 'Compressor chuyên giảm âm xì “s”, “ch” trong vocal.'),
  GlossaryTerm('Detune', 'Lệch nhẹ cao độ giữa các oscillator/giọng để tạo độ dày.'),
  GlossaryTerm('Dither', 'Nhiễu rất nhỏ thêm vào khi giảm bit depth để che sai số làm tròn.'),
  GlossaryTerm('Drop', 'Phần cao trào trong nhạc điện tử, sau build-up.'),
  GlossaryTerm('Dry / Wet', 'Tỉ lệ tín hiệu gốc (dry) và đã xử lý (wet).'),
  GlossaryTerm('Dynamic EQ', 'EQ chỉ hoạt động khi dải tần vượt ngưỡng.'),
  GlossaryTerm('Dynamic range', 'Khoảng cách giữa phần nhỏ nhất và lớn nhất của âm thanh.'),
  GlossaryTerm('EQ (Equalizer)', 'Công cụ tăng/giảm các dải tần số.'),
  GlossaryTerm('FM Synthesis', 'Tổng hợp bằng điều tần: modulator thay đổi tần số của carrier.'),
  GlossaryTerm('Gain staging', 'Quản lý mức tín hiệu ở mỗi điểm trong chuỗi xử lý.'),
  GlossaryTerm('Ghost note', 'Nốt rất nhỏ tạo groove, thường ở snare.'),
  GlossaryTerm('Glide / Portamento', 'Trượt cao độ giữa hai nốt.'),
  GlossaryTerm('Granular', 'Tổng hợp bằng cách chia âm thanh thành những hạt rất ngắn.'),
  GlossaryTerm('Haas effect', 'Hai âm giống nhau lệch < 35 ms được nghe như một, từ phía phát trước.'),
  GlossaryTerm('Harmonics (hài âm)', 'Các tần số bội số của tần số gốc, quyết định âm sắc.'),
  GlossaryTerm('Headroom', 'Khoảng trống giữa mức đỉnh hiện tại và 0 dBFS.'),
  GlossaryTerm('High-pass filter', 'Bộ lọc cho tần số cao đi qua, cắt tần số thấp.'),
  GlossaryTerm('Hook', 'Phần dễ nhớ nhất của bài hát.'),
  GlossaryTerm('Insert', 'Hiệu ứng xử lý trực tiếp trên kênh.'),
  GlossaryTerm('ISRC', 'Mã quốc tế định danh một bản ghi âm.'),
  GlossaryTerm('Knee', 'Độ mềm chuyển tiếp quanh ngưỡng của compressor.'),
  GlossaryTerm('LFO', 'Low Frequency Oscillator – dao động chậm để điều chế tham số.'),
  GlossaryTerm('Limiter', 'Compressor tỉ lệ rất cao, chặn đỉnh không vượt ngưỡng.'),
  GlossaryTerm('Low-pass filter', 'Bộ lọc cho tần số thấp đi qua, cắt tần số cao.'),
  GlossaryTerm('LUFS', 'Đơn vị đo độ lớn cảm nhận, dùng trong chuẩn streaming.'),
  GlossaryTerm('Makeup gain', 'Bù âm lượng sau khi nén.'),
  GlossaryTerm('Masking', 'Hiện tượng âm này che lấp âm khác.'),
  GlossaryTerm('Mastering', 'Khâu hoàn thiện cuối cùng trước phát hành.'),
  GlossaryTerm('Mid/Side', 'Xử lý riêng phần giữa (L+R) và phần cạnh (L−R) của tín hiệu stereo.'),
  GlossaryTerm('MIDI', 'Giao thức truyền lệnh nốt nhạc (cao độ, velocity, thời điểm) — không phải âm thanh.'),
  GlossaryTerm('Mixing', 'Cân bằng, xử lý và kết hợp các track thành bản stereo.'),
  GlossaryTerm('Mode', 'Điệu thức: biến thể của âm giai bắt đầu từ bậc khác nhau.'),
  GlossaryTerm('Oscillator', 'Bộ tạo dao động – nguồn âm của synth.'),
  GlossaryTerm('Panning', 'Đặt vị trí âm thanh trái/phải.'),
  GlossaryTerm('Parallel compression', 'Trộn bản nén mạnh với bản gốc.'),
  GlossaryTerm('Phase', 'Vị trí trong chu kỳ sóng; lệch pha gây triệt tiêu.'),
  GlossaryTerm('Piano roll', 'Lưới chỉnh sửa nốt MIDI.'),
  GlossaryTerm('Pre-delay', 'Khoảng trễ trước khi reverb bắt đầu.'),
  GlossaryTerm('Quantize', 'Căn nốt về lưới nhịp.'),
  GlossaryTerm('Ratio', 'Tỉ lệ nén của compressor.'),
  GlossaryTerm('Reference track', 'Bài chuyên nghiệp dùng để so sánh khi mix/master.'),
  GlossaryTerm('Release', 'Thời gian tắt dần (envelope) hoặc thời gian compressor ngừng tác động.'),
  GlossaryTerm('Resampling', 'Bounce âm thanh đã xử lý để tiếp tục biến đổi.'),
  GlossaryTerm('Resonance', 'Nhấn mạnh tần số quanh điểm cutoff của filter.'),
  GlossaryTerm('Reverb', 'Hiệu ứng mô phỏng tiếng vang của không gian.'),
  GlossaryTerm('Sample rate', 'Số mẫu mỗi giây trong âm thanh số (44.1 kHz, 48 kHz…).'),
  GlossaryTerm('Saturation', 'Thêm hài âm bằng méo nhẹ, tạo độ ấm/dày.'),
  GlossaryTerm('Send / Return', 'Gửi một phần tín hiệu sang kênh hiệu ứng chung.'),
  GlossaryTerm('Sidechain', 'Điều khiển hiệu ứng của track này bằng tín hiệu của track khác.'),
  GlossaryTerm('Split sheet', 'Văn bản thỏa thuận tỉ lệ sở hữu tác phẩm.'),
  GlossaryTerm('Stems', 'Các nhóm track được xuất riêng.'),
  GlossaryTerm('Swing', 'Làm trễ các nốt off-beat để tạo groove.'),
  GlossaryTerm('Threshold', 'Ngưỡng bắt đầu tác động của compressor/gate.'),
  GlossaryTerm('Transient', 'Phần đầu, đột ngột của âm thanh (tiếng đánh).'),
  GlossaryTerm('True Peak', 'Đỉnh thật sau khi tái tạo tín hiệu analog, tính cả inter-sample peak.'),
  GlossaryTerm('Unison', 'Nhân nhiều giọng cho cùng một nốt trong synth.'),
  GlossaryTerm('Velocity', 'Độ mạnh của nốt MIDI (0–127).'),
  GlossaryTerm('Voice leading', 'Cách các nốt trong hợp âm di chuyển khi đổi hợp âm.'),
  GlossaryTerm('Wavetable', 'Tập hợp dạng sóng để quét qua trong synth wavetable.'),
];

/// Từ điển đầy đủ: thuật ngữ chung cộng các “từ mới” của từng bài chưa có trong đó.
final List<GlossaryTerm> fullGlossary = () {
  Iterable<String> names(String term) => term.toLowerCase().replaceAll(RegExp(r'\([^)]*\)'), '').split('/').map((e) => e.trim());
  final seen = {for (final g in glossary) ...names(g.term)};
  final extra = <GlossaryTerm>[];
  for (final (_, lesson) in allLessons()) {
    for (final (term, meaning) in lessonGuides[lesson.id]!.terms) {
      final parts = names(term).toList();
      if (parts.every(seen.contains)) continue;
      seen.addAll(parts);
      extra.add(GlossaryTerm(term, meaning));
    }
  }
  return [...glossary, ...extra];
}();

/// Bài kế tiếp trong lộ trình (hết cấp thì sang cấp sau); null nếu đã là bài cuối.
(Level, Lesson)? nextLesson(Lesson lesson) {
  final all = allLessons().toList();
  final i = all.indexWhere((e) => e.$2.id == lesson.id);
  return i >= 0 && i + 1 < all.length ? all[i + 1] : null;
}

int levelIndex(Level l) => allLevels.indexOf(l);

const dailyTips = [
  'Mix ở âm lượng nhỏ: nếu bài vẫn cân bằng khi nghe nhỏ, bản mix của bạn đang đi đúng hướng.',
  'Hoàn thành một bài “tạm được” có giá trị hơn mười vòng lặp 8 ô nhịp dang dở.',
  'Luôn so sánh trước/sau ở cùng âm lượng — tai người luôn thích bản to hơn.',
  'Cắt hẹp, tăng rộng: dùng Q cao để cắt cộng hưởng, Q thấp để tô màu.',
  'Kick và bass cần lãnh thổ riêng: phân chia tần số hoặc dùng sidechain.',
  'Nghỉ tai 10 phút mỗi giờ. Đôi tai mệt sẽ đánh giá sai.',
  'Một reference track tốt là người thầy miễn phí luôn ở bên cạnh bạn.',
  'Kiểm tra mono trước khi xuất bài: nhiều loa điện thoại và Bluetooth là mono.',
  'Velocity không đều là bí quyết để trống lập trình nghe như người chơi thật.',
  'Tương phản tạo cảm xúc: drop chỉ mạnh khi phần trước nó đủ yên.',
];
