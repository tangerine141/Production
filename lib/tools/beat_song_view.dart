import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../theme/app_style.dart';
import 'arrange_tool.dart' show Section, SongTemplate, songTemplates, sectionPalette, sectionTips, fmtTime;

const layerIcons = {
  Layer.drums: Icons.grid_on_rounded,
  Layer.bass: Icons.graphic_eq_rounded,
  Layer.chords: Icons.piano_rounded,
  Layer.melody: Icons.music_note_rounded,
};

/// Áp danh sách đoạn (từ mẫu bố cục) vào bài. Tạo thêm pattern B cho điệp khúc nếu cần.
/// Trả về true nếu đã tạo pattern mới.
bool applySections(Beat beat, List<Section> sections) {
  var created = false;
  if (beat.patterns.length == 1) {
    beat.patterns.add(beat.patterns.first.copy(name: 'B'));
    created = true;
  }
  beat.song
    ..clear()
    ..addAll([for (final s in sections) SongSection.forName(s.name, s.bars, patternCount: beat.patterns.length)]);
  return created;
}

/// Chế độ “Bài hát”: ghép các pattern thành bài theo đoạn (Intro, Verse, Chorus…).
class SongView extends StatelessWidget {
  final Beat beat;
  final int playingSection;
  final VoidCallback onChanged;
  final void Function(String message) onMessage;
  const SongView({super.key, required this.beat, required this.onChanged, required this.onMessage, this.playingSection = -1});

  Color _patternColor(StyleTokens s, int i) => [s.secondary, s.primary, s.tertiary, s.levelColor(0)][i % 4];

  void _applyTemplate(SongTemplate t) {
    final created = applySections(beat, t.sections);
    onChanged();
    onMessage(
      created
          ? 'Đã dựng bố cục ${t.name}. Pattern B (điệp khúc) được nhân bản từ A — hãy làm B “dày” hơn!'
          : 'Đã dựng bố cục ${t.name} từ các pattern hiện có.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final barSec = 60 / beat.bpm * 4;
    var bar = 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dựng từ mẫu bố cục', style: tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in songTemplates)
              ActionChip(avatar: const Icon(Icons.auto_awesome_rounded, size: 16), label: Text(t.name), onPressed: () => _applyTemplate(t)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Mẫu lấy từ công cụ “Bố cục bài hát”: đoạn nhẹ (Intro, Verse) dùng pattern A với ít lớp, đoạn cao trào (Chorus, Drop) dùng pattern B đầy đủ.',
          style: tt.bodySmall?.copyWith(color: s.textMuted),
        ),
        const SizedBox(height: 14),
        if (beat.song.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.queue_music_rounded, size: 40, color: s.primary),
                  const SizedBox(height: 8),
                  Text('Bài hát chưa có đoạn nào', style: tt.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Chọn một mẫu bố cục ở trên, hoặc thêm từng đoạn ở dưới. Mỗi đoạn chơi một pattern (A, B…) trong vài ô nhịp, với các lớp nhạc cụ bạn chọn.',
                    textAlign: TextAlign.center,
                    style: tt.bodySmall?.copyWith(color: s.textMuted),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Row(
            children: [
              _fig(context, fmtTime(beat.songBars * barSec), 'Thời lượng'),
              _fig(context, '${beat.songBars}', 'Ô nhịp'),
              _fig(context, '${beat.song.length}', 'Đoạn'),
            ],
          ),
          const SizedBox(height: 12),
          // Dòng thời gian: rộng theo ô nhịp, cao theo số lớp đang bật, màu theo pattern.
          SizedBox(
            height: 72,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < beat.song.length; i++)
                  Expanded(
                    flex: beat.song[i].bars,
                    child: Container(
                      height: 14 + 14.0 * beat.song[i].layers.length,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: _patternColor(s, beat.song[i].pattern).withValues(alpha: playingSection == i ? 1 : 0.7),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(s.radius < 10 ? 2 : 6)),
                        border: playingSection == i ? Border.all(color: s.text, width: 2) : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        beat.patterns[beat.song[i].pattern].name,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text('Cao = nhiều lớp nhạc cụ hơn · màu = pattern', style: tt.bodySmall?.copyWith(color: s.textMuted, fontSize: 11)),
          const SizedBox(height: 10),
          for (var i = 0; i < beat.song.length; i++)
            () {
              final start = bar;
              bar += beat.song[i].bars;
              return _SectionCard(
                key: ObjectKey(beat.song[i]),
                beat: beat,
                index: i,
                startBar: start,
                playing: playingSection == i,
                color: _patternColor(s, beat.song[i].pattern),
                onChanged: onChanged,
              );
            }(),
        ],
        const SizedBox(height: 10),
        Text('Thêm đoạn', style: tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, _) in sectionPalette)
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text(name),
                onPressed: () {
                  beat.song.add(SongSection.forName(name, 8, patternCount: beat.patterns.length));
                  onChanged();
                },
              ),
          ],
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
}

