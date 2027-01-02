import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../models/course.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../tools/tool_registry.dart';
import '../widgets/pill_nav_bar.dart';
import '../widgets/styled.dart';
import 'genre_screens.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';
import 'progress_screen.dart';
import 'style_picker_screen.dart';
import '../l10n/lang.dart';
import '../widgets/lang_switch.dart';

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
    final pages = [
      LearnPage(onSeeTools: () => setState(() => tab = 1), onSeeProgress: () => setState(() => tab = 3)),
      const ToolsPage(),
      const GlossaryScreen(),
      const ProgressScreen(),
    ];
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
                for (final d in dests) NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(tr(d.$3))),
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
        items: [for (final d in dests) PillNavItem(d.$1, d.$2, tr(d.$3))],
      ),
    );
  }
}

// =====================================================================
class LearnPage extends StatelessWidget {
  final VoidCallback? onSeeTools;
  final VoidCallback? onSeeProgress;
  const LearnPage({super.key, this.onSeeTools, this.onSeeProgress});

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
                            s.label(tr('Xin chào, Producer 👋')),
                            style: tt.bodyMedium?.copyWith(color: s.textMuted, letterSpacing: s.uppercaseLabels ? 1 : 0),
                          ),
                          const SizedBox(height: 2),
                          // Thu nhỏ cho vừa một dòng trên màn hình hẹp.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('Production Academy', maxLines: 1, style: tt.headlineSmall),
                          ),
                        ],
                      ),
                    ),
                    _StreakChip(streak: p.streak, active: p.studiedToday, onTap: onSeeProgress),
                    const SizedBox(width: 6),
                    const LangButton(),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: tr('Đổi giao diện'),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StylePickerScreen())),
                      icon: const Icon(Icons.palette_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _HeroCard(next: next, completed: completed, total: lessons.length),
                const SizedBox(height: 14),
                DailyGoalCard(onTap: onSeeProgress),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatTile(icon: Icons.menu_book_rounded, color: s.primary, value: '$completed/${lessons.length}', label: tr('Bài học')),
                    const SizedBox(width: 10),
                    _StatTile(icon: Icons.build_rounded, color: s.secondary, value: '$practiceDone/$practiceTotal', label: tr('Bài tập')),
                    const SizedBox(width: 10),
                    _StatTile(icon: Icons.emoji_events_rounded, color: s.tertiary, value: '$quizPassed', label: tr('Quiz đạt')),
                  ],
                ),
                SectionTitle(tr('Lộ trình học')),
                for (var i = 0; i < allLevels.length; i++) _LevelCard(index: i),
                SectionTitle(
                  tr('Phòng thực hành'),
                  trailing: TextButton(onPressed: onSeeTools, child: Text(tr('Xem tất cả'))),
                ),
                SizedBox(
                  height: textBoxHeight(context, 170, 76),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => SizedBox(width: 150, child: _ToolTile(tool: tools[i], compact: true)),
                  ),
                ),
                const GenreHomeSection(),
                SectionTitle(tr('Mẹo hôm nay')),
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

