import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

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
          final theory = lessons.where((e) => p.theoryDone(e.$2.id)).length;
          final practiceTotal = lessons.fold<int>(0, (a, e) => a + e.$2.practice.length);
          final practice = lessons.fold<int>(0, (a, e) => a + p.practiceCount(e.$2.id));
          final quizPassed = lessons.where((e) => (p.quizBest(e.$2.id) ?? 0) >= 70).length;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Tiến độ của bạn', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _stat(context, Icons.menu_book, '$theory/${lessons.length}', 'Lý thuyết'),
                      _stat(context, Icons.build, '$practice/$practiceTotal', 'Bài tập'),
                      _stat(context, Icons.quiz, '$quizPassed/${lessons.length}', 'Quiz đạt'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  for (final l in allLevels) ...[
                    Row(
                      children: [
                        Icon(l.icon, color: l.color),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
                        Text('${(levelProgress(l) * 100).round()}%'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final s in l.lessons)
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.only(left: 32),
                        title: Text(s.title),
                        subtitle: LinearProgressIndicator(
                          value: p.lessonProgress(s.id, s.practice.length),
                          color: l.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        trailing: Text(p.quizBest(s.id) == null ? '–' : '${p.quizBest(s.id)}%'),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(level: l, lesson: s))),
                      ),
                    if (p.quizBest('exam_${l.id}') != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 32, bottom: 8),
                        child: Text('Thi tổng kết: ${p.quizBest('exam_${l.id}')}%', style: TextStyle(color: l.color)),
                      ),
                    const Divider(height: 24),
                  ],
                  Text('Kỷ lục Luyện tai EQ', style: tt.titleMedium),
                  const SizedBox(height: 4),
                  Text('Dễ: ${p.toolBest('eq_trainer_0')}%  ·  Thường: ${p.toolBest('eq_trainer_1')}%  ·  Khó: ${p.toolBest('eq_trainer_2')}%'),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: cs.error),
                    onPressed: () async {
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
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Đặt lại tiến độ'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext context, IconData icon, String value, String label) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: cs.primary),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
