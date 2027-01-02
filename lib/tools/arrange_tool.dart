import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';
import 'sequencer_tool.dart';
import 'tool_registry.dart';
import '../l10n/lang.dart';

/// Một đoạn trong bố cục bài hát.
class Section {
  final String name;
  int bars;
  final int energy; // 1..5
  Section(this.name, this.bars, this.energy);
  Section copy() => Section(name, bars, energy);
}

/// Mẹo cho từng loại đoạn.
const sectionTips = {
  'Intro': 'Giới thiệu chất liệu chính (hook, pad, trống thưa). DJ cần intro dài để mix.',
  'Verse': 'Kể chuyện; giữ năng lượng vừa phải, để chừa “chỗ” cho chorus bùng nổ.',
  'Pre-chorus': 'Tăng dần căng thẳng: thêm lớp, filter mở dần, trống dày lên.',
  'Chorus': 'Đỉnh cảm xúc: hook dễ nhớ, đầy đủ nhạc cụ, rộng stereo nhất.',
  'Hook': 'Câu “móc” lặp lại — phần người nghe nhớ nhất.',
  'Bridge': 'Đổi màu: hợp âm mới, bớt trống — tạo tương phản trước chorus cuối.',
  'Breakdown': 'Rút trống & bass, để melody/pad thở. Khán giả “nghỉ” trước cú drop.',
  'Build-up': 'Snare roll nhanh dần, riser, filter sweep, cắt kick 1 nhịp trước drop.',
  'Drop': 'Toàn bộ năng lượng: kick + bass + lead đầy đủ. Đây là “chorus” của EDM.',
  'Outro': 'Rút dần các lớp hoặc kết thúc dứt khoát; với nhạc DJ giữ trống để mix ra.',
  'A': 'Ý nhạc chính.',
  'B': 'Ý nhạc tương phản (đổi hợp âm/giai điệu).',
};

class SongTemplate {
  final String name;
  final int bpm;
  final List<Section> sections;
  const SongTemplate(this.name, this.bpm, this.sections);
}

final songTemplates = [
  SongTemplate('Pop / V-pop', 100, [
    Section('Intro', 8, 2),
    Section('Verse', 16, 2),
    Section('Pre-chorus', 8, 3),
    Section('Chorus', 16, 5),
    Section('Verse', 16, 3),
    Section('Pre-chorus', 8, 4),
    Section('Chorus', 16, 5),
    Section('Bridge', 8, 2),
    Section('Chorus', 16, 5),
    Section('Outro', 8, 1),
  ]),
  SongTemplate('EDM / House', 126, [
    Section('Intro', 16, 2),
    Section('Breakdown', 16, 2),
    Section('Build-up', 8, 4),
    Section('Drop', 16, 5),
    Section('Breakdown', 16, 2),
    Section('Build-up', 8, 4),
    Section('Drop', 16, 5),
    Section('Outro', 16, 2),
  ]),
  SongTemplate('Hip-hop / Trap', 140, [
    Section('Intro', 4, 2),
    Section('Hook', 8, 5),
    Section('Verse', 16, 3),
    Section('Hook', 8, 5),
    Section('Verse', 16, 3),
    Section('Hook', 8, 5),
    Section('Outro', 4, 1),
  ]),
  SongTemplate('Lofi', 80, [
    Section('Intro', 4, 1),
    Section('A', 8, 2),
    Section('A', 8, 3),
    Section('B', 8, 3),
    Section('A', 8, 2),
    Section('Outro', 4, 1),
  ]),
  SongTemplate('Ballad', 72, [
    Section('Intro', 4, 1),
    Section('Verse', 8, 2),
    Section('Verse', 8, 2),
    Section('Chorus', 8, 4),
    Section('Verse', 8, 2),
    Section('Chorus', 8, 4),
    Section('Bridge', 8, 3),
    Section('Chorus', 8, 5),
    Section('Outro', 4, 1),
  ]),
];

const _short = {
  'Intro': 'In',
  'Verse': 'V',
  'Pre-chorus': 'Pre',
  'Chorus': 'C',
  'Hook': 'H',
  'Bridge': 'Br',
  'Breakdown': 'Bd',
  'Build-up': 'Up',
  'Drop': 'Drop',
  'Outro': 'Out',
};

const sectionPalette = [
  ('Intro', 2),
  ('Verse', 2),
  ('Pre-chorus', 3),
  ('Chorus', 5),
  ('Hook', 5),
  ('Bridge', 2),
  ('Breakdown', 2),
  ('Build-up', 4),
  ('Drop', 5),
  ('Outro', 1),
];

String fmtTime(double sec) {
  final m = sec ~/ 60;
  final s = (sec - m * 60).round();
  return s == 60 ? '${m + 1}:00' : '$m:${s.toString().padLeft(2, '0')}';
}

/// Lập bố cục bài hát: mẫu theo thể loại, độ dài tính theo BPM, đường năng lượng.
class ArrangeTool extends StatefulWidget {
  const ArrangeTool({super.key});

  @override
  State<ArrangeTool> createState() => _ArrangeToolState();
}

class _ArrangeToolState extends State<ArrangeTool> {
  int template = 0;
  late double bpm;
  late List<Section> sections;
  int? selected;

