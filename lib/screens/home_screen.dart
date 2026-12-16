import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../models/course.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../tools/tool_registry.dart';
import '../widgets/pill_nav_bar.dart';
import '../widgets/styled.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';
import 'progress_screen.dart';
import 'style_picker_screen.dart';

class HomeShell extends StatefulWidget {
  final int initialTab;
  const HomeShell({super.key, this.initialTab = 0});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final pages = [LearnPage(onSeeTools: () => setState(() => tab = 1)), const ToolsPage(), const GlossaryScreen(), const ProgressScreen()];
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const dests = [
      (Icons.home_outlined, Icons.home_rounded, 'Học'),
      (Icons.tune_outlined, Icons.tune_rounded, 'Thực hành'),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Từ điển'),
      (Icons.insights_outlined, Icons.insights_rounded, 'Tiến độ'),
    ];
    final body = IndexedStack(index: tab, children: pages);
    if (wide) {
      return AppScaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: (i) => setState(() => tab = i),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: IconBadge(Icons.graphic_eq_rounded, context.style.primary, solid: true),
              ),
              destinations: [
                for (final d in dests) NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
              ],
            ),
            Expanded(child: body),
          ],
        ),
      );
    }
    return AppScaffold(
      extendBody: true,
      body: body,
      bottomNavigationBar: PillNavBar(
        selected: tab,
        onSelected: (i) => setState(() => tab = i),
        items: [for (final d in dests) PillNavItem(d.$1, d.$2, d.$3)],
      ),
    );
  }
}

