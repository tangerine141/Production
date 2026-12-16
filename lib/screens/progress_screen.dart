import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';
import 'style_picker_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final p = ProgressService.instance;
          final lessons = allLessons().toList();
          final theory = lessons.where((e) => p.theoryDone(e.$2.id)).length;
          final practiceTotal = lessons.fold<int>(0, (a, e) => a + e.$2.practice.length);
          final practice = lessons.fold<int>(0, (a, e) => a + p.practiceCount(e.$2.id));
          final quizPassed = lessons.where((e) => (p.quizBest(e.$2.id) ?? 0) >= 70).length;
          return MaxWidth(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                Text('Tiến độ của bạn', style: tt.headlineSmall),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _stat(context, Icons.menu_book_rounded, s.primary, '$theory/${lessons.length}', 'Lý thuyết'),
                    const SizedBox(width: 10),
                    _stat(context, Icons.build_rounded, s.secondary, '$practice/$practiceTotal', 'Bài tập'),
                    const SizedBox(width: 10),
                    _stat(context, Icons.emoji_events_rounded, s.tertiary, '$quizPassed/${lessons.length}', 'Quiz đạt'),
                  ],
                ),
                for (var li = 0; li < allLevels.length; li++) ...[
                  SectionTitle(
                    'Cấp ${li + 1} · ${allLevels[li].title}',
                    trailing: Text(
                      '${(levelProgress(allLevels[li]) * 100).round()}%',
                      style: TextStyle(color: s.levelColor(li), fontWeight: FontWeight.w800),
                    ),
                  ),
                  StyledCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final les in allLevels[li].lessons)
                          ListTile(
                            dense: true,
                            title: Text(les.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: StyledProgressBar(
                                value: p.lessonProgress(les.id, les.practice.length),
                                color: s.levelColor(li),
                                height: 5,
                              ),
                            ),
                            trailing: Text(p.quizBest(les.id) == null ? '–' : '${p.quizBest(les.id)}%'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LessonScreen(level: allLevels[li], lesson: les),
                              ),
                            ),
                          ),
                        if (p.quizBest('exam_${allLevels[li].id}') != null)
                          ListTile(
                            dense: true,
                            leading: Icon(Icons.workspace_premium_rounded, color: s.levelColor(li)),
                            title: Text('Thi tổng kết: ${p.quizBest('exam_${allLevels[li].id}')}%'),
                          ),
                      ],
                    ),
                  ),
                ],
                const SectionTitle('Kỷ lục Luyện tai EQ'),
                StyledCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final (i, n) in [(0, 'Dễ'), (1, 'Thường'), (2, 'Khó')])
                        Column(
                          children: [
                            Text('${p.toolBest('eq_trainer_$i')}%', style: tt.titleLarge),
                            Text(n, style: tt.bodySmall?.copyWith(color: s.textMuted)),
                          ],
                        ),
                    ],
                  ),
                ),
                const SectionTitle('Cài đặt'),
                StyledCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: const Text('Giao diện'),
                        subtitle: Text(s.name),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StylePickerScreen())),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.restart_alt_rounded, color: Theme.of(context).colorScheme.error),
                        title: Text('Đặt lại tiến độ', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        onTap: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Xóa toàn bộ tiến độ?'),
                              content: const Text('Thao tác này không thể hoàn tác.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
                                FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Xóa')),
                              ],
                            ),
                          );
                          if (ok == true) await p.reset();
                        },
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

  Widget _stat(BuildContext context, IconData icon, Color c, String value, String label) {
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: StyledCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon, c, size: 32),
            const SizedBox(height: 10),
            Text(value, style: tt.titleLarge?.copyWith(fontSize: 18)),
            Text(context.style.label(label), style: tt.bodySmall?.copyWith(color: context.style.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
