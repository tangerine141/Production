import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:music_production_academy/screens/style_picker_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    AudioService.instance.testHook = (_, _, _) {};
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
  });

  for (final style in AppStyleId.values) {
    for (final size in const [Size(360, 740), Size(1280, 800)]) {
      testWidgets('Trang chủ – ${style.name} (${size.width.toInt()}px)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await StyleController.instance.set(style);
        await tester.pumpWidget(const ProductionAcademyApp());
        await tester.pumpAndSettle();
        expect(find.text('Production Academy'), findsOneWidget);
        for (final (icon, title) in [
          (Icons.tune_outlined, 'Phòng thực hành'),
          (Icons.menu_book_outlined, 'Từ điển thuật ngữ'),
          (Icons.insights_outlined, 'Tiến độ của bạn'),
          (Icons.home_outlined, 'Lộ trình học'),
        ]) {
          await tester.tap(find.byIcon(icon).last);
          await tester.pumpAndSettle();
          final shown = find.byWidgetPredicate((w) => w is Text && w.data?.toLowerCase() == title.toLowerCase());
          expect(shown.hitTestable(), findsWidgets, reason: title);
        }
      });
    }
  }

  testWidgets('Màn chọn giao diện đổi được style', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await StyleController.instance.set(AppStyleId.light);
    await tester.pumpWidget(MaterialApp(theme: buildTheme(appStyles[AppStyleId.light]!), home: const StylePickerScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paper Warm'));
    await tester.pumpAndSettle();
    expect(StyleController.instance.id, AppStyleId.paper);
  });

  for (final t in tools) {
    testWidgets('Công cụ ${t.name} dựng không lỗi', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(appStyles[AppStyleId.values[tools.indexOf(t) % 5]]!),
          home: ToolScreen(tool: t),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    });
  }

  for (final (level, lesson) in allLessons()) {
    testWidgets('Bài ${lesson.id} – 3 tab', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(appStyles[AppStyleId.values[lesson.id.hashCode % 5]]!),
          home: LessonScreen(level: level, lesson: lesson),
        ),
      );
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
