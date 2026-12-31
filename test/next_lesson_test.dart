import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
  });

  test('bài kế tiếp đi hết lộ trình, qua cả ba cấp', () {
    final ids = [for (final (_, l) in allLessons()) l.id];
    var lesson = allLevels.first.lessons.first;
    final walked = [lesson.id];
    while (nextLesson(lesson) != null) {
      lesson = nextLesson(lesson)!.$2;
      walked.add(lesson.id);
    }
    expect(walked, ids);
  });

  testWidgets('đọc xong bấm sang thẳng bài sau, nút quay lại không về bài cũ', (t) async {
    final level = allLevels.first;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(StyleController.instance.tokens),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LessonScreen(level: level, lesson: level.lessons.first),
              ),
            ),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    await t.tap(find.text('mở'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('next-lesson')), 600, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(find.byKey(const Key('next-lesson')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('next-lesson')));
    await t.pumpAndSettle();
    expect(find.text(level.lessons[1].title), findsOneWidget);
    expect(find.text(level.lessons[0].title), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('mở'), findsOneWidget);
  });

  testWidgets('màn kết quả kiểm tra có nút sang bài tiếp', (t) async {
    final level = allLevels.first;
    final lesson = level.lessons.first;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(StyleController.instance.tokens),
        home: LessonScreen(level: level, lesson: lesson, initialTab: 2),
      ),
    );
    await t.tap(find.text('Bắt đầu'));
    await t.pumpAndSettle();
    for (var i = 0; i < lesson.quiz.length; i++) {
      // Đề bị xáo nên tìm đáp án đúng theo câu đang hiện.
      final q = lesson.quiz.firstWhere((e) => find.text(e.question).evaluate().isNotEmpty);
      await t.ensureVisible(find.text(q.options[q.answer]));
      await t.tap(find.text(q.options[q.answer]));
      await t.pumpAndSettle();
      final go = find.text(i + 1 == lesson.quiz.length ? 'Xem kết quả' : 'Câu tiếp theo');
      await t.scrollUntilVisible(go, 200, scrollable: find.byType(Scrollable).last);
      await t.ensureVisible(go);
      await t.pumpAndSettle();
      await t.tap(go);
      await t.pumpAndSettle();
    }
    expect(find.text('Bài tiếp theo: ${level.lessons[1].title}'), findsOneWidget);
    await t.tap(find.byKey(const Key('next-lesson')));
    await t.pumpAndSettle();
    expect(find.text(level.lessons[1].title), findsOneWidget);
  });

  testWidgets('bài cuối mời quay về lộ trình', (t) async {
    final (level, lesson) = allLessons().last;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(StyleController.instance.tokens),
        home: LessonScreen(level: level, lesson: lesson, initialTab: 1),
      ),
    );
    await t.scrollUntilVisible(find.byKey(const Key('next-lesson')), 600, scrollable: find.byType(Scrollable).last);
    expect(find.text('Bạn đã tới bài cuối. Quay về lộ trình'), findsOneWidget);
  });
}
