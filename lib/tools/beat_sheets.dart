import 'package:material_ui/material_ui.dart';

import '../models/beat.dart';
import '../services/background.dart';
import '../services/beat_engine.dart';
import '../services/beat_store.dart';
import '../services/file_share.dart';
import '../services/music_theory.dart';
import '../theme/app_style.dart';
import '../l10n/lang.dart';

/// Danh sách “Beat của tôi”.
class BeatLibrary extends StatelessWidget {
  final ValueChanged<Beat> onOpen;
  const BeatLibrary({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return ListenableBuilder(
      listenable: BeatStore.instance,
      builder: (context, _) {
        final beats = BeatStore.instance.beats;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(tr('Beat của tôi'), style: tt.titleLarge),
              ),
              if (beats.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Text(
                    tr('Chưa có beat nào. Bấm “Lưu” để cất beat bạn đang làm vào đây.'),
                    style: tt.bodyMedium?.copyWith(color: s.textMuted),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      for (final b in beats)
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: s.primary.withValues(alpha: 0.15),
                            child: Icon(b.song.isEmpty ? Icons.music_note_rounded : Icons.queue_music_rounded, color: s.primary),
                          ),
                          title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${b.bpm.round()} BPM · ${noteNames[b.keyRoot]} ${b.minor ? tr('thứ') : tr('trưởng')} · '
                            '${b.patterns.length} pattern${isEn && b.patterns.length != 1 ? 's' : ''}${b.song.isEmpty ? '' : tr(' · {0} ô nhịp', [b.songBars])}',
                          ),
                          onTap: () => onOpen(b),
                          trailing: IconButton(
                            tooltip: tr('Xóa {0}', [b.name]),
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: Text(tr('Xóa “{0}”?', [b.name])),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Hủy'))),
                                    FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Xóa'))),
                                  ],
                                ),
                              );
                              if (ok == true) await BeatStore.instance.delete(b.name);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Bảng xuất WAV / MIDI: vòng lặp pattern hoặc cả bài.
class ExportSheet extends StatefulWidget {
  final Beat beat;
  final bool preferSong;
  const ExportSheet({super.key, required this.beat, this.preferSong = false});

  @override
  State<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<ExportSheet> {
  int bars = 4;
  late bool song = widget.preferSong && widget.beat.song.isNotEmpty;
  bool busy = false;

  Future<void> _do(bool midi) async {
    setState(() => busy = true);
    final b = widget.beat;
    final bytes = midi ? BeatEngine.exportMidi(b, bars: bars, song: song) : await runInBackground(BeatEngine.exportWavJob, (b, bars, song));
    if (!mounted) return; // đã đóng bảng xuất trong lúc dựng
    final name = BeatEngine.fileName(b, midi ? 'mid' : 'wav', song: song);
    final ok = await FileShare.share(bytes, name, midi ? 'audio/midi' : 'audio/wav', text: '${b.name} · ${b.bpm.round()} BPM');
    if (!mounted) return;
    setState(() => busy = false);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? tr('Đã xuất {0}', [name]) : tr('Không xuất được file trên thiết bị này'))));
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    final b = widget.beat;
    final barSec = 60 / b.bpm * 4;
    final sec = song ? b.songBars * barSec : bars * barSec;
    final hasSong = b.song.isNotEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Xuất beat'), style: tt.titleLarge),
            const SizedBox(height: 12),
            if (hasSong) ...[
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text('Pattern ${b.pattern.name}')),
                    ButtonSegment(value: true, label: Text(tr('Cả bài'))),
                  ],
                  selected: {song},
                  onSelectionChanged: (v) => setState(() => song = v.first),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (!song)
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 1, label: Text(tr('1 ô nhịp'))),
                    ButtonSegment(value: 4, label: Text(tr('4 ô nhịp'))),
                    ButtonSegment(value: 8, label: Text(tr('8 ô nhịp'))),
                  ],
                  selected: {bars},
                  onSelectionChanged: (v) => setState(() => bars = v.first),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              song
                  ? tr('Cả bài: {0} đoạn, {1} ô nhịp ≈ {2}.', [b.song.length, b.songBars, _fmt(sec)])
                  : tr('Độ dài: {0} ô nhịp ≈ {1} giây — lặp liền mạch.', [bars, sec.toStringAsFixed(1)]),
              style: tt.bodySmall?.copyWith(color: s.textMuted),
            ),
            const SizedBox(height: 14),
            _option(
              icon: Icons.graphic_eq_rounded,
              title: tr('WAV – file âm thanh'),
              subtitle: tr('44.1 kHz/16-bit. Nghe ngay, gửi bạn bè, kéo vào DAW.'),
              onTap: busy ? null : () => _do(false),
            ),
            const SizedBox(height: 10),
            _option(
              icon: Icons.piano_rounded,
              title: tr('MIDI – nốt nhạc cho DAW'),
              subtitle: tr('4 track: trống (kênh 10), bass, hợp âm, giai điệu. Mở trong FL Studio, Ableton, Logic… để thay tiếng.'),
              onTap: busy ? null : () => _do(true),
            ),
            if (busy) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
          ],
        ),
      ),
    );
  }

  static String _fmt(double sec) => '${sec ~/ 60}:${(sec % 60).round().toString().padLeft(2, '0')}';

  Widget _option({required IconData icon, required String title, required String subtitle, VoidCallback? onTap}) {
    final s = context.style;
    return Material(
      color: Color.alphaBlend(s.card, s.cardHigh),
      borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: s.primary, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: s.textMuted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: s.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
