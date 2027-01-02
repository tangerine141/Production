import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../theme/app_style.dart';
import 'arrange_tool.dart' show Section, SongTemplate, songTemplates, sectionPalette, sectionTips, fmtTime;
import '../l10n/lang.dart';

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
  final int selected;
  final double? playhead; // 0..1 trên cả bài
  final void Function(int section) onSelect;
  final void Function(int section) onListen;
  final void Function(int section) onEdit;
  final VoidCallback onChanged;
  final void Function(String message) onMessage;
  const SongView({
    super.key,
    required this.beat,
    required this.selected,
    required this.onSelect,
    required this.onListen,
    required this.onEdit,
    required this.onChanged,
    required this.onMessage,
    this.playhead,
    this.playingSection = -1,
  });

  Color _patternColor(StyleTokens s, int i) => [s.secondary, s.primary, s.tertiary, s.levelColor(0)][i % 4];

  void _applyTemplate(SongTemplate t) {
    final created = applySections(beat, t.sections);
    onChanged();
    onMessage(
      created
          ? tr('Đã dựng bố cục {0}. Pattern B (điệp khúc) được nhân bản từ A — hãy làm B “dày” hơn!', [t.name])
          : tr('Đã dựng bố cục {0} từ các pattern hiện có.', [t.name]),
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
        Text(tr('Dựng từ mẫu bố cục'), style: tt.labelLarge),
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
          tr(
            'Mẫu lấy từ công cụ “Bố cục bài hát”: đoạn nhẹ (Intro, Verse) dùng pattern A với ít lớp, đoạn cao trào (Chorus, Drop) dùng pattern B đầy đủ.',
          ),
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
                  Text(tr('Bài hát chưa có đoạn nào'), style: tt.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Chọn một mẫu bố cục ở trên, hoặc thêm từng đoạn ở dưới. Mỗi đoạn chơi một pattern (A, B…) trong vài ô nhịp, với các lớp nhạc cụ bạn chọn.',
                    ),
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
              _fig(context, fmtTime(beat.songBars * barSec), tr('Thời lượng')),
              _fig(context, '${beat.songBars}', tr('Ô nhịp')),
              _fig(context, '${beat.song.length}', tr('Đoạn')),
            ],
          ),
          const SizedBox(height: 12),
          // Dòng thời gian: rộng theo ô nhịp, cao theo số lớp đang bật, màu theo pattern. Chạm để chọn đoạn.
          SizedBox(
            height: 72,
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < beat.song.length; i++)
                      Expanded(
                        flex: beat.song[i].bars,
                        child: GestureDetector(
                          key: Key('timeline-$i'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(i),
                          child: Container(
                            height: 72,
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              height: 14 + 14.0 * beat.song[i].layers.length,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: _patternColor(s, beat.song[i].pattern).withValues(alpha: selected == i ? 1 : 0.6),
                                borderRadius: BorderRadius.vertical(top: Radius.circular(s.radius < 10 ? 2 : 6)),
                                border: selected == i || playingSection == i ? Border.all(color: s.text, width: 2) : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (beat.song[i].hasFx)
                                    Positioned.fill(
                                      child: CustomPaint(painter: AutoPainter(beat.song[i].auto, riser: beat.song[i].riser)),
                                    ),
                                  Text(
                                    beat.patterns[beat.song[i].pattern].name,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (playhead != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(playhead!.clamp(0.0, 1.0) * 2 - 1, 0),
                        child: Container(key: const Key('playhead'), width: 2.5, color: s.text),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr('Chạm một đoạn để chọn/nhảy tới · giữ ⠿ để kéo đổi thứ tự · cao = nhiều lớp · màu = pattern'),
            style: tt.bodySmall?.copyWith(color: s.textMuted, fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) {
              beat.song.insert(to, beat.song.removeAt(from));
              onChanged();
            },
            children: [
              for (var i = 0; i < beat.song.length; i++)
                () {
                  final start = bar;
                  bar += beat.song[i].bars;
                  return _SectionCard(
                    key: ObjectKey(beat.song[i]),
                    beat: beat,
                    index: i,
                    startBar: start,
                    selected: selected == i,
                    playing: playingSection == i,
                    color: _patternColor(s, beat.song[i].pattern),
                    onSelect: () => onSelect(i),
                    onListen: () => onListen(i),
                    onEdit: () => onEdit(i),
                    onChanged: onChanged,
                  );
                }(),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Text(tr('Thêm đoạn'), style: tt.labelLarge),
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

const autoIcons = {
  SectionAuto.none: Icons.horizontal_rule_rounded,
  SectionAuto.filterOpen: Icons.trending_up_rounded,
  SectionAuto.filterClose: Icons.trending_down_rounded,
  SectionAuto.highPassRise: Icons.north_east_rounded,
};

/// Vẽ đường automation (và riser) lên khối của đoạn trên timeline.
class AutoPainter extends CustomPainter {
  final SectionAuto auto;
  final bool riser;
  AutoPainter(this.auto, {this.riser = false});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    if (auto != SectionAuto.none) {
      final path = Path();
      for (var i = 0; i <= 24; i++) {
        final t = i / 24;
        final v = switch (auto) {
          SectionAuto.filterOpen => t * t,
          SectionAuto.filterClose => (1 - t) * (1 - t),
          _ => t * t * t,
        };
        final x = size.width * t, y = size.height - 3 - (size.height - 6) * v;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, p);
    }
    if (riser) {
      final x0 = size.width * 0.5;
      for (var k = 0; k < 3; k++) {
        final dx = x0 + k * size.width * 0.15;
        canvas.drawLine(Offset(dx, size.height - 2), Offset(dx + size.width * 0.12, 3), p..strokeWidth = 1);
      }
    }
  }

  @override
  bool shouldRepaint(AutoPainter old) => old.auto != auto || old.riser != riser;
}

class _SectionCard extends StatelessWidget {
  final Beat beat;
  final int index;
  final int startBar;
  final bool selected;
  final bool playing;
  final Color color;
  final VoidCallback onSelect;
  final VoidCallback onListen;
  final VoidCallback onEdit;
  final VoidCallback onChanged;
  const _SectionCard({
    super.key,
    required this.beat,
    required this.index,
    required this.startBar,
    required this.selected,
    required this.playing,
    required this.color,
    required this.onSelect,
    required this.onListen,
    required this.onEdit,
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
        side: BorderSide(color: selected || playing ? s.primary : s.cardBorder, width: selected || playing ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(s.radius),
        onTap: selected ? null : onSelect,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Icon(Icons.drag_indicator_rounded, key: Key('drag-$index'), color: s.textMuted),
                    ),
                  ),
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
                          message: tr(sectionTips[sec.label] ?? ''),
                          child: Text(sec.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        Text(
                          tr('Ô nhịp {0} · {1}', [startBar, fmtTime((startBar - 1) * barSec)]),
                          style: TextStyle(fontSize: 12, color: s.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    IconButton(
                      tooltip: tr('Bớt ô nhịp'),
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
                      tooltip: tr('Thêm ô nhịp'),
                      visualDensity: VisualDensity.compact,
                      onPressed: sec.bars < 64
                          ? () {
                              sec.bars = sec.bars < 4 ? sec.bars * 2 : sec.bars + 4;
                              onChanged();
                            }
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ] else ...[
                    Text(
                      tr('{0} ô', [sec.bars]),
                      style: TextStyle(fontSize: 12, color: s.textMuted, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      tooltip: tr('Nghe lặp đoạn {0}', [index + 1]),
                      onPressed: onListen,
                      icon: Icon(Icons.play_circle_outline_rounded, color: s.primary),
                    ),
                  ],
                  PopupMenuButton<String>(
                    tooltip: tr('Tùy chọn đoạn'),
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
                      if (index > 0) PopupMenuItem(value: 'up', child: Text(tr('Đưa lên'))),
                      if (index < beat.song.length - 1) PopupMenuItem(value: 'down', child: Text(tr('Đưa xuống'))),
                      PopupMenuItem(value: 'dup', child: Text(tr('Nhân bản'))),
                      PopupMenuItem(value: 'del', child: Text(tr('Xóa đoạn'))),
                      const PopupMenuDivider(),
                      for (final (name, _) in sectionPalette)
                        if (name != sec.label) PopupMenuItem(value: 'label:$name', child: Text(tr('Đổi tên → {0}', [name]))),
                    ],
                  ),
                ],
              ),
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              tooltip: sec.layers.contains(l) ? tr('Tắt {0}', [l.label]) : tr('Bật {0}', [l.label]),
                              selected: sec.layers.contains(l),
                              onSelected: (v) {
                                v ? sec.layers.add(l) : sec.layers.remove(l);
                                onChanged();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PopupMenuButton<SectionAuto>(
                            tooltip: tr('Automation của đoạn'),
                            initialValue: sec.auto,
                            onSelected: (v) {
                              sec.auto = v;
                              onChanged();
                            },
                            itemBuilder: (_) => [
                              for (final a in SectionAuto.values)
                                PopupMenuItem(
                                  value: a,
                                  child: ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(autoIcons[a], color: a == sec.auto ? s.primary : null),
                                    title: Text(a.label),
                                    subtitle: Text(a.tip, style: const TextStyle(fontSize: 11)),
                                  ),
                                ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: sec.auto == SectionAuto.none ? null : s.tertiary.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 20),
                                border: Border.all(color: sec.auto == SectionAuto.none ? s.cardBorder : s.tertiary),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(autoIcons[sec.auto], size: 16, color: sec.auto == SectionAuto.none ? s.textMuted : s.text),
                                  const SizedBox(width: 6),
                                  Text(
                                    sec.auto == SectionAuto.none ? 'Automation' : sec.auto.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: sec.auto == SectionAuto.none ? FontWeight.w400 : FontWeight.w700,
                                      color: sec.auto == SectionAuto.none ? s.textMuted : s.text,
                                    ),
                                  ),
                                  Icon(Icons.arrow_drop_down_rounded, size: 18, color: s.textMuted),
                                ],
                              ),
                            ),
                          ),
                          FilterChip(
                            visualDensity: VisualDensity.compact,
                            showCheckmark: false,
                            avatar: Icon(Icons.north_east_rounded, size: 15, color: sec.riser ? Colors.white : s.textMuted),
                            label: Text(
                              'Riser',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: sec.riser ? FontWeight.w700 : FontWeight.w400,
                                color: sec.riser ? Colors.white : s.textMuted,
                              ),
                            ),
                            selectedColor: s.tertiary,
                            side: BorderSide(color: sec.riser ? s.tertiary : s.cardBorder),
                            tooltip: tr('Tiếng “vút” noise quét lên ở 4 ô nhịp cuối đoạn — báo hiệu sắp tới cao trào'),
                            selected: sec.riser,
                            onSelected: (v) {
                              sec.riser = v;
                              onChanged();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: onListen,
                            icon: const Icon(Icons.repeat_rounded, size: 18),
                            label: Text(tr('Nghe lặp đoạn này')),
                          ),
                          OutlinedButton.icon(
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_rounded, size: 18),
                            label: Text(tr('Sửa pattern {0}', [beat.patterns[sec.pattern].name])),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
