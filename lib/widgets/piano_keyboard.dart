import 'package:material_ui/material_ui.dart';

import '../services/music_theory.dart';

/// Bàn phím piano có thể bấm, tô màu các nốt.
class PianoKeyboard extends StatelessWidget {
  final int startMidi; // nên là nốt C
  final int octaves;
  final Map<int, Color> highlights;
  final Set<int> pressed;
  final void Function(int midi)? onTap;
  final bool showLabels;
  final double height;

  const PianoKeyboard({
    super.key,
    this.startMidi = 48,
    this.octaves = 2,
    this.highlights = const {},
    this.pressed = const {},
    this.onTap,
    this.showLabels = true,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final whites = <int>[];
    for (var m = startMidi; m <= startMidi + octaves * 12; m++) {
      if (!isBlack(m)) whites.add(m);
    }
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, c) {
        final ww = c.maxWidth / whites.length;
        final bw = ww * 0.62;
        final children = <Widget>[];
        for (var i = 0; i < whites.length; i++) {
          final m = whites[i];
          children.add(Positioned(
            left: i * ww,
            top: 0,
            width: ww,
            height: height,
            child: _key(context, m, false, ww),
          ));
        }
        for (var i = 0; i < whites.length; i++) {
          final m = whites[i] + 1;
          if (m <= startMidi + octaves * 12 && isBlack(m)) {
            children.add(Positioned(
              left: (i + 1) * ww - bw / 2,
              top: 0,
              width: bw,
              height: height * 0.6,
              child: _key(context, m, true, bw),
            ));
          }
        }
        return Stack(children: children);
      }),
    );
  }

  Widget _key(BuildContext context, int m, bool black, double w) {
    final hl = highlights[m];
    final isPressed = pressed.contains(m);
    Color bg = black ? const Color(0xFF1B1B22) : const Color(0xFFF4F4F6);
    if (hl != null) bg = black ? Color.lerp(bg, hl, 0.75)! : Color.lerp(bg, hl, 0.6)!;
    if (isPressed) bg = Theme.of(context).colorScheme.primary;
    final label = noteNames[m % 12] + (m % 12 == 0 ? '${m ~/ 12 - 1}' : '');
    return GestureDetector(
      onTapDown: onTap == null ? null : (_) => onTap!(m),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        margin: EdgeInsets.symmetric(horizontal: black ? 0 : 0.8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
          border: Border.all(color: Colors.black54, width: 0.6),
        ),
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 6),
        child: showLabels && (!black || w > 22)
            ? FittedBox(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: hl != null ? FontWeight.bold : FontWeight.normal,
                    color: black || isPressed ? Colors.white70 : Colors.black87,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
