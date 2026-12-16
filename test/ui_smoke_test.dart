import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('Trang chủ hiển thị (${size.width.toInt()}px)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProductionAcademyApp());
      await tester.pumpAndSettle();
      expect(find.text('Production Academy'), findsOneWidget);
      for (final label in ['Thực hành', 'Từ điển', 'Tiến độ']) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
    });
  }

  for (final t in tools) {
    testWidgets('Công cụ ${t.name} dựng không lỗi', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: ToolScreen(tool: t)));
      await tester.pump(const Duration(milliseconds: 300));
    });
  }

  for (final (level, lesson) in allLessons()) {
    testWidgets('Bài ${lesson.id} – 3 tab', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: LessonScreen(level: level, lesson: lesson)));
      await tester.pumpAndSettle();
      // Cuộn hết lý thuyết để dựng mọi block.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
      await tester.pumpAndSettle();
      for (final tab in ['Thực hành', 'Kiểm tra']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Câu 1/'), findsOneWidget);
    });
  }
}
