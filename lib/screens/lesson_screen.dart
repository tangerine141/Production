import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../models/course.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../tools/tool_registry.dart';
import '../widgets/block_view.dart';
import '../widgets/styled.dart';
import 'quiz_view.dart';
import '../l10n/lang.dart';

class LessonScreen extends StatelessWidget {
  final Level level;
  final Lesson lesson;
  final int initialTab;
  const LessonScreen({super.key, required this.level, required this.lesson, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: AppScaffold(
        appBar: AppBar(
          title: Text(lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: MaxWidth(
              child: Container(
                height: 46,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: s.card,
                  borderRadius: BorderRadius.circular(s.radius < 10 ? s.radius : 100),
                  border: Border.all(color: s.cardBorder),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  labelColor: s.brightness == Brightness.light || s.primary.computeLuminance() > 0.45 ? Colors.black : Colors.white,
                  indicator: BoxDecoration(
                    color: s.brightness == Brightness.light ? s.primary.withValues(alpha: 0.14) : s.primary,
                    borderRadius: BorderRadius.circular(s.radius < 10 ? s.radius - 2 : 100),
                    boxShadow: s.glowOf(s.primary, blur: 12),
                  ),
                  labelStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700, fontSize: 13),
                  tabs: [
                    Tab(text: tr('Lý thuyết')),
                    Tab(text: tr('Thực hành')),
                    Tab(text: tr('Kiểm tra')),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: MaxWidth(
            child: TabBarView(
              children: [
                _TheoryTab(level: level, lesson: lesson),
                _PracticeTab(lesson: lesson),
                QuizView(
                  quizId: lesson.id,
                  questions: lesson.quiz,
                  footer: (passed) => NextLessonButton(lesson, primary: passed),
                ),
              ],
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
    final s = context.style;
    final l = widget.lesson;
    final c = s.levelColor(levelIndex(widget.level));
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) {
        final done = ProgressService.instance.theoryDone(l.id);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _Tag(widget.level.icon, '${s.label(tr('Cấp'))} ${levelIndex(widget.level) + 1} · ${widget.level.title}', c),
                _Tag(Icons.schedule_rounded, tr('{0} phút', [l.minutes]), s.textMuted),
                _Tag(Icons.quiz_rounded, tr('{0} câu hỏi', [l.quiz.length]), s.textMuted),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l.summary,
              style: tt.titleMedium?.copyWith(color: s.textMuted, height: 1.45, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            StyledCard(
              borderColor: c.withValues(alpha: 0.4),
              gradient: LinearGradient(colors: [c.withValues(alpha: 0.14), c.withValues(alpha: 0.03)]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flag_rounded, color: c, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        s.label(tr('Mục tiêu bài học')),
                        style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: s.ink(c)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final o in l.objectives)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_rounded, size: 18, color: c),
                          const SizedBox(width: 8),
                          Expanded(child: Text(o, style: const TextStyle(height: 1.4))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (lessonGuides[l.id] case final g?) ...[
              const SizedBox(height: 12),
              _GuideCard(Icons.emoji_objects_rounded, tr('Hiểu nôm na'), c, [Text(g.plain, style: tt.bodyLarge?.copyWith(height: 1.5))]),
              const SizedBox(height: 12),
              _GuideCard(Icons.translate_rounded, tr('Từ mới trong bài'), c, [
                for (final (term, meaning) in g.terms)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$term: ',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: meaning),
                        ],
                      ),
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
              ]),
            ],
            for (final b in l.theory) BlockView(b),
            if (lessonGuides[l.id] case final g?) ...[
              const SizedBox(height: 16),
              _GuideCard(Icons.push_pin_rounded, tr('Ghi nhớ'), c, [
                for (final (i, r) in g.recap.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${i + 1}. $r', style: const TextStyle(height: 1.4)),
                  ),
              ]),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(18),
                backgroundColor: done ? const Color(0xFF15803D) : null,
                foregroundColor: done ? Colors.white : null,
              ),
              onPressed: () {
                ProgressService.instance.setTheoryDone(l.id, !done);
                if (!done) DefaultTabController.of(context).animateTo(1);
              },
              icon: Icon(done ? Icons.check_circle_rounded : Icons.done_all_rounded),
              label: Text(done ? tr('Đã học xong lý thuyết') : tr('Hoàn thành lý thuyết → Thực hành')),
            ),
            const SizedBox(height: 10),
            NextLessonButton(l, primary: done),
          ],
        );
      },
    );
  }
}

/// Nút đi thẳng sang bài kế, không phải quay ra danh sách.
class NextLessonButton extends StatelessWidget {
  final Lesson lesson;
  final bool primary;
  const NextLessonButton(this.lesson, {super.key, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final next = nextLesson(lesson);
    final String label;
    if (next == null) {
      label = tr('Bạn đã tới bài cuối. Quay về lộ trình');
    } else {
      final sameLevel = next.$1.lessons.any((e) => e.id == lesson.id);
      label = sameLevel ? tr('Bài tiếp theo: {0}', [next.$2.title]) : tr('Sang cấp {0}: {1}', [next.$1.title, next.$2.title]);
    }
    void go() => next == null
        ? Navigator.of(context).maybePop()
        : Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => LessonScreen(level: next.$1, lesson: next.$2),
            ),
          );
    final child = Text(label, textAlign: TextAlign.center);
    const icon = Icon(Icons.arrow_forward_rounded);
    final style = ButtonStyle(padding: const WidgetStatePropertyAll(EdgeInsets.all(16)));
    return SizedBox(
      key: const Key('next-lesson'),
      width: double.infinity,
      child: primary
          ? FilledButton.icon(onPressed: go, style: style, icon: icon, label: child, iconAlignment: IconAlignment.end)
          : OutlinedButton.icon(
              onPressed: go,
              style: style.copyWith(
                side: WidgetStatePropertyAll(BorderSide(color: context.style.primary.withValues(alpha: 0.55), width: 1.4)),
              ),
              icon: icon,
              label: child,
              iconAlignment: IconAlignment.end,
            ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<Widget> children;
  const _GuideCard(this.icon, this.title, this.color, this.children);

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return StyledCard(
      borderColor: color.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.label(title),
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: s.ink(color)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Tag(this.icon, this.text, this.color);

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(s.radius < 10 ? 3 : 100),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: color == s.textMuted ? s.text : s.ink(color), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeTab extends StatelessWidget {
  final Lesson lesson;
  const _PracticeTab({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        itemCount: lesson.practice.length + 2,
        itemBuilder: (context, i) {
          if (i == lesson.practice.length + 1) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => DefaultTabController.of(context).animateTo(2),
                  icon: const Icon(Icons.quiz_rounded),
                  label: Text(tr('Làm bài kiểm tra')),
                ),
                const SizedBox(height: 10),
                NextLessonButton(lesson),
              ],
            );
          }
          if (i == 0) {
            final n = ProgressService.instance.practiceCount(lesson.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Làm ngay trong app (nút “Mở công cụ”) hoặc trên DAW của bạn, rồi đánh dấu hoàn thành.'),
                    style: tt.bodyMedium?.copyWith(color: s.textMuted, height: 1.45),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: StyledProgressBar(value: n / lesson.practice.length)),
                      const SizedBox(width: 10),
                      Text('$n/${lesson.practice.length}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            );
          }
          final idx = i - 1;
          final t = lesson.practice[idx];
          final done = ProgressService.instance.practiceDone(lesson.id, idx);
          final tool = t.toolId == null ? null : toolById(t.toolId!);
          const green = Color(0xFF22C55E);
          return StyledCard(
            margin: const EdgeInsets.only(bottom: 14),
            borderColor: done ? green.withValues(alpha: 0.5) : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done ? green : s.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 10),
                      ),
                      child: done
                          ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                          : Text(
                              '${idx + 1}',
                              style: TextStyle(color: s.primary, fontWeight: FontWeight.w800),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(t.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    Icon(tool != null ? Icons.phone_iphone_rounded : Icons.laptop_mac_rounded, size: 18, color: s.textMuted),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '🎯 ${t.goal}',
                  style: tt.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: s.textMuted),
                ),
                const SizedBox(height: 12),
                for (var k = 0; k < t.steps.length; k++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(right: 10, top: 1),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: s.primary.withValues(alpha: 0.6)),
                          ),
                          child: Text(
                            '${k + 1}',
                            style: TextStyle(fontSize: 11, color: s.primary, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(child: Text(t.steps[k], style: const TextStyle(height: 1.45))),
                      ],
                    ),
                  ),
                if (t.checkpoint != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: s.tertiary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.emoji_flags_rounded, size: 18, color: s.tertiary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(tr('Kết quả cần đạt: {0}', [t.checkpoint]), style: const TextStyle(height: 1.4))),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (tool != null)
                      FilledButton.icon(
                        onPressed: () => openTool(context, tool.id),
                        icon: Icon(tool.icon, size: 18),
                        label: Text(tr('Mở {0}', [tool.name])),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => ProgressService.instance.setPracticeDone(lesson.id, idx, !done),
                      icon: Icon(done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: done ? green : null),
                      label: Text(done ? tr('Đã xong') : tr('Đánh dấu xong')),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
