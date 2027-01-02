import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/data/genres/genres.dart';
import 'package:music_production_academy/data/progressions.dart';
import 'package:music_production_academy/l10n/en_ui.dart';
import 'package:music_production_academy/l10n/lang.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/screens/genre_screens.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/screens/level_screen.dart';
import 'package:music_production_academy/screens/style_picker_screen.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Chữ chỉ có trong tiếng Việt.
final vietnamese = RegExp('[ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵ]', caseSensitive: false);

/// Tên riêng và ví dụ về thanh điệu được giữ nguyên trong bản tiếng Anh.
const allowed = [
  'Sơn Tùng M-TP',
  'Mỹ Tâm',
  'Hà Anh Tuấn',
  'Đức Phúc',
  'Hoàng Dũng',
  'Chế Linh',
  'Tuấn Vũ',
  'Như Quỳnh',
  'Quang Lê',
  'Ngọt',
  'Cá Hồi Hoang',
  'Sigur Rós',
  'DJ Hoàng Anh',
  'Việt Mix',
  'João Gilberto',
  'Antônio Carlos Jobim',
  'đàn bầu',
  'đàn tranh',
  'solfège',
  'Tiếng Việt',
  'Ngôn ngữ',
  'Chuyển sang tiếng Việt',
  // Thanh điệu trong bài viết lời.
  'ma',
  'má',
  'mà',
  'mả',
  'mã',
  'mạ',
  'huyền',
  'ngang',
  'sắc',
  'Sắc',
  'ngã',
  'Ngã',
  'hỏi',
  'nặng',
  'Nặng',
  'Huyền',
  'Ngang',
  'xa',
  'nhà',
  'qua',
];

bool hasVietnamese(String text) {
  var s = text;
  final words = [...allowed]..sort((a, b) => b.length - a.length);
  for (final w in words) {
    s = s.replaceAll(w, '');
  }
  return vietnamese.hasMatch(s);
}

/// Mọi chữ đang hiển thị trên màn hình.
Iterable<String> shownTexts(WidgetTester tester) sync* {
  for (final w in tester.widgetList(find.byType(RichText, skipOffstage: false))) {
    yield (w as RichText).text.toPlainText();
  }
  for (final w in tester.widgetList<Tooltip>(find.byType(Tooltip, skipOffstage: false))) {
    yield w.message ?? '';
  }
}

void expectEnglish(WidgetTester tester, String where) {
  final bad = shownTexts(tester).where(hasVietnamese).toSet();
  expect(bad, isEmpty, reason: where);
}

/// Cuộn dần tới cuối, kiểm tra từng đoạn vì ListView chỉ dựng phần đang thấy.
Future<void> scrollAndCheck(WidgetTester tester, String where) async {
  expectEnglish(tester, where);
  final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  if (lists.evaluate().isEmpty) return;
  for (var i = 0; i < 60; i++) {
    final position = tester.state<ScrollableState>(lists.first).position;
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo((position.pixels + 500).clamp(0, position.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 100));
    expectEnglish(tester, where);
  }
}

