import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/progress_service.dart';
import '../tools/tool_registry.dart';
import '../widgets/block_view.dart';
import 'quiz_view.dart';

class LessonScreen extends StatelessWidget {
  final Level level;
  final Lesson lesson;
  final int initialTab;
  const LessonScreen({super.key, required this.level, required this.lesson, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lesson.title),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'Lý thuyết'),
              Tab(icon: Icon(Icons.build_rounded), text: 'Thực hành'),
              Tab(icon: Icon(Icons.quiz_rounded), text: 'Kiểm tra'),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: TabBarView(
                children: [
                  _TheoryTab(level: level, lesson: lesson),
                  _PracticeTab(lesson: lesson),
                  QuizView(quizId: lesson.id, questions: lesson.quiz),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TheoryTab extends StatefulWidget {
  final Level level;
  final Lesson lesson;
  const _TheoryTab({required this.level, required this.lesson});

  @override
  State<_TheoryTab> createState() => _TheoryTabState();
}

class _TheoryTabState extends State<_TheoryTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l = widget.lesson;
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) {
        final done = ProgressService.instance.theoryDone(l.id);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  avatar: Icon(widget.level.icon, size: 16, color: widget.level.color),
                  label: Text(widget.level.title),
                ),
                Chip(avatar: const Icon(Icons.schedule, size: 16), label: Text('${l.minutes} phút')),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.summary, style: tt.titleMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mục tiêu bài học', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    for (final o in l.objectives)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_rounded, size: 18, color: cs.primary),
                            const SizedBox(width: 6),
                            Expanded(child: Text(o)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            for (final b in l.theory) BlockView(b),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: done ? Colors.green : null,
              ),
              onPressed: () {
                ProgressService.instance.setTheoryDone(l.id, !done);
                if (!done) {
                  DefaultTabController.of(context).animateTo(1);
                }
              },
              icon: Icon(done ? Icons.check_circle : Icons.done_all),
              label: Text(done ? 'Đã học xong lý thuyết' : 'Hoàn thành lý thuyết → Thực hành'),
            ),
          ],
        );
      },
    );
  }
}

class _PracticeTab extends StatelessWidget {
  final Lesson lesson;
  const _PracticeTab({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lesson.practice.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Thực hành ngay trong app (nút “Mở công cụ”) hoặc trên DAW của bạn. Đánh dấu ✓ khi hoàn thành.',
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            );
          }
          final idx = i - 1;
          final t = lesson.practice[idx];
          final done = ProgressService.instance.practiceDone(lesson.id, idx);
          final tool = t.toolId == null ? null : toolById(t.toolId!);
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: done ? Colors.green : cs.primaryContainer,
                        child: done
                            ? const Icon(Icons.check, size: 18, color: Colors.white)
                            : Text('${idx + 1}', style: TextStyle(color: cs.onPrimaryContainer)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(tool != null ? 'Trong app' : 'DAW', style: const TextStyle(fontSize: 11)),
                        avatar: Icon(tool != null ? Icons.phone_android : Icons.computer, size: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('🎯 ${t.goal}', style: tt.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 10),
                  for (var s = 0; s < t.steps.length; s++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 24, child: Text('${s + 1}.', style: TextStyle(color: cs.primary, fontWeight: FontWeight.bold))),
                          Expanded(child: Text(t.steps[s], style: const TextStyle(height: 1.4))),
                        ],
                      ),
                    ),
                  if (t.checkpoint != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: cs.tertiaryContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          Icon(Icons.flag_rounded, size: 18, color: cs.tertiary),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Kết quả cần đạt: ${t.checkpoint}')),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (tool != null)
                        FilledButton.tonalIcon(
                          onPressed: () => openTool(context, tool.id),
                          icon: Icon(tool.icon),
                          label: Text('Mở ${tool.name}'),
                        ),
                      TextButton.icon(
                        onPressed: () => ProgressService.instance.setPracticeDone(lesson.id, idx, !done),
                        icon: Icon(done ? Icons.check_box : Icons.check_box_outline_blank),
                        label: Text(done ? 'Đã xong' : 'Đánh dấu xong'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
