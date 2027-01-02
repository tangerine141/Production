import '../l10n/lang.dart';
import '../models/course.dart';
import 'en/curriculum.dart' as en_curriculum;
import 'en/glossary.dart' as en_glossary;
import 'en/lesson_guides.dart' as en_guides;
import 'en/level_advanced.dart' as en_advanced;
import 'en/level_basic.dart' as en_basic;
import 'en/level_expert.dart' as en_expert;
import 'vi/curriculum.dart' as vi_curriculum;
import 'vi/glossary.dart' as vi_glossary;
import 'vi/lesson_guides.dart' as vi_guides;
import 'vi/level_advanced.dart' as vi_advanced;
import 'vi/level_basic.dart' as vi_basic;
import 'vi/level_expert.dart' as vi_expert;

/// Nội dung khóa học theo ngôn ngữ đang chọn. Bản tiếng Việt nằm trong `vi/`, bản tiếng Anh trong
/// `en/`; hai bản dùng chung id bài nên tiến độ học không đổi khi chuyển ngôn ngữ.
final List<Level> _viLevels = [
  vi_basic.basicLevel.arrange(vi_curriculum.basicChapters),
  vi_advanced.advancedLevel.arrange(vi_curriculum.advancedChapters),
  vi_expert.expertLevel.arrange(vi_curriculum.expertChapters),
];

final List<Level> _enLevels = [
  en_basic.basicLevel.arrange(en_curriculum.basicChapters),
  en_advanced.advancedLevel.arrange(en_curriculum.advancedChapters),
  en_expert.expertLevel.arrange(en_curriculum.expertChapters),
];

List<Level> get allLevels => isEn ? _enLevels : _viLevels;

Map<String, LessonGuide> get lessonGuides => isEn ? en_guides.lessonGuides : vi_guides.lessonGuides;

List<GlossaryTerm> get glossary => isEn ? en_glossary.glossary : vi_glossary.glossary;

List<String> get dailyTips => isEn ? en_glossary.dailyTips : vi_glossary.dailyTips;

Iterable<(Level, Lesson)> allLessons() sync* {
  for (final l in allLevels) {
    for (final s in l.lessons) {
      yield (l, s);
    }
  }
}

final _fullGlossary = <AppLang, List<GlossaryTerm>>{};

/// Từ điển đầy đủ: thuật ngữ chung cộng các “từ mới” của từng bài chưa có trong đó.
List<GlossaryTerm> get fullGlossary => _fullGlossary[LangController.instance.lang] ??= _buildGlossary();

List<GlossaryTerm> _buildGlossary() {
  Iterable<String> names(String term) => term.toLowerCase().replaceAll(RegExp(r'\([^)]*\)'), '').split('/').map((e) => e.trim());
  final seen = {for (final g in glossary) ...names(g.term)};
  final extra = <GlossaryTerm>[];
  for (final (_, lesson) in allLessons()) {
    for (final (term, meaning) in lessonGuides[lesson.id]!.terms) {
      final parts = names(term).toList();
      if (parts.every(seen.contains)) continue;
      seen.addAll(parts);
      extra.add(GlossaryTerm(term, meaning));
    }
  }
  return [...glossary, ...extra];
}

/// Bài kế tiếp trong lộ trình (hết cấp thì sang cấp sau); null nếu đã là bài cuối.
(Level, Lesson)? nextLesson(Lesson lesson) {
  final all = allLessons().toList();
  final i = all.indexWhere((e) => e.$2.id == lesson.id);
  return i >= 0 && i + 1 < all.length ? all[i + 1] : null;
}

int levelIndex(Level l) => allLevels.indexWhere((e) => e.id == l.id);