class _StreakChip extends StatelessWidget {
  final int streak;
  final bool active;
  final VoidCallback? onTap;
  const _StreakChip({required this.streak, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final c = active ? s.tertiary : s.textMuted;
    return Semantics(
      button: true,
      label: tr('Chuỗi {0} ngày', [streak]),
      child: Material(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 100),
        child: InkWell(
          borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 100),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, size: 20, color: c),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: TextStyle(fontWeight: FontWeight.w800, color: c, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const _weekdaysEn = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

/// Thẻ mục tiêu ngày: vòng XP hôm nay, chuỗi ngày, danh hiệu và 7 ngày gần nhất.
class DailyGoalCard extends StatelessWidget {
  final VoidCallback? onTap;
  const DailyGoalCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) {
        final p = ProgressService.instance;
        final goalPct = (p.todayXp / p.dailyGoal).clamp(0.0, 1.0);
        final next = p.nextRank;
        final String status;
        if (p.goalMetToday) {
          status = tr('Đã đạt mục tiêu hôm nay 🎉');
        } else if (p.streakAtRisk) {
          status = tr('Học hôm nay để giữ chuỗi {0} ngày!', [p.streak]);
        } else {
          status = tr('Còn {0} XP để đạt mục tiêu ngày', [p.dailyGoal - p.todayXp]);
        }
        return StyledCard(
          onTap: onTap,
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              Row(
                children: [
                  ProgressRing(
                    value: goalPct,
                    color: p.goalMetToday ? s.levelColor(0) : s.primary,
                    size: 64,
                    stroke: 6,
                    center: Padding(
                      padding: const EdgeInsets.all(8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${p.todayXp}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, height: 1)),
                            Text('/${p.dailyGoal} XP', style: tt.labelSmall?.copyWith(color: s.textMuted, fontSize: 9)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.local_fire_department_rounded, color: s.tertiary, size: 20),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                tr('{0} ngày liên tiếp', [p.streak]),
                                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(status, style: tt.bodySmall?.copyWith(color: p.streakAtRisk ? s.primary : s.textMuted)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text('${p.rank.emoji} ${p.rank.title}', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Text('${p.totalXp} XP', style: tt.labelSmall?.copyWith(color: s.textMuted)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        StyledProgressBar(value: p.rankProgress, color: s.secondary, height: 5),
                        if (next != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            tr('Còn {0} XP → {1} {2}', [next.minXp - p.totalXp, next.emoji, next.title]),
                            style: tt.labelSmall?.copyWith(color: s.textMuted, fontSize: 10.5),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WeekStrip(days: p.lastDays(7), goal: p.dailyGoal),
            ],
          ),
        );
      },
    );
  }
}

/// 7 ô ngày: đậm = đạt mục tiêu, nhạt = có học, viền = hôm nay.
class WeekStrip extends StatelessWidget {
  final List<(DateTime, int)> days;
  final int goal;
  const WeekStrip({super.key, required this.days, required this.goal});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    return Row(
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Column(
              children: [
                Text(
                  (isEn ? _weekdaysEn : _weekdays)[days[i].$1.weekday - 1],
                  style: TextStyle(
                    fontSize: 10.5,
                    color: s.textMuted,
                    fontWeight: i == days.length - 1 ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: s.radius < 10 ? BoxShape.rectangle : BoxShape.circle,
                    gradient: days[i].$2 >= goal ? s.hero : null,
                    color: days[i].$2 >= goal
                        ? null
                        : (days[i].$2 > 0 ? s.primary.withValues(alpha: 0.22) : s.text.withValues(alpha: 0.06)),
                    border: i == days.length - 1 ? Border.all(color: s.primary, width: 1.6) : null,
                  ),
                  child: days[i].$2 > 0
                      ? Icon(
                          days[i].$2 >= goal ? Icons.check_rounded : Icons.local_fire_department_rounded,
                          size: 15,
                          color: days[i].$2 >= goal ? s.onHero : s.primary,
                        )
                      : null,
                ),
              ],
            ),
          ),
      ],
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
                            n == null ? tr('HOÀN THÀNH 🎉') : (completed == 0 ? tr('BẮT ĐẦU HÀNH TRÌNH') : tr('TIẾP TỤC HỌC')),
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
                  n?.$2.title ?? tr('Bạn đã hoàn thành toàn bộ khóa học!'),
                  style: tt.headlineSmall?.copyWith(color: s.onHero, fontSize: 24),
                ),
                const SizedBox(height: 4),
                if (n != null)
                  Text(
                    tr('{0} · Bài {1} · {2} phút', [n.$1.title, n.$1.lessons.indexOf(n.$2) + 1, n.$2.minutes]),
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
                    label: Text(tr('Học ngay')),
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
                colors: _onC(c) == Colors.white
                    ? [Color.lerp(c, Colors.black, 0.08)!, Color.lerp(c, Colors.black, 0.3)!]
                    : [Color.lerp(c, Colors.white, 0.25)!, c],
              ),
              borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 16),
              boxShadow: s.glowOf(c),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    tr('CẤP'),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _onC(c), letterSpacing: 1),
                  ),
                  Text(
                    '${index + 1}',
                    style: TextStyle(fontFamily: s.headingFont, fontSize: 28, fontWeight: FontWeight.w700, color: _onC(c), height: 1.1),
                  ),
                ],
              ),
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
                  tr('{0} bài · {1} phút · {2}%', [
                    l.lessons.length,
                    l.lessons.fold<int>(0, (a, e) => a + e.minutes),
                    (prog * 100).round(),
                  ]),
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

Color _onC(Color c) => c.computeLuminance() > 0.3 ? const Color(0xFF14081F) : Colors.white;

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
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
            maxLines: 2,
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
            Text(tr('Phòng thực hành'), style: tt.headlineSmall),
            const SizedBox(height: 4),
            Text(
              tr('{0} công cụ tương tác với âm thanh thật, được tổng hợp ngay trong app.', [tools.length]),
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
                        height: textBoxHeight(context, 188, 94),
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
