import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../models/course.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import 'lesson_screen.dart';
import 'quiz_view.dart';
import '../l10n/lang.dart';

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
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final idx = levelIndex(level);
    final c = s.levelColor(idx);
    return AppScaffold(
      appBar: AppBar(),
      body: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final prog = levelProgress(level);
          final examBest = ProgressService.instance.quizBest('exam_${level.id}');
          return MaxWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s.radius + 4),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [c.withValues(alpha: 0.14), c.withValues(alpha: 0.04)],
                    ),
                    border: Border.all(color: c.withValues(alpha: 0.4)),
                    boxShadow: s.glowOf(c, blur: 24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(level.icon, c, solid: true, size: 46),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('CẤP ĐỘ {0}', [idx + 1]),
                                  style: TextStyle(color: s.ink(c), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.5),
                                ),
                                Text(level.title, style: tt.headlineSmall),
                              ],
                            ),
                          ),
                          ProgressRing(
                            value: prog,
                            color: c,
                            size: 54,
                            stroke: 5,
                            center: Text('${(prog * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(level.description, style: tt.bodyMedium?.copyWith(height: 1.5)),
                    ],
                  ),
                ),
                SectionTitle(tr('Các bài học')),
                for (final (n, chapter) in level.chapters.indexed) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Chương {0} · {1}', [n + 1, chapter.title]),
                          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: s.ink(c)),
                        ),
                        const SizedBox(height: 2),
                        Text(chapter.goal, style: tt.bodySmall?.copyWith(color: s.textMuted, height: 1.4)),
                      ],
                    ),
                  ),
                  for (final (i, lesson) in level.lessons.indexed)
                    if (chapter.lessonIds.contains(lesson.id))
                      _TimelineItem(level: level, index: i, color: c, last: lesson.id == chapter.lessonIds.last),
                ],
                const SizedBox(height: 8),
                StyledCard(
                  gradient: LinearGradient(colors: [c.withValues(alpha: 0.12), c.withValues(alpha: 0.04)]),
                  borderColor: c.withValues(alpha: 0.5),
                  onTap: () {
                    final all = [for (final x in level.lessons) ...x.quiz]..shuffle();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AppScaffold(
                          appBar: AppBar(title: Text(tr('Thi tổng kết · {0}', [level.title]))),
                          body: SafeArea(
                            child: MaxWidth(
                              child: QuizView(quizId: 'exam_${level.id}', questions: all.sublist(0, math.min(15, all.length))),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      IconBadge(Icons.workspace_premium_rounded, c, size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Bài thi tổng kết'), style: tt.titleLarge),
                            Text(
                              examBest == null ? tr('15 câu ngẫu nhiên từ toàn bộ cấp độ') : tr('Điểm cao nhất: {0}%', [examBest]),
                              style: tt.bodySmall?.copyWith(color: s.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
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

class _TimelineItem extends StatelessWidget {
  final Level level;
  final int index;
  final Color color;
  final bool last;
  const _TimelineItem({required this.level, required this.index, required this.color, required this.last});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final p = ProgressService.instance;
    final lesson = level.lessons[index];
    final prog = p.lessonProgress(lesson.id, lesson.practice.length);
    final done = prog >= 0.999;
    final q = p.quizBest(lesson.id);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                const SizedBox(height: 14),
                ProgressRing(
                  value: prog,
                  color: color,
                  size: 36,
                  stroke: 3,
                  center: done
                      ? Icon(Icons.check_rounded, color: color, size: 20)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(fontWeight: FontWeight.w800, color: s.text),
                        ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: done ? color : s.cardBorder),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StyledCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LessonScreen(level: level, lesson: lesson),
                ),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    lesson.summary,
                    style: tt.bodySmall?.copyWith(color: s.textMuted, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _Pill(
                        Icons.menu_book_rounded,
                        p.theoryDone(lesson.id) ? tr('Đã học') : tr('{0} phút', [lesson.minutes]),
                        p.theoryDone(lesson.id),
                      ),
                      _Pill(
                        Icons.build_rounded,
                        '${p.practiceCount(lesson.id)}/${lesson.practice.length}',
                        p.practiceCount(lesson.id) >= lesson.practice.length,
                      ),
                      _Pill(Icons.quiz_rounded, q == null ? tr('{0} câu', [lesson.quiz.length]) : '$q%', (q ?? 0) >= 70),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool ok;
  const _Pill(this.icon, this.text, this.ok);

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final c = ok ? s.ink(const Color(0xFF22C55E)) : s.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(s.radius < 10 ? 3 : 100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 11.5, color: c, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
