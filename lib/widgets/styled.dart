import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';

/// Scaffold có nền gradient theo style.
class AppScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  const AppScaffold({super.key, this.appBar, required this.body, this.bottomNavigationBar});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: s.background),
      child: Stack(
        children: [
          if (s.id == AppStyleId.synthwave || s.id == AppStyleId.neon)
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _BackdropPainter(s))),
            ),
          Scaffold(backgroundColor: Colors.transparent, appBar: appBar, body: body, bottomNavigationBar: bottomNavigationBar),
        ],
      ),
    );
  }
}

/// Họa tiết nền: lưới phối cảnh (synthwave) hoặc quầng sáng (neon).
class _BackdropPainter extends CustomPainter {
  final StyleTokens s;
  _BackdropPainter(this.s);

  @override
  void paint(Canvas canvas, Size size) {
    if (s.id == AppStyleId.neon) {
      void blob(Offset c, double r, Color col) => canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [col.withValues(alpha: 0.16), col.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
      blob(Offset(size.width * 0.95, 40), 260, s.secondary);
      blob(Offset(-40, size.height * 0.55), 280, s.primary);
      return;
    }
    // Synthwave: lưới đường chân trời ở đáy màn hình.
    final horizon = size.height * 0.72;
    final p = Paint()
      ..color = s.primary.withValues(alpha: 0.13)
      ..strokeWidth = 1;
    for (var i = 0; i < 12; i++) {
      final y = horizon + math.pow(i / 11, 2) * (size.height - horizon);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    final cx = size.width / 2;
    for (var i = -10; i <= 10; i++) {
      canvas.drawLine(Offset(cx + i * 18, horizon), Offset(cx + i * 140, size.height), p);
    }
    final sun = Offset(size.width * 0.82, size.height * 0.12);
    canvas.drawCircle(
      sun,
      90,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [s.tertiary.withValues(alpha: 0.22), s.primary.withValues(alpha: 0.05)],
        ).createShader(Rect.fromCircle(center: sun, radius: 90)),
    );
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) => old.s.id != s.id;
}

/// Thẻ theo style, có thể bấm.
class StyledCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final Color? glowColor;

  const StyledCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.color,
    this.gradient,
    this.borderColor,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final deco = s.cardDecoration(color: color, gradient: gradient, border: borderColor);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: deco.copyWith(boxShadow: [...s.cardShadow, if (glowColor != null) ...s.glowOf(glowColor!)]),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(s.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Ô biểu tượng có nền màu.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final bool solid;
  const IconBadge(this.icon, this.color, {super.key, this.size = 44, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final r = s.radius < 10 ? 4.0 : size * 0.32;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: s.brightness == Brightness.light ? 0.12 : 0.18),
        borderRadius: BorderRadius.circular(r),
        border: s.glow && !solid ? Border.all(color: color.withValues(alpha: 0.45)) : null,
        boxShadow: solid ? s.glowOf(color, blur: 14) : null,
      ),
      child: Icon(icon, color: solid ? (color.computeLuminance() > 0.45 ? Colors.black : Colors.white) : color, size: size * 0.52),
    );
  }
}

/// Tiêu đề mục.
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          if (s.id == AppStyleId.mono) Container(width: 8, height: 8, margin: const EdgeInsets.only(right: 8), color: s.primary),
          Expanded(
            child: Text(
              s.label(text),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontSize: s.uppercaseLabels ? 15 : 19, letterSpacing: s.uppercaseLabels ? 1.2 : s.headingLetterSpacing),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Vòng tiến độ có chữ ở giữa.
class ProgressRing extends StatelessWidget {
  final double value;
  final Color color;
  final double size;
  final Widget? center;
  final double stroke;
  const ProgressRing({super.key, required this.value, required this.color, this.size = 48, this.center, this.stroke = 4});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: stroke,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
              strokeCap: StrokeCap.round,
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

/// Thanh tiến độ bo tròn.
class StyledProgressBar extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;
  const StyledProgressBar({super.key, required this.value, this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final c = color ?? s.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(s.radius < 10 ? 1 : height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: c.withValues(alpha: 0.15)),
            FractionallySizedBox(
              widthFactor: value.clamp(0, 1),
              child: Container(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [c, Color.lerp(c, Colors.white, s.glow ? 0.35 : 0.15)!])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Họa tiết sóng âm trang trí (thanh equalizer).
class WaveDecor extends StatelessWidget {
  final Color color;
  final int bars;
  final double height;
  const WaveDecor({super.key, required this.color, this.bars = 28, this.height = 56});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: CustomPaint(painter: _WavePainter(color, bars), size: Size.infinite),
  );
}

class _WavePainter extends CustomPainter {
  final Color color;
  final int bars;
  _WavePainter(this.color, this.bars);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / bars;
    final p = Paint()..color = color;
    for (var i = 0; i < bars; i++) {
      final t = i / bars;
      final v = (0.35 + 0.65 * (math.sin(t * 11.3) * 0.5 + 0.5) * (math.sin(t * 3.7 + 1) * 0.4 + 0.6)).clamp(0.12, 1.0);
      final h = size.height * v;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * w + w * 0.2, (size.height - h) / 2, w * 0.6, h), Radius.circular(w * 0.3)),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.color != color;
}

/// Giới hạn bề rộng nội dung trên màn hình lớn.
class MaxWidth extends StatelessWidget {
  final Widget child;
  final double width;
  const MaxWidth({super.key, required this.child, this.width = 860});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
