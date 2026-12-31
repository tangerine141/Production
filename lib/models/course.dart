import 'package:material_ui/material_ui.dart';

import 'figure.dart';

export '../services/dsp.dart' show Wave, DrumSound;
export 'figure.dart';

/// Một chương: nhóm các bài cùng chủ đề, theo đúng thứ tự nên học.
class Chapter {
  final String title;
  final String goal;
  final List<String> lessonIds;
  const Chapter(this.title, this.goal, this.lessonIds);
}

/// Phần dẫn dắt của một bài: ví von dễ hiểu, từ mới và điều cần nhớ.
class LessonGuide {
  final String plain;
  final List<(String, String)> terms;
  final List<String> recap;
  const LessonGuide(this.plain, this.terms, this.recap);
}

/// Cấp độ học: Cơ bản, Nâng cao, Chuyên sâu.
class Level {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;
  final List<Lesson> lessons;
  final List<Chapter> chapters;

  const Level({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    required this.lessons,
    this.chapters = const [],
  });

  /// Xếp bài theo thứ tự của các chương.
  Level arrange(List<Chapter> order) {
    final byId = {for (final l in lessons) l.id: l};
    return Level(
      id: id,
      title: title,
      subtitle: subtitle,
      description: description,
      icon: icon,
      color: color,
      chapters: order,
      lessons: [
        for (final c in order)
          for (final lessonId in c.lessonIds) byId[lessonId]!,
      ],
    );
  }
}

/// Một bài học gồm Lý thuyết, Thực hành và Kiểm tra.
class Lesson {
  final String id;
  final String title;
  final String summary;
  final int minutes;
  final List<String> objectives;
  final List<Block> theory;
  final List<PracticeTask> practice;
  final List<QuizQuestion> quiz;

  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
    required this.objectives,
    required this.theory,
    required this.practice,
    required this.quiz,
  });
}

/// Các khối nội dung lý thuyết.
sealed class Block {
  const Block();
}

class H extends Block {
  final String text;
  const H(this.text);
}

class P extends Block {
  final String text;
  const P(this.text);
}

class Bullets extends Block {
  final List<String> items;
  final bool numbered;
  const Bullets(this.items, {this.numbered = false});
}

class Tip extends Block {
  final String text;
  const Tip(this.text);
}

class Warn extends Block {
  final String text;
  const Warn(this.text);
}

/// Ví dụ / tình huống thực tế.
class Example extends Block {
  final String title;
  final String text;
  const Example(this.title, this.text);
}

/// Bảng: hàng đầu tiên là tiêu đề.
class TableBlock extends Block {
  final List<List<String>> rows;
  const TableBlock(this.rows);
}

/// Công thức / định nghĩa nổi bật.
class Formula extends Block {
  final String text;
  final String? caption;
  const Formula(this.text, {this.caption});
}

/// Hình minh hoạ (vẽ trong app, có thể bấm nghe).
class Fig extends Block {
  final Figure figure;
  final String caption;
  const Fig(this.figure, this.caption);
}

/// Bài thực hành.
class PracticeTask {
  final String title;
  final String goal;
  final List<String> steps;

  /// Công cụ tích hợp trong app (xem tools/tool_registry.dart).
  final String? toolId;
  final String? checkpoint;

  const PracticeTask({required this.title, required this.goal, required this.steps, this.toolId, this.checkpoint});
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;

  const QuizQuestion(this.question, this.options, this.answer, this.explanation);
}

class GlossaryTerm {
  final String term;
  final String definition;
  const GlossaryTerm(this.term, this.definition);
}
