import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_style.dart';
import '../widgets/styled.dart';
import '../l10n/lang.dart';

class CheckItem {
  final String id;
  final String _title;
  final String _detail;
  String get title => tr(_title);
  String get detail => tr(_detail);
  const CheckItem(this.id, this._title, this._detail);
}

class CheckGroup {
  final String _title;
  String get title => tr(_title);
  final IconData icon;
  final List<CheckItem> items;
  const CheckGroup(this._title, this.icon, this.items);
}

const mixChecklist = [
  CheckGroup('Chuẩn bị', Icons.folder_open_rounded, [
    CheckItem(
      'm_gain',
      'Gain staging',
      'Mỗi track đỉnh khoảng −12 đến −6 dBFS, trung bình quanh −18 dBFS. Master bus còn ít nhất 6 dB headroom.',
    ),
    CheckItem('m_name', 'Đặt tên, màu, gom nhóm', 'Gom trống, bass, nhạc cụ, vocal vào các bus. Mix nhanh và ít nhầm hơn hẳn.'),
    CheckItem(
      'm_ref',
      'Chọn reference track',
      'Một bài cùng thể loại mà bạn thích. Kéo vào project, giảm âm lượng cho bằng mix của bạn khi so sánh.',
    ),
  ]),
  CheckGroup('Low end', Icons.speaker_rounded, [
    CheckItem('m_hpf', 'High-pass track không cần bass', 'Vocal, guitar, pad, hi-hat… cắt dưới 80–200 Hz để chừa chỗ cho kick và bass.'),
    CheckItem(
      'm_kickbass',
      'Kick & bass không dẫm nhau',
      'Chọn ai giữ vùng sub (40–60 Hz), ai giữ vùng punch (80–120 Hz). Dùng sidechain hoặc EQ khoét.',
    ),
    CheckItem('m_mono', 'Bass mono dưới ~120 Hz', 'Âm trầm stereo dễ mất khi phát trên loa mono/club. Dùng utility mono bass.'),
  ]),
  CheckGroup('EQ & không gian', Icons.equalizer_rounded, [
    CheckItem('m_mud', 'Dọn vùng “đục” 200–500 Hz', 'Cắt nhẹ 2–4 dB ở nơi nhiều nhạc cụ chồng lên nhau. Cắt trước, tăng sau.'),
    CheckItem('m_harsh', 'Kiểm tra vùng chói 2–5 kHz', 'Vocal, synth lead, hi-hat dễ chói. Nghe ở âm lượng lớn vài giây để phát hiện.'),
    CheckItem('m_pan', 'Pan tạo độ rộng', 'Kick, snare, bass, vocal chính ở giữa. Double, hat, perc, pad tỏa ra hai bên.'),
    CheckItem('m_send', 'Reverb/delay qua send', 'Dùng chung 1–2 kênh reverb để các nhạc cụ “cùng một phòng”. EQ cắt trầm cho reverb.'),
  ]),
  CheckGroup('Dynamics', Icons.compress_rounded, [
    CheckItem('m_vocal', 'Vocal ổn định', 'Compressor 3–6 dB gain reduction, de-esser cho âm “s”. Automation câu nhỏ/lớn.'),
    CheckItem(
      'm_glue',
      'Bus compression “dán” mix',
      'Ratio 2:1, attack chậm (10–30 ms), chỉ 1–2 dB giảm. Cẩn thận đừng bóp chết transient.',
    ),
    CheckItem('m_auto', 'Automation cho chuyển động', 'Tăng nhẹ chorus, giảm verse, mở filter ở build-up. Mix tĩnh nghe nhàm.'),
  ]),
  CheckGroup('Kiểm tra cuối', Icons.fact_check_rounded, [
    CheckItem('m_monocheck', 'Nghe mono', 'Nếu nhạc cụ biến mất khi mono → lệch pha hoặc stereo widener quá tay.'),
    CheckItem('m_systems', 'Nghe trên nhiều thiết bị', 'Tai nghe, loa laptop, điện thoại, loa xe. Mix tốt phải ổn ở mọi nơi.'),
    CheckItem('m_rest', 'Nghỉ tai 10–15 phút', 'Tai mỏi sẽ tăng treble và âm lượng vô thức. Quay lại với tai “mới”.'),
    CheckItem('m_quiet', 'Nghe ở âm lượng nhỏ', 'Ở mức nhỏ, phần nào quá to hoặc bị chìm sẽ lộ rõ nhất.'),
  ]),
];

