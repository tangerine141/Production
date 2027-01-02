import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import '../l10n/lang.dart';

class QuizView extends StatefulWidget {
  final String quizId;
  final List<QuizQuestion> questions;
  final bool shuffle;

  /// Phần thêm ở màn kết quả (ví dụ nút sang bài tiếp); nhận vào đã đạt hay chưa.
  final Widget Function(bool passed)? footer;
  const QuizView({super.key, required this.quizId, required this.questions, this.shuffle = true, this.footer});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> with AutomaticKeepAliveClientMixin {
  late List<QuizQuestion> qs;
  int index = 0;
  int? selected;
  int score = 0;
  bool done = false;
  bool started = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    qs = [...widget.questions];
    if (widget.shuffle) qs.shuffle();
    index = 0;
    selected = null;
    score = 0;
    done = false;
  }

  void _select(int i) {
    if (selected != null) return;
    setState(() {
      selected = i;
      if (i == qs[index].answer) score++;
    });
  }

  void _next() {
    if (index + 1 >= qs.length) {
      final pct = (score * 100 / qs.length).round();
      ProgressService.instance.recordQuiz(widget.quizId, pct);
      setState(() => done = true);
    } else {
      setState(() {
        index++;
        selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final best = ProgressService.instance.quizBest(widget.quizId);

    if (!started) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBadge(Icons.quiz_rounded, cs.primary, size: 84, solid: true),
              const SizedBox(height: 12),
              Text(tr('{0} câu hỏi', [qs.length]), style: tt.headlineSmall),
              const SizedBox(height: 4),
              Text(tr('Đạt ≥ 70% để hoàn thành phần kiểm tra.'), style: tt.bodyMedium),
              if (best != null) Text(tr('Điểm cao nhất: {0}%', [best]), style: tt.bodyMedium?.copyWith(color: cs.primary)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => setState(() => started = true),
                icon: const Icon(Icons.play_arrow),
                label: Text(tr('Bắt đầu')),
              ),
            ],
          ),
        ),
      );
    }

    if (done) {
      final pct = (score * 100 / qs.length).round();
      final pass = pct >= 70;
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(pass ? Icons.emoji_events_rounded : Icons.refresh_rounded, size: 72, color: pass ? Colors.amber : cs.error),
              const SizedBox(height: 12),
              Text('$score / ${qs.length}  ($pct%)', style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                pass ? tr('Tuyệt vời! Bạn đã nắm vững bài này.') : tr('Hãy xem lại phần lý thuyết và thử lại nhé.'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (widget.footer != null) ...[widget.footer!(pass), const SizedBox(height: 10)],
              if (pass && widget.footer != null)
                TextButton.icon(onPressed: () => setState(_reset), icon: const Icon(Icons.replay), label: Text(tr('Làm lại')))
              else
                FilledButton.icon(onPressed: () => setState(_reset), icon: const Icon(Icons.replay), label: Text(tr('Làm lại'))),
            ],
          ),
        ),
      );
    }

    final q = qs[index];
    return ListView(
      // Mỗi câu một danh sách mới, để sang câu tiếp luôn bắt đầu từ đầu trang.
      key: ValueKey('question-$index'),
      padding: const EdgeInsets.all(16),
      children: [
        StyledProgressBar(value: (index + (selected != null ? 1 : 0)) / qs.length, height: 8),
        const SizedBox(height: 12),
        Text(tr('Câu {0}/{1}', [index + 1, qs.length]), style: tt.labelLarge?.copyWith(color: cs.primary)),
        const SizedBox(height: 8),
        Text(q.question, style: tt.titleLarge),
        const SizedBox(height: 16),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: String.fromCharCode(65 + i),
              text: q.options[i],
              state: selected == null
                  ? _OptState.idle
                  : i == q.answer
                  ? _OptState.correct
                  : i == selected
                  ? _OptState.wrong
                  : _OptState.dim,
              onTap: () => _select(i),
            ),
          ),
        if (selected != null) ...[
          Card(
            color: selected == q.answer ? Colors.green.withValues(alpha: 0.15) : cs.errorContainer.withValues(alpha: 0.6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(selected == q.answer ? Icons.check_circle : Icons.info, color: selected == q.answer ? Colors.green : cs.error),
                  const SizedBox(width: 10),
                  Expanded(child: Text(q.explanation)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _next, child: Text(index + 1 >= qs.length ? tr('Xem kết quả') : tr('Câu tiếp theo'))),
        ],
      ],
    );
  }
}

enum _OptState { idle, correct, wrong, dim }

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final _OptState state;
  final VoidCallback onTap;
  const _OptionTile({required this.label, required this.text, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, border) = switch (state) {
      _OptState.idle => (cs.surfaceContainerHigh, cs.outlineVariant),
      _OptState.correct => (Colors.green.withValues(alpha: 0.2), Colors.green),
      _OptState.wrong => (cs.errorContainer, cs.error),
      _OptState.dim => (cs.surfaceContainer, cs.outlineVariant.withValues(alpha: 0.4)),
    };
    final r = BorderRadius.circular(context.style.radius < 10 ? 4 : 14);
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(color: border, width: 1.4),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: state == _OptState.idle ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: border.withValues(alpha: 0.3),
                child: Text(label, style: const TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
              if (state == _OptState.correct) const Icon(Icons.check, color: Colors.green),
              if (state == _OptState.wrong) Icon(Icons.close, color: cs.error),
            ],
          ),
        ),
      ),
    );
  }
}
