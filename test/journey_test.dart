import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:music_production_academy/widgets/pill_nav_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

final played = <(String, Float32List, Duration)>[];
var stops = 0;

void main() {
  setUp(() async {
    played.clear();
    stops = 0;
    AudioService.instance.testHook = (k, s, d) => played.add((k, s, d));
    AudioService.instance.testStopHook = () => stops++;
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
    await StyleController.instance.load();
  });

  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Future<void> tapText(WidgetTester t, String text) async {
    if (find.text(text).evaluate().isEmpty) {
      // Danh sách lười (ListView) chưa dựng phần tử: cuộn tới khi thấy.
      final candidates = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
      final el = candidates.evaluate().last;
      final list = find.byElementPredicate((e) => e == el);
      // Về đầu danh sách rồi cuộn xuống tới khi thấy phần tử.
      t.state<ScrollableState>(list).position.jumpTo(0);
      await t.pump();
      await t.scrollUntilVisible(find.text(text), 200, scrollable: list);
    }
    final f = find.text(text).first;
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Style mặc định là Pastel Pop', (t) async {
    expect(StyleController.instance.id, AppStyleId.pastel);
  });

  testWidgets('Thanh điều hướng: chỉ mục đang chọn hiện nhãn, bấm để chuyển trang', (t) async {
    phone(t);
    await t.pumpWidget(const ProductionAcademyApp());
    await t.pumpAndSettle();
    final bar = find.byType(PillNavBar);
    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Học')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Từ điển')), findsNothing);
    await t.tap(find.bySemanticsLabel('Từ điển'));
    await t.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Từ điển')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Học')), findsNothing);
    expect(find.text('Từ điển thuật ngữ'), findsOneWidget);
    // Thanh nổi không che nội dung cuối trang: phần tử cuối cuộn được lên trên thanh.
    final barTop = t.getTopLeft(bar).dy;
    await t.drag(find.byType(Scrollable).last, const Offset(0, -30000));
    await t.pumpAndSettle();
    final lastTerm = glossary.map((g) => g.term).reduce((a, b) => a.toLowerCase().compareTo(b.toLowerCase()) > 0 ? a : b);
    expect(t.getBottomLeft(find.text(lastTerm)).dy, lessThan(barTop));
  });

  testWidgets('Tìm kiếm từ điển lọc đúng', (t) async {
    phone(t);
    await t.pumpWidget(const ProductionAcademyApp());
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Từ điển'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'sidechain');
    await t.pumpAndSettle();
    expect(find.text('Sidechain'), findsOneWidget);
    expect(find.text('ADSR'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzzz');
    await t.pumpAndSettle();
    expect(find.text('Không tìm thấy thuật ngữ.'), findsOneWidget);
  });

  testWidgets('Hành trình: học xong bài 1 (lý thuyết → thực hành → quiz 100%)', (t) async {
    phone(t);
    await t.pumpWidget(const ProductionAcademyApp());
    await t.pumpAndSettle();
    expect(find.text('0/18'), findsOneWidget);
    await tapText(t, 'Học ngay');
    final lesson = allLevels[0].lessons[0];
    expect(find.text(lesson.title), findsWidgets);

    await tapText(t, 'Hoàn thành lý thuyết → Thực hành');
    expect(ProgressService.instance.theoryDone(lesson.id), isTrue);

    for (var i = 0; i < lesson.practice.length; i++) {
      await tapText(t, 'Đánh dấu xong');
    }
    expect(ProgressService.instance.practiceCount(lesson.id), lesson.practice.length);

    await tapText(t, 'Kiểm tra');
    await tapText(t, 'Bắt đầu');
    for (var i = 0; i < lesson.quiz.length; i++) {
      final q = lesson.quiz.firstWhere((q) => find.text(q.question).evaluate().isNotEmpty);
      await tapText(t, q.options[q.answer]);
      await tapText(t, i == lesson.quiz.length - 1 ? 'Xem kết quả' : 'Câu tiếp theo');
    }
    expect(find.textContaining('(100%)'), findsOneWidget);
    expect(ProgressService.instance.lessonCompleted(lesson.id, lesson.practice.length), isTrue);

    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('1/18'), findsOneWidget);
    // Bài tiếp theo được đề xuất.
    expect(find.text(allLevels[0].lessons[1].title), findsWidgets);
  });

  testWidgets('Quiz: chọn sai hiện giải thích, điểm < 70% không hoàn thành', (t) async {
    phone(t);
    final level = allLevels[2];
    final lesson = level.lessons[0];
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(StyleController.instance.tokens),
        home: LessonScreen(level: level, lesson: lesson),
      ),
    );
    await t.pumpAndSettle();
    await tapText(t, 'Kiểm tra');
    await tapText(t, 'Bắt đầu');
    for (var i = 0; i < lesson.quiz.length; i++) {
      final q = lesson.quiz.firstWhere((q) => find.text(q.question).evaluate().isNotEmpty);
      final wrong = (q.answer + 1) % q.options.length;
      await tapText(t, q.options[wrong]);
      expect(find.text(q.explanation), findsOneWidget);
      await tapText(t, i == lesson.quiz.length - 1 ? 'Xem kết quả' : 'Câu tiếp theo');
    }
    expect(ProgressService.instance.quizBest(lesson.id), 0);
    expect(find.text('Làm lại'), findsOneWidget);
  });

  testWidgets('Đổi giao diện được lưu lại', (t) async {
    phone(t);
    await t.pumpWidget(const ProductionAcademyApp());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Đổi giao diện'));
    await t.pumpAndSettle();
    await tapText(t, 'Fresh Mint');
    expect(StyleController.instance.id, AppStyleId.mint);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('style'), 'mint');
    await tapText(t, 'Pastel Pop');
  });

  // ================= Công cụ: tương tác + kiểm tra âm thanh =================
  Future<void> openTool(WidgetTester t, String id) async {
    phone(t);
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(StyleController.instance.tokens),
        home: ToolScreen(tool: toolById(id)!),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Beat Studio: phát vòng đúng độ dài, đổi pattern giữ nhịp, dừng', (t) async {
    await openTool(t, 'sequencer');
    await tapText(t, 'Trap'); // 140 BPM
    await tapText(t, 'Phát');
    await t.pump(const Duration(milliseconds: 300));
    expect(played.last.$1, 'loop');
    expect(played.last.$2.length / kSampleRate, closeTo(60 / 140 * 4 * 2, 0.001)); // Trap: vòng 2 hợp âm = 2 ô nhịp
    await tapText(t, 'House'); // đổi BPM khi đang phát → render lại
    await t.pump(const Duration(milliseconds: 400));
    expect(played.where((e) => e.$1 == 'loop').length, greaterThanOrEqualTo(2));
    expect(played.last.$2.length / kSampleRate, closeTo(60 / 124 * 4 * 4, 0.001)); // House: Am–F–C–G
    await tapText(t, 'Dừng');
    expect(stops, greaterThan(0));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Synth Lab: preset và phím đàn tạo âm thanh hợp lệ', (t) async {
    await openTool(t, 'synth');
    for (final p in ['Sub bass', 'Pluck', 'Supersaw', 'Pad', 'Acid']) {
      await tapText(t, p);
      await tapText(t, 'Hợp âm Am');
    }
    expect(played.length, 5);
    for (final e in played) {
      expect(e.$2.every((v) => v.isFinite && v.abs() <= 1), isTrue);
    }
  });

  testWidgets('Luyện tai EQ: trả lời một câu, cập nhật điểm', (t) async {
    await openTool(t, 'eq_trainer');
    await tapText(t, 'Bắt đầu');
    expect(played, isNotEmpty);
    await tapText(t, '400Hz');
    expect(find.textContaining('Điểm phiên này: '), findsOneWidget);
    expect(find.textContaining('/ 1'), findsOneWidget);
    await tapText(t, 'Gốc (Flat)');
    await tapText(t, 'Đường cong EQ');
    await tapText(t, 'Nghe qua EQ');
    expect(played.length, 3);
  });

  testWidgets('Compressor Lab: nghe trước/sau', (t) async {
    await openTool(t, 'compressor');
    expect(find.textContaining('Output -17.0 dB'), findsOneWidget); // ví dụ trong bài học
    await tapText(t, 'Thời gian & Nghe');
    await tapText(t, 'Trống gốc');
    await tapText(t, 'Qua compressor');
    expect(played.length, 2);
    expect(played[0].$2.length, played[1].$2.length);
  });

  testWidgets('Hợp âm & Âm giai: phát âm giai, hợp âm, vòng hợp âm', (t) async {
    await openTool(t, 'chords');
    await tapText(t, 'Phát âm giai');
    await tapText(t, 'Am');
    await tapText(t, 'I–V–vi–IV');
    expect(played.length, 3);
    expect(find.text('C – G – Am – F'), findsOneWidget);
  });

  testWidgets('Piano, Tempo, Loudness, Bản đồ tần số', (t) async {
    await openTool(t, 'piano');
    await tapText(t, 'A'); // phím A đầu tiên = A4
    expect(find.textContaining('440.00 Hz'), findsOneWidget);
    expect(played.length, 1);

    await openTool(t, 'tempo');
    expect(find.textContaining('500.0 ms'), findsWidgets); // 120 BPM → nốt đen 500 ms

    await openTool(t, 'loudness');
    await tapText(t, 'LUFS & Streaming');
    expect(find.text('Spotify (Normal)  ·  -14 LUFS'), findsOneWidget);
    expect(find.text('-5.0 dB'), findsWidgets); // −9 LUFS → giảm 5 dB

    await openTool(t, 'freq_chart');
    expect(find.text('Kick'), findsOneWidget);
  });
}