const masterChecklist = [
  CheckGroup('Trước khi master', Icons.input_rounded, [
    CheckItem(
      'k_export',
      'Xuất mix 24-bit WAV',
      'Tắt limiter trên master bus khi xuất mix. Đỉnh khoảng −6 đến −3 dBFS, cùng sample rate với project.',
    ),
    CheckItem(
      'k_ref',
      'So sánh với reference cùng loudness',
      'Đưa reference về cùng LUFS rồi mới so. To hơn luôn “nghe hay hơn”, đừng để bị lừa.',
    ),
  ]),
  CheckGroup('Xử lý', Icons.tune_rounded, [
    CheckItem('k_eq', 'EQ tổng thể nhẹ tay', 'Thay đổi ±1–2 dB, dải rộng (Q thấp). Nếu cần sửa nhiều, quay lại sửa mix.'),
    CheckItem('k_comp', 'Compression/saturation nhẹ', 'Chỉ 1–2 dB giảm, giúp mix gắn kết. Saturation thêm độ ấm và “to” cảm nhận.'),
    CheckItem('k_width', 'Kiểm tra độ rộng stereo', 'Giữ vùng trầm mono. Mở rộng vùng cao vừa phải, nhớ kiểm tra mono.'),
    CheckItem(
      'k_limit',
      'Limiter đạt loudness mục tiêu',
      'Streaming: khoảng −14 LUFS integrated (Spotify, YouTube). Club/EDM thường to hơn (−9 đến −7).',
    ),
  ]),
  CheckGroup('Xuất bản', Icons.publish_rounded, [
    CheckItem('k_tp', 'True peak ≤ −1 dBTP', 'Tránh méo khi nền tảng chuyển sang MP3/AAC/Opus.'),
    CheckItem('k_dither', 'Dither khi giảm xuống 16-bit', 'Chỉ dither một lần, ở bước cuối cùng.'),
    CheckItem('k_fade', 'Kiểm tra đầu/cuối bài', 'Không có tiếng click đầu bài, fade out tự nhiên, khoảng lặng hợp lý.'),
    CheckItem('k_meta', 'Đặt tên file & metadata', 'Tên bài, nghệ sĩ, BPM, key. Lưu bản master và bản mix gốc riêng.'),
  ]),
];

/// Checklist mix & master tương tác, lưu trạng thái tick.
class ChecklistTool extends StatefulWidget {
  const ChecklistTool({super.key});

  @override
  State<ChecklistTool> createState() => _ChecklistToolState();
}

class _ChecklistToolState extends State<ChecklistTool> {
  static const _key = 'checklist_done';
  bool master = false;
  final Set<String> done = {};
  final Set<String> expanded = {};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() => done.addAll(p.getStringList(_key) ?? []));
    });
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, done.toList());
  }

  List<CheckGroup> get groups => master ? masterChecklist : mixChecklist;

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final all = [for (final g in groups) ...g.items];
    final n = all.where((e) => done.contains(e.id)).length;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, icon: Icon(Icons.tune_rounded), label: Text('Mix')),
              ButtonSegment(value: true, icon: Icon(Icons.album_rounded), label: Text('Master')),
            ],
            selected: {master},
            onSelectionChanged: (v) => setState(() => master = v.first),
          ),
        ),
        const SizedBox(height: 14),
        StyledCard(
          child: Row(
            children: [
              ProgressRing(
                value: all.isEmpty ? 0 : n / all.length,
                color: s.primary,
                size: 54,
                stroke: 5,
                center: Text('$n/${all.length}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  n == all.length
                      ? tr('Tuyệt! {0} đã qua mọi bước kiểm tra 🎉', [master ? tr('Bản master') : tr('Bản mix')])
                      : tr('Tick từng bước khi làm. Chạm vào mục để xem giải thích.'),
                  style: tt.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: tr('Bắt đầu bài mới'),
                onPressed: () {
                  setState(() => done.removeAll(all.map((e) => e.id)));
                  _persist();
                },
                icon: const Icon(Icons.restart_alt_rounded),
              ),
            ],
          ),
        ),
        for (final g in groups) ...[
          SectionTitle(g.title),
          StyledCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final it in g.items)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        value: done.contains(it.id),
                        onChanged: (v) {
                          setState(() => v == true ? done.add(it.id) : done.remove(it.id));
                          _persist();
                        },
                        title: Text(
                          it.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: done.contains(it.id) ? TextDecoration.lineThrough : null,
                            color: done.contains(it.id) ? s.textMuted : null,
                          ),
                        ),
                        secondary: IconButton(
                          tooltip: tr('Giải thích'),
                          icon: Icon(expanded.contains(it.id) ? Icons.expand_less_rounded : Icons.info_outline_rounded, color: s.textMuted),
                          onPressed: () => setState(() => expanded.contains(it.id) ? expanded.remove(it.id) : expanded.add(it.id)),
                        ),
                      ),
                      if (expanded.contains(it.id))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(72, 0, 16, 12),
                          child: Text(it.detail, style: tt.bodySmall?.copyWith(height: 1.5)),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
