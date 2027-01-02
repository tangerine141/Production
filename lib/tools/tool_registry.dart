import 'package:material_ui/material_ui.dart';

import '../services/progress_service.dart';
import '../widgets/styled.dart';

import 'arrange_tool.dart';
import 'checklist_tool.dart';
import 'chords_tool.dart';
import 'compressor_tool.dart';
import 'eq_trainer_tool.dart';
import 'freq_chart_tool.dart';
import 'loudness_tool.dart';
import 'piano_tool.dart';
import 'sequencer_tool.dart';
import 'synth_tool.dart';
import 'tempo_tool.dart';
import '../l10n/lang.dart';

class ToolInfo {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;
  const ToolInfo(this.id, this.name, this.description, this.icon, this.color, this.builder);
}

List<ToolInfo> get tools => [
  ToolInfo(
    'sequencer',
    'Beat Studio',
    tr('Trống 16 bước + bassline + mixer. Lưu beat, xuất WAV/MIDI.'),
    Icons.grid_on_rounded,
    const Color(0xFFEF5350),
    (_) => const SequencerTool(),
  ),
  ToolInfo(
    'synth',
    'Synth Lab',
    tr('Synth subtractive: oscillator, filter, ADSR, unison — tự thiết kế âm thanh.'),
    Icons.waves_rounded,
    const Color(0xFFAB47BC),
    (_) => const SynthTool(),
  ),
  ToolInfo(
    'eq_trainer',
    tr('Luyện tai EQ'),
    tr('Đoán dải tần bị tăng/giảm và xem đường cong filter.'),
    Icons.hearing_rounded,
    const Color(0xFF42A5F5),
    (_) => const EqTrainerTool(),
  ),
  ToolInfo(
    'compressor',
    'Compressor Lab',
    tr('Trực quan threshold, ratio, knee, attack, release — nghe trước/sau.'),
    Icons.compress_rounded,
    const Color(0xFFFFA726),
    (_) => const CompressorTool(),
  ),
  ToolInfo(
    'chords',
    tr('Hợp âm & Âm giai'),
    tr('Âm giai, modes, hợp âm trong giọng, vòng hợp âm phổ biến.'),
    Icons.piano_rounded,
    const Color(0xFF66BB6A),
    (_) => const ChordsTool(),
  ),
  ToolInfo(
    'arrange',
    tr('Bố cục bài hát'),
    tr('Mẫu cấu trúc Pop, EDM, Trap, Lofi… tính thời lượng theo BPM, đường năng lượng.'),
    Icons.view_timeline_rounded,
    const Color(0xFF5C6BC0),
    (_) => const ArrangeTool(),
  ),
  ToolInfo(
    'checklist',
    'Checklist Mix & Master',
    tr('Từng bước mix và master chuẩn, tick khi làm xong, có giải thích.'),
    Icons.checklist_rounded,
    const Color(0xFF26A69A),
    (_) => const ChecklistTool(),
  ),
  ToolInfo(
    'piano',
    tr('Piano & Tần số'),
    tr('Nghe nốt, xem tần số Hz, quãng và tỉ lệ.'),
    Icons.music_note_rounded,
    const Color(0xFF26C6DA),
    (_) => const PianoTool(),
  ),
  ToolInfo(
    'tempo',
    tr('Máy tính Tempo'),
    tr('Tap tempo, thời gian delay/reverb, LFO sync, độ dài bài.'),
    Icons.timer_rounded,
    const Color(0xFF8D6E63),
    (_) => const TempoTool(),
  ),
  ToolInfo(
    'loudness',
    'dB & Loudness',
    tr('Chuyển đổi dB, cộng nguồn, LUFS và chuẩn hóa streaming.'),
    Icons.speed_rounded,
    const Color(0xFFEC407A),
    (_) => const LoudnessTool(),
  ),
  ToolInfo(
    'freq_chart',
    tr('Bản đồ tần số'),
    tr('Dải tần các nhạc cụ và ý nghĩa từng vùng tần số.'),
    Icons.bar_chart_rounded,
    const Color(0xFF78909C),
    (_) => const FreqChartTool(),
  ),
];

ToolInfo? toolById(String id) {
  for (final t in tools) {
    if (t.id == id) return t;
  }
  return null;
}

void openTool(BuildContext context, String id) {
  final t = toolById(id);
  if (t == null) return;
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ToolScreen(tool: t)));
}

class ToolScreen extends StatefulWidget {
  final ToolInfo tool;

  /// Nội dung thay thế (vd. Beat Studio mở sẵn một bố cục bài).
  final Widget? child;
  const ToolScreen({super.key, required this.tool, this.child});

  @override
  State<ToolScreen> createState() => _ToolScreenState();
}

class _ToolScreenState extends State<ToolScreen> {
  ToolInfo get tool => widget.tool;

  @override
  void initState() {
    super.initState();
    // Sau khung hình đầu: tránh báo thay đổi khi màn bên dưới đang build.
    WidgetsBinding.instance.addPostFrameCallback((_) => ProgressService.instance.recordToolOpened(tool.id));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: Row(
          children: [
            IconBadge(tool.icon, tool.color, size: 34),
            const SizedBox(width: 12),
            Expanded(child: Text(tool.name, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: SafeArea(top: false, child: MaxWidth(child: widget.child ?? tool.builder(context))),
    );
  }
}
