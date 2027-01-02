import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../theme/app_style.dart';
import 'figures.dart';
import '../l10n/lang.dart';

class BlockView extends StatelessWidget {
  final Block block;
  const BlockView(this.block, {super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final body = tt.bodyLarge?.copyWith(height: 1.5);
    switch (block) {
      case H(:final text):
        final st = context.style;
        return Padding(
          padding: const EdgeInsets.only(top: 26, bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 22,
                margin: const EdgeInsets.only(right: 10, top: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [st.primary, st.secondary]),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: st.glowOf(st.primary, blur: 8),
                ),
              ),
              Expanded(child: Text(text, style: tt.titleLarge?.copyWith(fontSize: 20))),
            ],
          ),
        );
      case P(:final text):
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(text, style: body),
        );
      case Bullets(:final items, :final numbered):
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 26,
                        child: numbered
                            ? CircleAvatar(
                                radius: 10,
                                backgroundColor: cs.primaryContainer,
                                child: Text('${i + 1}', style: TextStyle(fontSize: 11, color: cs.onPrimaryContainer)),
                              )
                            : Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Icon(Icons.circle, size: 7, color: cs.primary),
                              ),
                      ),
                      Expanded(child: Text(items[i], style: body)),
                    ],
                  ),
                ),
            ],
          ),
        );
      case Tip(:final text):
        return _callout(context, Icons.lightbulb_rounded, tr('Mẹo'), text, Colors.amber);
      case Warn(:final text):
        return _callout(context, Icons.warning_amber_rounded, tr('Lưu ý'), text, Colors.redAccent);
      case Example(:final title, :final text):
        return _callout(context, Icons.headphones_rounded, title, text, Colors.lightBlueAccent);
      case Formula(:final text, :final caption):
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.secondaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(context.style.radius < 10 ? 4 : 14),
            border: Border.all(color: cs.secondary.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontFamily: 'JetBrainsMono', fontSize: 15),
              ),
              if (caption != null) ...[const SizedBox(height: 6), Text(caption, textAlign: TextAlign.center, style: tt.bodySmall)],
            ],
          ),
        );
      case Fig(:final figure, :final caption):
        return FigureView(figure, caption);
      case TableBlock(:final rows):
        return _FitTable(rows);
    }
  }

  Widget _callout(BuildContext context, IconData icon, String title, String text, Color color) {
    final tt = Theme.of(context).textTheme;
    final ink = context.style.ink(color);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.style.radius < 10 ? 4 : 12),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ink, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tt.titleSmall?.copyWith(color: ink, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(text, style: tt.bodyMedium?.copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bảng tự chia cột cho vừa màn hình; chỉ cuộn ngang khi có chữ không thể ngắt nhỏ hơn.
class _FitTable extends StatelessWidget {
  final List<List<String>> rows;
  const _FitTable(this.rows);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cols = rows.first.length;
    final pad = cols >= 4 ? 6.0 : 10.0;
    final base = DefaultTextStyle.of(context).style.copyWith(fontSize: cols >= 4 ? 12.5 : 13.5);
    final head = base.copyWith(fontWeight: FontWeight.bold);
    final scaler = MediaQuery.textScalerOf(context);

    double measure(String text, TextStyle style) {
      final p = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final w = p.width.ceilToDouble() + pad * 2 + 1;
      p.dispose();
      return w;
    }

    // min: từ dài nhất của cột; natural: cả ô trên một dòng.
    final min = List.filled(cols, 0.0);
    final natural = List.filled(cols, 0.0);
    for (var r = 0; r < rows.length; r++) {
      final style = r == 0 ? head : base;
      for (var c = 0; c < cols; c++) {
        for (final word in rows[r][c].split(RegExp(r' |(?<=[/→])'))) {
          min[c] = math.max(min[c], measure(word, style));
        }
        natural[c] = math.max(natural[c], math.max(min[c], math.min(260, measure(rows[r][c], style))));
      }
    }
    final sumMin = min.fold(0.0, (a, b) => a + b);
    final sumNatural = natural.fold(0.0, (a, b) => a + b);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final avail = box.maxWidth - 2;
          final List<double> widths;
          if (sumNatural <= avail) {
            widths = [for (final w in natural) w * avail / sumNatural];
          } else if (sumMin <= avail) {
            final extra = (avail - sumMin) / (sumNatural - sumMin);
            widths = [for (var c = 0; c < cols; c++) min[c] + (natural[c] - min[c]) * extra];
          } else {
            widths = natural;
          }
          final table = DecoratedBox(
            decoration: BoxDecoration(
              color: context.style.card,
              border: Border.all(color: cs.outlineVariant),
              borderRadius: BorderRadius.circular(context.style.radius < 10 ? 4 : 12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Table(
                columnWidths: {for (var c = 0; c < cols; c++) c: FixedColumnWidth(widths[c])},
                border: TableBorder(horizontalInside: BorderSide(color: cs.outlineVariant)),
                children: [
                  for (var r = 0; r < rows.length; r++)
                    TableRow(
                      decoration: r == 0 ? BoxDecoration(color: cs.surfaceContainerHighest) : null,
                      children: [
                        for (final cell in rows[r])
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
                            child: Text(cell, style: r == 0 ? head : base),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          );
          return sumMin <= avail || sumNatural <= avail ? table : SingleChildScrollView(scrollDirection: Axis.horizontal, child: table);
        },
      ),
    );
  }
}