void main() {
  setUp(() async {
    AudioService.instance.testHook = (_, _, _) {};
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
    await LangController.instance.load();
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> english() async {
    await LangController.instance.set(AppLang.en);
    addTearDown(() => LangController.instance.set(AppLang.vi));
  }

  group('Nội dung song ngữ', () {
    test('Mặc định là tiếng Việt và nhớ lựa chọn', () async {
      expect(LangController.instance.lang, AppLang.vi);
      expect(tr('Giao diện'), 'Giao diện');
      await english();
      expect(tr('Giao diện'), 'Appearance');
      expect(tr('Câu {0}/{1}', [2, 5]), 'Question 2/5');
      await LangController.instance.load();
      expect(LangController.instance.lang, AppLang.en);
    });

    test('Hai bản có cùng cấu trúc bài học (chung tiến độ)', () async {
      List<Object> shape() => [
        for (final level in allLevels) ...[
          level.id,
          for (final c in level.chapters) c.lessonIds.join(','),
          for (final l in level.lessons) ...[
            l.id,
            l.minutes,
            l.objectives.length,
            for (final b in l.theory) '${b.runtimeType}',
            for (final p in l.practice) '${p.toolId}/${p.steps.length}/${p.checkpoint == null}',
            for (final q in l.quiz) '${q.options.length}:${q.answer}',
            '${lessonGuides[l.id]!.terms.length}/${lessonGuides[l.id]!.recap.length}',
          ],
        ],
        for (final g in allGenres) ...[
          g.id,
          g.bpm,
          g.difficulty,
          '${g.artists.length}/${g.signature.length}/${g.drums.length}/${g.bass.length}/${g.harmony.length}',
          '${g.melody.length}/${g.sound.length}/${g.mix.length}/${g.steps.length}/${g.mistakes.length}',
          g.arrangement.join(),
          g.related.join(),
          '${g.recipe.bpm}/${g.recipe.key}/${g.recipe.bass}/${g.recipe.chords}/${g.recipe.melody}/${g.recipe.drums}',
        ],
        for (final p in [...majorProgressions, ...minorProgressions]) '${p.degrees}${p.sevenths}',
        for (final (_, rhythm) in chordRhythms) rhythm,
        glossary.length,
        dailyTips.length,
      ];

      final vi = shape();
      final viTitle = allLevels.first.lessons.first.title;
      await english();
      expect(shape(), vi);
      expect(allLevels.first.lessons.first.title, isNot(viTitle));
    });

    test('Bản tiếng Anh không còn câu tiếng Việt', () {
      final literal = RegExp(r"'((?:[^'\\\n]|\\.)*)'");
      for (final file in Directory('lib/data/en').listSync(recursive: true).whereType<File>()) {
        for (final line in file.readAsLinesSync()) {
          if (line.trimLeft().startsWith('//')) continue;
          for (final m in literal.allMatches(line)) {
            expect(hasVietnamese(m[1]!), isFalse, reason: '${file.path}: ${m[1]}');
          }
        }
      }
      for (final e in enUi.entries) {
        expect(hasVietnamese(e.value), isFalse, reason: e.value);
      }
    });

    test('Mọi câu dùng trong tr() đều có bản tiếng Anh', () {
      final call = RegExp(r"""\btr\(\s*(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")""");
      var found = 0;
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart') || file.path.contains('l10n')) continue;
        for (final m in call.allMatches(file.readAsStringSync())) {
          final raw = (m[1] ?? m[2])!;
          final key = raw.replaceAll(r'\n', '\n').replaceAll(r"\'", "'").replaceAll(r'\$', r'$');
          found++;
          expect(enUi.containsKey(key), isTrue, reason: '${file.path}: $raw');
        }
      }
      expect(found, greaterThan(300));
    });
  });

  group('Giao diện tiếng Anh', () {
    testWidgets('Nút VI/EN đổi ngôn ngữ ngay tại chỗ', (tester) async {
      phone(tester);
      addTearDown(() => LangController.instance.set(AppLang.vi));
      await tester.pumpWidget(const ProductionAcademyApp());
      await tester.pumpAndSettle();
      expect(find.text('Học ngay'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lang-button')));
      await tester.pumpAndSettle();
      expect(LangController.instance.lang, AppLang.en);
      expect(find.text('Học ngay'), findsNothing);
      // Thanh điều hướng (dựng từ danh sách const) cũng đổi theo.
      expectEnglish(tester, 'home');

      await tester.tap(find.byKey(const Key('lang-button')));
      await tester.pumpAndSettle();
      expect(find.text('Học ngay'), findsOneWidget);
    });

    testWidgets('Đổi ngôn ngữ trong màn Giao diện không bị văng về trang chủ', (tester) async {
      phone(tester);
      addTearDown(() => LangController.instance.set(AppLang.vi));
      await tester.pumpWidget(const ProductionAcademyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.byType(StylePickerScreen), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      await scrollAndCheck(tester, 'appearance');
    });

    testWidgets('Bốn tab chính', (tester) async {
      phone(tester);
      await english();
      await tester.pumpWidget(const ProductionAcademyApp());
      await tester.pumpAndSettle();
      for (final icon in [Icons.tune_outlined, Icons.menu_book_outlined, Icons.insights_outlined, Icons.home_outlined]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pumpAndSettle();
        await scrollAndCheck(tester, '$icon');
      }
    });

    Future<void> open(WidgetTester tester, Widget screen) async {
      await tester.pumpWidget(MaterialApp(theme: buildTheme(appStyles[AppStyleId.pastel]!), home: screen));
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('Các cấp, bài học và bài kiểm tra', (tester) async {
      phone(tester);
      await english();
      for (final level in allLevels) {
        await open(tester, LevelScreen(key: ValueKey(level.id), level: level));
        await scrollAndCheck(tester, level.id);
        for (final lesson in level.lessons) {
          await open(tester, LessonScreen(key: ValueKey(lesson.id), level: level, lesson: lesson));
          await tester.pumpAndSettle();
          await scrollAndCheck(tester, lesson.id);
          for (final tab in ['Practice', 'Quiz']) {
            await tester.tap(find.text(tab).first);
            await tester.pumpAndSettle();
            await scrollAndCheck(tester, '${lesson.id} $tab');
          }
        }
      }
    });

    testWidgets('Mọi công cụ', (tester) async {
      phone(tester);
      await english();
      for (final tool in tools) {
        await open(tester, ToolScreen(key: ValueKey(tool.id), tool: tool));
        await scrollAndCheck(tester, tool.id);
      }
    });

    testWidgets('Thư viện và mọi dòng nhạc', (tester) async {
      phone(tester);
      await english();
      await open(tester, const GenreLibraryScreen());
      await scrollAndCheck(tester, 'genres');
      for (final g in allGenres) {
        await open(tester, GenreGuideScreen(key: ValueKey(g.id), guide: g));
        await scrollAndCheck(tester, g.id);
      }
    });
  });
}
