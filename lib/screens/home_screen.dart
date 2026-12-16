import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../services/progress_service.dart';
import '../tools/tool_registry.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';
import 'progress_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [LearnPage(), ToolsPage(), GlossaryScreen(), ProgressScreen()];
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const dests = [
      (Icons.school_outlined, Icons.school, 'Học'),
      (Icons.handyman_outlined, Icons.handyman, 'Thực hành'),
      (Icons.menu_book_outlined, Icons.menu_book, 'Từ điển'),
      (Icons.insights_outlined, Icons.insights, 'Tiến độ'),
    ];
    final body = IndexedStack(index: tab, children: pages);
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: (i) => setState(() => tab = i),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Icon(Icons.graphic_eq_rounded, size: 36),
              ),
              destinations: [
                for (final d in dests) NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (final d in dests) NavigationDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3),
        ],
      ),
    );
  }
}

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final p = ProgressService.instance;
          final lessons = allLessons().toList();
          final next = lessons.where((e) => !p.lessonCompleted(e.$2.id, e.$2.practice.length)).firstOrNull;
          final completed = lessons.where((e) => p.lessonCompleted(e.$2.id, e.$2.practice.length)).length;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Production Academy', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                            Text('Học sản xuất âm nhạc từ A đến Z', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    color: cs.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(next == null ? 'Bạn đã hoàn thành toàn bộ khóa học! 🎉' : (completed == 0 ? 'Bắt đầu hành trình' : 'Tiếp tục học'),
                              style: tt.labelLarge?.copyWith(color: cs.onPrimaryContainer)),
                          const SizedBox(height: 4),
                          if (next != null) ...[
                            Text(next.$2.title, style: tt.titleLarge?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold)),
                            Text('${next.$1.title} · ${next.$2.minutes} phút', style: TextStyle(color: cs.onPrimaryContainer)),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => LessonScreen(level: next.$1, lesson: next.$2)),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Học ngay'),
                            ),
                          ],
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: completed / lessons.length,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          const SizedBox(height: 4),
                          Text('$completed / ${lessons.length} bài hoàn thành', style: TextStyle(color: cs.onPrimaryContainer, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Lộ trình', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < allLevels.length; i++) _levelCard(context, i),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cách học hiệu quả', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          const Text('1. Đọc Lý thuyết → 2. Làm Thực hành (trong app + trên DAW) → 3. Làm Kiểm tra ≥ 70%.\n'
                              'Mỗi ngày 20–30 phút, kết hợp luyện tai EQ 5 phút. Hoàn thành một bài nhạc mỗi tuần quan trọng hơn đọc thật nhiều!'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _levelCard(BuildContext context, int i) {
    final l = allLevels[i];
    final tt = Theme.of(context).textTheme;
    final prog = levelProgress(l);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LevelScreen(level: l))),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [l.color.withValues(alpha: 0.28), l.color.withValues(alpha: 0.04)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(radius: 28, backgroundColor: l.color, child: Icon(l.icon, color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cấp ${i + 1} · ${l.title}', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text(l.subtitle, style: tt.bodyMedium),
                    const SizedBox(height: 4),
                    Text(l.lessons.map((e) => e.title).join(' · '), style: tt.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: prog, color: l.color, minHeight: 5, borderRadius: BorderRadius.circular(3)),
                    const SizedBox(height: 2),
                    Text('${l.lessons.length} bài · ${(prog * 100).round()}%', style: tt.labelSmall),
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

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Phòng thực hành', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Các công cụ tương tác có âm thanh thật — được tạo ngay trong app.', style: tt.bodyMedium),
              const SizedBox(height: 16),
              LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth > 600 ? 2 : 1;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final t in tools)
                      SizedBox(
                        width: (c.maxWidth - 12 * (cols - 1)) / cols,
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => openTool(context, t.id),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: t.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                                    child: Icon(t.icon, color: t.color, size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(t.name, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 2),
                                        Text(t.description, style: tt.bodySmall),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