// =====================================================================
class LearnPage extends StatelessWidget {
  final VoidCallback? onSeeTools;
  const LearnPage({super.key, this.onSeeTools});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final p = ProgressService.instance;
          final lessons = allLessons().toList();
          final next = lessons.where((e) => !p.lessonCompleted(e.$2.id, e.$2.practice.length)).firstOrNull;
          final completed = lessons.where((e) => p.lessonCompleted(e.$2.id, e.$2.practice.length)).length;
          final practiceTotal = lessons.fold<int>(0, (a, e) => a + e.$2.practice.length);
          final practiceDone = lessons.fold<int>(0, (a, e) => a + p.practiceCount(e.$2.id));
          final quizPassed = lessons.where((e) => (p.quizBest(e.$2.id) ?? 0) >= 70).length;
          return MaxWidth(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.label('Xin chào, Producer 👋'),
                            style: tt.bodyMedium?.copyWith(color: s.textMuted, letterSpacing: s.uppercaseLabels ? 1 : 0),
                          ),
                          const SizedBox(height: 2),
                          Text('Production Academy', style: tt.headlineSmall),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Đổi giao diện',
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StylePickerScreen())),
                      icon: const Icon(Icons.palette_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _HeroCard(next: next, completed: completed, total: lessons.length),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatTile(icon: Icons.menu_book_rounded, color: s.primary, value: '$completed/${lessons.length}', label: 'Bài học'),
                    const SizedBox(width: 10),
                    _StatTile(icon: Icons.build_rounded, color: s.secondary, value: '$practiceDone/$practiceTotal', label: 'Bài tập'),
                    const SizedBox(width: 10),
                    _StatTile(icon: Icons.emoji_events_rounded, color: s.tertiary, value: '$quizPassed', label: 'Quiz đạt'),
                  ],
                ),
                const SectionTitle('Lộ trình học'),
                for (var i = 0; i < allLevels.length; i++) _LevelCard(index: i),
                SectionTitle(
                  'Phòng thực hành',
                  trailing: TextButton(onPressed: onSeeTools, child: const Text('Xem tất cả')),
                ),
                SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => SizedBox(width: 150, child: _ToolTile(tool: tools[i], compact: true)),
                  ),
                ),
                const SectionTitle('Mẹo hôm nay'),
                StyledCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(Icons.lightbulb_rounded, s.tertiary, size: 40),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          dailyTips[DateTime.now().difference(DateTime(2024)).inDays % dailyTips.length],
                          style: tt.bodyMedium?.copyWith(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final (Level, Lesson)? next;
  final int completed, total;
  const _HeroCard({required this.next, required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final n = next;
    final pct = total == 0 ? 0.0 : completed / total;
    return Container(
      decoration: BoxDecoration(
        gradient: s.hero,
        borderRadius: BorderRadius.circular(s.radius + 4),
        boxShadow: [
          ...s.glowOf(s.primary, blur: 30),
          if (s.brightness == Brightness.light)
            BoxShadow(color: s.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: 16,
            bottom: 18,
            width: 130,
            child: Opacity(opacity: 0.25, child: WaveDecor(color: s.onHero, height: 44, bars: 16)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: s.onHero.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(s.radius < 10 ? 3 : 100),
                          ),
                          child: Text(
                            n == null ? 'HOÀN THÀNH 🎉' : (completed == 0 ? 'BẮT ĐẦU HÀNH TRÌNH' : 'TIẾP TỤC HỌC'),
                            style: TextStyle(color: s.onHero, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ProgressRing(
                      value: pct,
                      color: s.onHero,
                      size: 52,
                      stroke: 5,
                      center: Text(
                        '${(pct * 100).round()}%',
                        style: TextStyle(color: s.onHero, fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  n?.$2.title ?? 'Bạn đã hoàn thành toàn bộ khóa học!',
                  style: tt.headlineSmall?.copyWith(color: s.onHero, fontSize: 24),
                ),
                const SizedBox(height: 4),
                if (n != null)
                  Text(
                    '${n.$1.title} · Bài ${n.$1.lessons.indexOf(n.$2) + 1} · ${n.$2.minutes} phút',
                    style: TextStyle(color: s.onHero.withValues(alpha: 0.85)),
                  ),
                const SizedBox(height: 16),
                if (n != null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: s.onHero,
                      foregroundColor: s.onHero.computeLuminance() > 0.5 ? s.primary : Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LessonScreen(level: n.$1, lesson: n.$2),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Học ngay'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value, label;
  const _StatTile({required this.icon, required this.color, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: StyledCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon, color, size: 32),
            const SizedBox(height: 10),
            Text(value, style: tt.titleLarge?.copyWith(fontSize: 18)),
            Text(context.style.label(label), style: tt.bodySmall?.copyWith(color: context.style.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int index;
  const _LevelCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final l = allLevels[index];
    final c = s.levelColor(index);
    final prog = levelProgress(l);
    return StyledCard(
      borderColor: c.withValues(alpha: 0.35),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LevelScreen(level: l))),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 72,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c, Color.lerp(c, Colors.black, 0.25)!],
              ),
              borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 16),
              boxShadow: s.glowOf(c),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'CẤP',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _onC(c), letterSpacing: 1),
                ),
                Text(
                  '${index + 1}',
                  style: TextStyle(fontFamily: s.headingFont, fontSize: 28, fontWeight: FontWeight.w700, color: _onC(c), height: 1.1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.title, style: tt.titleLarge),
                const SizedBox(height: 2),
                Text(l.subtitle, style: tt.bodySmall?.copyWith(color: s.textMuted)),
                const SizedBox(height: 10),
                StyledProgressBar(value: prog, color: c),
                const SizedBox(height: 6),
                Text(
                  '${l.lessons.length} bài · ${l.lessons.fold<int>(0, (a, e) => a + e.minutes)} phút · ${(prog * 100).round()}%',
                  style: tt.labelSmall?.copyWith(color: s.textMuted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: s.textMuted),
        ],
      ),
    );
  }
}

Color _onC(Color c) => c.computeLuminance() > 0.45 ? Colors.black87 : Colors.white;

class _ToolTile extends StatelessWidget {
  final ToolInfo tool;
  final bool compact;
  const _ToolTile({required this.tool, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final c = s.id == AppStyleId.swiss ? s.levelColor(tools.indexOf(tool)) : tool.color;
    return StyledCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      onTap: () => openTool(context, tool.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBadge(tool.icon, c, size: compact ? 40 : 46),
          const SizedBox(height: 12),
          Text(
            tool.name,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            tool.description,
            style: tt.bodySmall?.copyWith(color: s.textMuted, height: 1.35),
            maxLines: compact ? 2 : 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: MaxWidth(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.paddingOf(context).bottom),
          children: [
            Text('Phòng thực hành', style: tt.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '9 công cụ tương tác với âm thanh thật, được tổng hợp ngay trong app.',
              style: tt.bodyMedium?.copyWith(color: s.textMuted),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth > 640 ? 3 : 2;
                final w = (c.maxWidth - 12 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final t in tools)
                      SizedBox(
                        width: w,
                        height: 170,
                        child: _ToolTile(tool: t),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
