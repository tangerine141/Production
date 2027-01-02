import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';
import '../widgets/styled.dart';
import '../l10n/lang.dart';
import '../widgets/lang_switch.dart';

class StylePickerScreen extends StatelessWidget {
  const StylePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StyleController.instance,
      builder: (context, _) => AppScaffold(
        appBar: AppBar(title: Text(tr('Giao diện'))),
        body: MaxWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                tr('Chọn phong cách bạn thích. Có thể đổi lại bất cứ lúc nào.'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.style.textMuted),
              ),
              const SizedBox(height: 16),
              const StyledCard(child: LanguageSelector()),
              const SizedBox(height: 10),
              const StyledCard(child: ThemeModeSelector()),
              const SizedBox(height: 4),
              for (final t in appStyles.values)
                _StyleCard(
                  t: t.id == StyleController.instance.id && Theme.of(context).brightness == Brightness.dark ? (darkStyles[t.id] ?? t) : t,
                  selected: StyleController.instance.id == t.id,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chọn chế độ Sáng / Tối / Theo hệ thống.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final c = StyleController.instance;
    final s = context.style;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dark_mode_outlined, color: s.primary),
              const SizedBox(width: 10),
              Text(tr('Chế độ màu'), style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.light, label: Text(tr('Sáng'))),
                ButtonSegment(value: ThemeMode.dark, label: Text(tr('Tối'))),
                ButtonSegment(value: ThemeMode.system, label: Text(tr('Tự động'))),
              ],
              selected: {c.hasDark ? c.mode : ThemeMode.light},
              onSelectionChanged: c.hasDark ? (v) => c.setMode(v.first) : null,
            ),
          ),
          if (!c.hasDark) ...[
            const SizedBox(height: 8),
            Text(tr('Chế độ tối hiện có cho Pastel Pop.'), style: TextStyle(fontSize: 12, color: s.textMuted)),
          ],
        ],
      ),
    );
  }
}

/// Thẻ xem trước được vẽ bằng chính token của style đó.
class _StyleCard extends StatelessWidget {
  final StyleTokens t;
  final bool selected;
  const _StyleCard({required this.t, required this.selected});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(t.radius);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: () => StyleController.instance.set(t.id),
          child: Container(
            decoration: BoxDecoration(
              gradient: t.background,
              borderRadius: r,
              border: Border.all(color: selected ? t.primary : t.cardBorder, width: selected ? 2.5 : 1),
              boxShadow: selected ? [BoxShadow(color: t.primary.withValues(alpha: 0.35), blurRadius: 18)] : t.cardShadow,
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.name,
                        style: TextStyle(fontFamily: t.headingFont, fontWeight: FontWeight.w700, fontSize: 20, color: t.text),
                      ),
                    ),
                    if (selected) Icon(Icons.check_circle_rounded, color: t.primary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  t.tagline,
                  style: TextStyle(fontFamily: 'BeVietnamPro', fontSize: 12.5, color: t.textMuted),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 64,
                  decoration: BoxDecoration(gradient: t.hero, borderRadius: BorderRadius.circular(t.radius * 0.8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('Sản xuất âm nhạc'),
                          style: TextStyle(fontFamily: t.headingFont, fontWeight: FontWeight.w700, fontSize: 17, color: t.onHero),
                        ),
                      ),
                      SizedBox(
                        width: 90,
                        child: Opacity(opacity: 0.4, child: WaveDecor(color: t.onHero, height: 40, bars: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final c in [t.primary, t.secondary, t.tertiary, ...t.levels])
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: c,
                          shape: t.radius < 10 ? BoxShape.rectangle : BoxShape.circle,
                          border: Border.all(color: t.cardBorder),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      'Aa Bb',
                      style: TextStyle(fontFamily: t.headingFont, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