class _SectionCard extends StatelessWidget {
  final Beat beat;
  final int index;
  final int startBar;
  final bool playing;
  final Color color;
  final VoidCallback onChanged;
  const _SectionCard({
    super.key,
    required this.beat,
    required this.index,
    required this.startBar,
    required this.playing,
    required this.color,
    required this.onChanged,
  });

  SongSection get sec => beat.song[index];

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final barSec = 60 / beat.bpm * 4;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.radius),
        side: BorderSide(color: playing ? s.primary : s.cardBorder, width: playing ? 2 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 36,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tooltip(
                        message: sectionTips[sec.label] ?? '',
                        child: Text(sec.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      Text('Ô nhịp $startBar · ${fmtTime((startBar - 1) * barSec)}', style: TextStyle(fontSize: 12, color: s.textMuted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Bớt ô nhịp',
                  visualDensity: VisualDensity.compact,
                  onPressed: sec.bars > 1
                      ? () {
                          sec.bars = sec.bars > 4 ? sec.bars - 4 : sec.bars ~/ 2;
                          onChanged();
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                SizedBox(
                  width: 24,
                  child: Text(
                    '${sec.bars}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Thêm ô nhịp',
                  visualDensity: VisualDensity.compact,
                  onPressed: sec.bars < 64
                      ? () {
                          sec.bars = sec.bars < 4 ? sec.bars * 2 : sec.bars + 4;
                          onChanged();
                        }
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Tùy chọn đoạn',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (v) {
                    switch (v) {
                      case 'up':
                        beat.song.insert(index - 1, beat.song.removeAt(index));
                      case 'down':
                        beat.song.insert(index + 1, beat.song.removeAt(index));
                      case 'dup':
                        beat.song.insert(index + 1, sec.copy());
                      case 'del':
                        beat.song.removeAt(index);
                      default:
                        sec.label = v.substring(6);
                    }
                    onChanged();
                  },
                  itemBuilder: (_) => [
                    if (index > 0) const PopupMenuItem(value: 'up', child: Text('Đưa lên')),
                    if (index < beat.song.length - 1) const PopupMenuItem(value: 'down', child: Text('Đưa xuống')),
                    const PopupMenuItem(value: 'dup', child: Text('Nhân bản')),
                    const PopupMenuItem(value: 'del', child: Text('Xóa đoạn')),
                    const PopupMenuDivider(),
                    for (final (name, _) in sectionPalette)
                      if (name != sec.label) PopupMenuItem(value: 'label:$name', child: Text('Đổi tên → $name')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var p = 0; p < beat.patterns.length; p++)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(beat.patterns[p].name),
                    selected: sec.pattern == p,
                    onSelected: (_) {
                      sec.pattern = p;
                      onChanged();
                    },
                  ),
                const SizedBox(width: 4),
                for (final l in Layer.values)
                  FilterChip(
                    visualDensity: VisualDensity.compact,
                    showCheckmark: false,
                    avatar: Icon(layerIcons[l], size: 15, color: sec.layers.contains(l) ? Colors.white : s.textMuted),
                    label: Text(
                      l.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: sec.layers.contains(l) ? FontWeight.w700 : FontWeight.w400,
                        color: sec.layers.contains(l) ? Colors.white : s.textMuted,
                        decoration: sec.layers.contains(l) ? null : TextDecoration.lineThrough,
                      ),
                    ),
                    selectedColor: s.secondary,
                    side: BorderSide(color: sec.layers.contains(l) ? s.secondary : s.cardBorder),
                    tooltip: sec.layers.contains(l) ? 'Tắt ${l.label}' : 'Bật ${l.label}',
                    selected: sec.layers.contains(l),
                    onSelected: (v) {
                      v ? sec.layers.add(l) : sec.layers.remove(l);
                      onChanged();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
