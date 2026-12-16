import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';

class PillNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const PillNavItem(this.icon, this.selectedIcon, this.label);
}

/// Thanh điều hướng nổi dạng viên thuốc, nền kính mờ.
/// Mục đang chọn nở thành “viên” gradient kèm nhãn; các mục khác chỉ hiện biểu tượng.
class PillNavBar extends StatelessWidget {
  final List<PillNavItem> items;
  final int selected;
  final ValueChanged<int> onSelected;
  const PillNavBar({super.key, required this.items, required this.selected, required this.onSelected});

  static const double barHeight = 64;

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final r = BorderRadius.circular(s.radius < 10 ? s.radius : barHeight / 2);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 14),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              boxShadow: [
                BoxShadow(
                  color: (s.brightness == Brightness.dark ? Colors.black : s.secondary).withValues(
                    alpha: s.brightness == Brightness.dark ? 0.45 : 0.18,
                  ),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(color: s.primary.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: ClipRRect(
              borderRadius: r,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: barHeight,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: s.card.withValues(alpha: 0.78),
                    borderRadius: r,
                    border: Border.all(color: Colors.white.withValues(alpha: s.brightness == Brightness.dark ? 0.10 : 0.7), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          flex: i == selected ? 5 : 3,
                          child: _Item(
                            item: items[i],
                            selected: i == selected,
                            onTap: () {
                              if (i != selected) HapticFeedback.selectionClick();
                              onSelected(i);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final PillNavItem item;
  final bool selected;
  final VoidCallback onTap;
  const _Item({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final r = BorderRadius.circular(s.radius < 10 ? s.radius - 1 : 100);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            gradient: selected ? s.hero : null,
            borderRadius: r,
            boxShadow: selected ? [BoxShadow(color: s.primary.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4))] : null,
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final showLabel = selected && c.maxWidth > 86;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.0 : 0.92,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(selected ? item.selectedIcon : item.icon, size: 23, color: selected ? s.onHero : s.textMuted),
                  ),
                  if (showLabel) ...[
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: TextStyle(color: s.onHero, fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
