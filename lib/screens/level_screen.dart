import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';
import 'quiz_view.dart';

double levelProgress(Level l) {
  final p = ProgressService.instance;
  if (l.lessons.isEmpty) return 0;
  return l.lessons.map((s) => p.lessonProgress(s.id, s.practice.length)).reduce((a, b) => a + b) / l.lessons.length;
}

class LevelScreen extends StatelessWidget {
  final Level level;
  const LevelScreen({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      body: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final prog = levelProgress(level);
          final examBest = ProgressService.instance.quizBest('exam_${level.id}');
          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: Text('Cấp độ ${level.title}'),
                backgroundColor: level.color.withValues(alpha: 0.15),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(level.description, style: tt.bodyLarge),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: prog,
                                  minHeight: 8,
                                  color: level.color,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text('${(prog * 100).round()}%'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          for (var i = 0; i < level.lessons.length; i++) _lessonCard(context, i),
                          const SizedBox(height: 8),
                          Card(
                            color: level.color.withValues(alpha: 0.12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: Icon(Icons.workspace_premium, color: level.color, size: 36),
                              title: Text('Bài thi tổng kết: ${level.title}', style: tt.titleMedium),
                              subtitle: Text(examBest == null
                                  ? '15 câu ngẫu nhiên từ toàn bộ cấp độ'
                                  : 'Điểm cao nhất: $examBest%'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                final all = [for (final s in level.lessons) ...s.quiz]..shuffle();
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => Scaffold(
                                    appBar: AppBar(title: Text('Thi tổng kết – ${level.title}')),
                                    body: SafeArea(
                                      child: Center(
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(maxWidth: 820),
                                          child: QuizView(
                                            quizId: 'exam_${level.id}',
                                            questions: all.sublist(0, math.min(15, all.length)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ));
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _lessonCard(BuildContext context, int i) {
    final s = level.lessons[i];
    final p = ProgressService.instance;
    final prog = p.lessonProgress(s.id, s.practice.length);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final q = p.quizBest(s.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(level: level, lesson: s))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(value: prog, color: level.color, backgroundColor: cs.surfaceContainerHighest, strokeWidth: 4),
                    prog >= 0.999
                        ? Icon(Icons.check, color: level.color)
                        : Text('${i + 1}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(s.summary, style: tt.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      children: [
                        _mini(Icons.menu_book, p.theoryDone(s.id) ? 'Đã học' : '${s.minutes} phút', p.theoryDone(s.id), cs),
                        _mini(Icons.build, '${p.practiceCount(s.id)}/${s.practice.length} bài tập', p.practiceCount(s.id) >= s.practice.length, cs),
                        _mini(Icons.quiz, q == null ? '${s.quiz.length} câu' : 'Quiz $q%', (q ?? 0) >= 70, cs),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mini(IconData icon, String text, bool ok, ColorScheme cs) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: ok ? Colors.green : cs.onSurfaceVariant),
          const SizedBox(width: 3),
          Text(text, style: TextStyle(fontSize: 11.5, color: ok ? Colors.green : cs.onSurfaceVariant)),
        ],
      );
}