  @override
  void initState() {
    super.initState();
    _load(0);
  }

  void _load(int i) {
    template = i;
    bpm = songTemplates[i].bpm.toDouble();
    sections = [for (final s in songTemplates[i].sections) s.copy()];
    selected = null;
  }

  double get barSec => 60 / bpm * 4;
  int get totalBars => sections.fold(0, (a, s) => a + s.bars);

  Color _energyColor(StyleTokens s, int e) => Color.lerp(s.secondary, s.primary, (e - 1) / 4)!;

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    var bar = 1;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        Text(tr('Mẫu bố cục'), style: tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < songTemplates.length; i++)
              ChoiceChip(label: Text(songTemplates[i].name), selected: template == i, onSelected: (_) => setState(() => _load(i))),
          ],
        ),
        const SizedBox(height: 12),
        Text(tr('Tempo: {0} BPM  ·  1 ô nhịp = {1} s', [bpm.round(), barSec.toStringAsFixed(2)])),
        Slider(min: 60, max: 180, divisions: 120, value: bpm, onChanged: (v) => setState(() => bpm = v.roundToDouble())),
        Row(
          children: [
            _fig(context, fmtTime(totalBars * barSec), tr('Thời lượng')),
            _fig(context, '$totalBars', tr('Ô nhịp')),
            _fig(context, '${sections.length}', tr('Đoạn')),
          ],
        ),
        const SizedBox(height: 14),
        Text(tr('Đường năng lượng'), style: tt.labelLarge),
        const SizedBox(height: 8),
        // Dòng thời gian: độ rộng theo số ô nhịp, độ cao theo năng lượng.
        SizedBox(
          height: 96,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < sections.length; i++)
                Expanded(
                  flex: sections[i].bars,
                  child: GestureDetector(
                    onTap: () => setState(() => selected = selected == i ? null : i),
                    child: Container(
                      height: 18 + 15.0 * sections[i].energy,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: _energyColor(s, sections[i].energy).withValues(alpha: selected == i ? 1 : 0.75),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(s.radius < 10 ? 2 : 8)),
                        border: selected == i ? Border.all(color: s.text, width: 2) : null,
                      ),
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _short[sections[i].name] ?? sections[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tr('In = Intro · V = Verse · C = Chorus · H = Hook · Br = Bridge · Bd = Breakdown · Up = Build-up. Cao = nhiều năng lượng.'),
          style: tt.bodySmall?.copyWith(color: s.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 16),
        Text(tr('Các đoạn'), style: tt.labelLarge),
        const SizedBox(height: 6),
        for (var i = 0; i < sections.length; i++) ...[
          () {
            final start = bar;
            bar += sections[i].bars;
            return _sectionTile(context, i, start);
          }(),
        ],
        const SizedBox(height: 12),
        Text(tr('Thêm đoạn'), style: tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, e) in sectionPalette)
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text(name),
                onPressed: () => setState(() => sections.add(Section(name, 8, e))),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: sections.isEmpty
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ToolScreen(
                      tool: toolById('sequencer')!,
                      child: SequencerTool(initialSections: [for (final s in sections) s.copy()]),
                    ),
                  ),
                ),
          icon: const Icon(Icons.queue_music_rounded),
          label: Text(tr('Dựng bài này trong Beat Studio')),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              tr(
                'Quy tắc vàng: đoạn dài 4/8/16 ô nhịp; cứ 8 ô nhịp nên có thay đổi (thêm/bớt một lớp). Chorus/Drop đầu tiên nên đến trước phút thứ 1 với nhạc phát hành streaming. Đường năng lượng nên có “sóng”: lên – xuống – lên cao hơn.',
              ),
              style: tt.bodySmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fig(BuildContext context, String v, String label) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(v, style: tt.titleLarge?.copyWith(fontSize: 20)),
          Text(label, style: tt.labelSmall?.copyWith(color: s.textMuted)),
        ],
      ),
    );
  }

  Widget _sectionTile(BuildContext context, int i, int startBar) {
    final s = context.style;
    final sec = sections[i];
    final open = selected == i;
    final startSec = (startBar - 1) * barSec;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(s.radius),
        onTap: () => setState(() => selected = open ? null : i),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 34,
                    decoration: BoxDecoration(color: _energyColor(s, sec.energy), borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sec.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          tr('Ô nhịp {0} · {1} · {2}{3}', [startBar, fmtTime(startSec), '●' * sec.energy, '○' * (5 - sec.energy)]),
                          style: TextStyle(fontSize: 12, color: s.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Bớt ô nhịp'),
                    visualDensity: VisualDensity.compact,
                    onPressed: sec.bars > 1 ? () => setState(() => sec.bars = sec.bars > 4 ? sec.bars - 4 : sec.bars ~/ 2) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 26,
                    child: Text(
                      '${sec.bars}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Thêm ô nhịp'),
                    visualDensity: VisualDensity.compact,
                    onPressed: sec.bars < 64 ? () => setState(() => sec.bars = sec.bars < 4 ? sec.bars * 2 : sec.bars + 4) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              if (open) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Text(tr(sectionTips[sec.name] ?? ''), style: Theme.of(context).textTheme.bodySmall),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      sections.removeAt(i);
                      selected = null;
                    }),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(tr('Xóa đoạn')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
