import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/data/genres/genres.dart';
import 'package:music_production_academy/l10n/lang.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/models/beat.dart';
import 'package:music_production_academy/screens/genre_screens.dart';
import 'package:music_production_academy/screens/lesson_screen.dart';
import 'package:music_production_academy/screens/level_screen.dart';
import 'package:music_production_academy/screens/style_picker_screen.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/beat_engine.dart';
import 'package:music_production_academy/services/beat_store.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nạp đúng font của app: font mặc định của bộ test rộng hơn nhiều nên đo tràn chữ sai.
Future<void> loadAppFonts() async {
  String? family;
  final loaders = <String, FontLoader>{};
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final f = RegExp(r'^\s*- family:\s*(\S+)').firstMatch(line);
    if (f != null) family = f[1];
    final a = RegExp(r'^\s*- asset:\s*(assets/fonts/\S+)').firstMatch(line);
    if (a != null && family != null) {
      final bytes = File(a[1]!).readAsBytesSync();
      loaders.putIfAbsent(family, () => FontLoader(family!)).addFont(Future.value(ByteData.sublistView(bytes)));
    }
  }
  expect(loaders, isNotEmpty);
  for (final l in loaders.values) {
    await l.load();
  }
}

/// (tên, kích thước màn hình, cỡ chữ hệ thống).
const devices = [
  ('máy nhỏ 320×568', Size(320, 568), 1.0),
  ('chữ lớn 360×640 ×1.3', Size(360, 640), 1.3),
  ('chữ rất lớn 360×780 ×2.0', Size(360, 780), 2.0),
  ('xoay ngang 740×360', Size(740, 360), 1.0),
  ('máy tính bảng 800×1280', Size(800, 1280), 1.0),
];

void main() {
  setUpAll(loadAppFonts);

  setUp(() async {
    AudioService.instance.testHook = (_, _, _) {};
    SharedPreferences.setMockInitialValues({});
    await ProgressService.instance.load();
    await LangController.instance.load();
    await StyleController.instance.set(AppStyleId.pastel);
  });

  /// Chạy [body] và gom mọi lỗi dựng hình (tràn bố cục…) thay vì dừng ở lỗi đầu tiên.
  Future<void> collectErrors(WidgetTester tester, Future<void> Function(void Function(String) at) body) async {
    final errors = <String>{};
    var where = '';
    final old = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.toString();
      final place = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(text)?[0] ?? '?';
      errors.add('$place — ${details.exceptionAsString().split('\n').first} [$where]');
    };
    try {
      await body((w) => where = w);
    } finally {
      FlutterError.onError = old;
    }
    // Mỗi chỗ lỗi chỉ báo một lần cho gọn.
    final byPlace = <String, String>{};
    for (final e in errors) {
      byPlace.putIfAbsent(e.split(' — ').first, () => e);
    }
    expect(byPlace.values.toList(), isEmpty);
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    if (lists.evaluate().isEmpty) return;
    for (var i = 0; i < 80; i++) {
      if (lists.evaluate().isEmpty) return;
      final position = tester.state<ScrollableState>(lists.first).position;
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo((position.pixels + 250).clamp(0, position.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  void device(WidgetTester tester, Size size, double textScale) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(MaterialApp(key: UniqueKey(), theme: buildTheme(appStyles[AppStyleId.pastel]!), home: screen));
    await settle(tester);
  }

  for (final (name, size, scale) in devices) {
    for (final lang in AppLang.values) {
      group('$name · ${lang.short}', () {
        setUp(() => LangController.instance.set(lang));
        tearDown(() => LangController.instance.set(AppLang.vi));

        testWidgets('bốn tab chính và màn giao diện', (tester) async {
          device(tester, size, scale);
          await collectErrors(tester, (at) async {
            await tester.pumpWidget(const ProductionAcademyApp());
            await settle(tester);
            final icons = [Icons.home_rounded, Icons.tune_outlined, Icons.menu_book_outlined, Icons.insights_outlined];
            for (final icon in icons) {
              at('tab $icon');
              if (find.byIcon(icon).evaluate().isNotEmpty) await tester.tap(find.byIcon(icon).last);
              await settle(tester);
              await scrollToEnd(tester);
            }
            at('giao diện');
            await open(tester, const StylePickerScreen());
            await scrollToEnd(tester);
          });
        });

        testWidgets('cấp độ và bài học', (tester) async {
          device(tester, size, scale);
          await collectErrors(tester, (at) async {
            for (final level in allLevels) {
              at(level.id);
              await open(tester, LevelScreen(level: level));
              await scrollToEnd(tester);
              for (final lesson in level.lessons) {
                for (var tab = 0; tab < 3; tab++) {
                  at('${lesson.id} tab $tab');
                  await open(tester, LessonScreen(level: level, lesson: lesson, initialTab: tab));
                  await scrollToEnd(tester);
                }
              }
            }
          });
        });

        testWidgets('làm hết một bài kiểm tra', (tester) async {
          device(tester, size, scale);
          final level = allLevels.first;
          final lesson = level.lessons.first;
          await collectErrors(tester, (at) async {
            await open(tester, LessonScreen(level: level, lesson: lesson, initialTab: 2));
            Future<void> tapVisible(Finder f) async {
              await tester.ensureVisible(f);
              await settle(tester);
              await tester.tap(f);
              await settle(tester);
            }

            at('bắt đầu');
            await tapVisible(find.text(tr('Bắt đầu')));
            for (var i = 0; i < lesson.quiz.length; i++) {
              at('câu ${i + 1}');
              // Câu hỏi bị trộn: tìm câu đang hiện rồi bấm đáp án đúng của nó.
              final q = lesson.quiz.firstWhere((q) => find.text(q.question).evaluate().isNotEmpty);
              final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last;
              await tester.scrollUntilVisible(find.text(q.options[q.answer]), 100, scrollable: list);
              await tapVisible(find.text(q.options[q.answer]));
              final next = find.text(i + 1 >= lesson.quiz.length ? tr('Xem kết quả') : tr('Câu tiếp theo'));
              await tester.scrollUntilVisible(next, 100, scrollable: list);
              await tapVisible(next);
            }
            at('kết quả');
            await scrollToEnd(tester);
          });
          expect(ProgressService.instance.quizBest(lesson.id), 100);
        });

        testWidgets('mọi công cụ', (tester) async {
          device(tester, size, scale);
          await collectErrors(tester, (at) async {
            for (final tool in tools) {
              at(tool.id);
              await open(tester, ToolScreen(tool: tool));
              await scrollToEnd(tester);
              final tabs = find.byType(Tab).evaluate().length;
              for (var i = 1; i < tabs; i++) {
                at('${tool.id} tab $i');
                await tester.tap(find.byType(Tab).at(i));
                await settle(tester);
                await scrollToEnd(tester);
              }
            }
          });
        });

        testWidgets('Beat Studio: bài hát, sửa đoạn, các hộp thoại', (tester) async {
          device(tester, size, scale);
          await collectErrors(tester, (at) async {
            await open(tester, ToolScreen(tool: toolById('sequencer')!));
            Future<void> reveal(Finder f) async {
              final list = find.byType(Scrollable).first;
              tester.state<ScrollableState>(list).position.jumpTo(0);
              await settle(tester);
              await tester.scrollUntilVisible(f, 150, scrollable: list);
              await tester.ensureVisible(f);
              await settle(tester);
            }

            Future<void> dismiss() async {
              await tester.tapAt(const Offset(4, 4));
              await settle(tester);
            }

            at('chế độ bài hát');
            await reveal(find.byIcon(Icons.queue_music_rounded));
            await tester.tap(find.byIcon(Icons.queue_music_rounded));
            await settle(tester);
            await reveal(find.text('Pop / V-pop'));
            await tester.tap(find.text('Pop / V-pop'));
            await settle(tester);
            await scrollToEnd(tester);

            at('lặp đoạn');
            await reveal(find.text(tr('Nghe lặp đoạn này')));
            await tester.tap(find.text(tr('Nghe lặp đoạn này')));
            await settle(tester);
            await scrollToEnd(tester);
            await tester.tap(find.byKey(const Key('transport-play')));
            await settle(tester);

            at('sửa đoạn');
            await reveal(find.textContaining(tr('Sửa pattern {0}', ['A'])));
            await tester.tap(find.textContaining(tr('Sửa pattern {0}', ['A'])));
            await settle(tester);
            await scrollToEnd(tester);

            for (final (label, icon) in [
              ('lưu', Icons.save_outlined),
              ('thư viện', Icons.library_music_outlined),
              ('xuất', Icons.ios_share_rounded),
            ]) {
              at('hộp thoại $label');
              await reveal(find.byIcon(icon));
              await tester.tap(find.byIcon(icon));
              await settle(tester);
              // Bàn phím hiện lên che mất phần dưới màn hình.
              if (label == 'lưu') {
                tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
                await settle(tester);
                tester.view.resetViewInsets();
              }
              await dismiss();
            }

            at('gợi ý vòng hợp âm');
            await reveal(find.text(tr('Gợi ý vòng hợp âm')));
            await tester.tap(find.text(tr('Gợi ý vòng hợp âm')));
            await settle(tester);
            await dismiss();
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          });
        });

        testWidgets('thư viện và các dòng nhạc', (tester) async {
          device(tester, size, scale);
          await collectErrors(tester, (at) async {
            at('thư viện');
            await open(tester, const GenreLibraryScreen());
            await scrollToEnd(tester);
            for (final g in allGenres) {
              at(g.id);
              await open(tester, GenreGuideScreen(guide: g));
              await scrollToEnd(tester);
            }
          });
        });
      });
    }
  }

  group('vòng đời app', () {
    late List<String> calls;
    var stops = 0;
    setUp(() {
      calls = [];
      stops = 0;
      AudioService.instance.testHook = (kind, _, _) => calls.add(kind);
      AudioService.instance.testStopHook = () => stops++;
    });
    tearDown(() => AudioService.instance.testStopHook = null);

    Future<void> go(WidgetTester tester, List<AppLifecycleState> states) async {
      for (final s in states) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await settle(tester);
    }

    const shade = [AppLifecycleState.inactive];
    const leave = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
    const back = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];

    testWidgets('Beat Studio dừng nhạc khi thoát ra ngoài, không dừng khi chỉ kéo thanh thông báo', (tester) async {
      device(tester, const Size(400, 900), 1);
      await open(tester, ToolScreen(tool: toolById('sequencer')!));
      await tester.tap(find.text('Phát'));
      await settle(tester);
      expect(calls, contains('loop'));

      await go(tester, shade);
      await go(tester, const [AppLifecycleState.resumed]);
      expect(stops, 0);
      expect(find.text('Dừng'), findsOneWidget);

      await go(tester, leave);
      expect(stops, 1);
      await go(tester, back);
      expect(find.text('Phát'), findsOneWidget);
    });

    testWidgets('trang dòng nhạc dừng beat mẫu khi thoát ra ngoài', (tester) async {
      device(tester, const Size(400, 900), 1);
      await open(tester, GenreGuideScreen(guide: allGenres.first));
      await tester.ensureVisible(find.byKey(const Key('genre-play')));
      await tester.tap(find.byKey(const Key('genre-play')));
      await settle(tester);
      expect(calls, contains('loop'));
      await go(tester, leave);
      expect(stops, 1);
      await go(tester, back);
      expect(find.text('Nghe thử beat mẫu'), findsOneWidget);
    });

    testWidgets('bấm Back rời Beat Studio thì dừng nhạc', (tester) async {
      device(tester, const Size(400, 900), 1);
      await tester.pumpWidget(const ProductionAcademyApp());
      await settle(tester);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(MaterialPageRoute<void>(builder: (_) => ToolScreen(tool: toolById('sequencer')!)));
      await settle(tester);
      await tester.tap(find.text('Phát'));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Phát'), findsNothing);
      expect(stops, 1);
    });
  });

  group('dữ liệu cũ hoặc hỏng', () {
    Future<SharedPreferences> stored(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      await ProgressService.instance.load();
      await BeatStore.instance.load();
      return SharedPreferences.getInstance();
    }

    test('một beat hỏng không làm mất các beat còn lại, bản gốc được giữ', () async {
      final raw = jsonEncode([Beat(name: 'Còn tốt').toJson(), 42]);
      final p = await stored({'beats_v1': raw});
      expect(BeatStore.instance.beats.map((b) => b.name), ['Còn tốt']);
      await BeatStore.instance.save(Beat(name: 'Mới'));
      expect(p.getString('beats_v1_damaged'), raw);
      expect(BeatStore.instance.beats.map((b) => b.name), ['Mới', 'Còn tốt']);
    });

    test('thư viện không đọc được thì bắt đầu trống, bản gốc được giữ', () async {
      final p = await stored({'beats_v1': 'không phải json'});
      expect(BeatStore.instance.beats, isEmpty);
      expect(p.getString('beats_v1_damaged'), 'không phải json');
    });

    test('lịch sử XP hỏng không chặn phần tiến độ khác', () async {
      await stored({
        'xp_daily': '{hỏng',
        'xp_total': 250,
        'theory': ['b1'],
        'xp_awarded': ['beat'],
      });
      expect(ProgressService.instance.totalXp, 250);
      expect(ProgressService.instance.awarded('beat'), isTrue);
      expect(ProgressService.instance.todayXp, 0);
    });

    test('beat lưu từ bản đầu tiên (một pattern) vẫn mở được', () async {
      await stored({
        'beats_v1': jsonEncode([
          {
            'name': 'Beat cũ',
            'bpm': 90,
            'drums': {
              'kick': [1, 0, 0, 0],
            },
            'bass': [0, -1],
          },
        ]),
      });
      final beat = BeatStore.instance.beats.single;
      expect(beat.name, 'Beat cũ');
      expect(beat.pattern.drums[DrumSound.kick]!.first, 1);
      expect(beat.pattern.bass.first, 0);
    });

    testWidgets('bản nháp hỏng thì Beat Studio vẫn mở', (tester) async {
      SharedPreferences.setMockInitialValues({'beat_draft_v1': '{"patterns": 5'});
      device(tester, const Size(400, 900), 1);
      await open(tester, ToolScreen(tool: toolById('sequencer')!));
      expect(tester.takeException(), isNull);
      expect(find.text('Phát'), findsOneWidget);
    });
  });

  test('dựng âm thanh ở luồng nền thật (isolate) cho ra đúng như dựng tại chỗ', () async {
    final beat = allGenres.first.toBeat()..song.add(SongSection.forName('Verse', 4, patternCount: 1));
    expect(await compute(BeatEngine.renderLoop, beat), BeatEngine.renderLoop(beat));
    expect(await compute(BeatEngine.renderSong, beat), hasLength(BeatEngine.renderSong(beat).length));
    expect(await compute(BeatEngine.renderSection, (beat, 0)), isNotEmpty);
    expect(await compute(BeatEngine.exportWavJob, (beat, 1, false)), BeatEngine.exportWav(beat, bars: 1));
  });

  test('tiếng Anh dùng số ít khi đếm 1', () async {
    SharedPreferences.setMockInitialValues({});
    await LangController.instance.set(AppLang.en);
    expect(tr('{0} ngày liên tiếp', [1]), '1 day in a row');
    expect(tr('{0} ngày liên tiếp', [2]), '2 days in a row');
    expect(tr('{0} ô nhịp', [1]), '1 bar');
    expect(tr('Cả bài: {0} đoạn, {1} ô nhịp ≈ {2}.', [1, 8, '0:16']), 'Whole song: 1 section, 8 bars ≈ 0:16.');
    await LangController.instance.set(AppLang.vi);
    expect(tr('{0} ngày liên tiếp', [1]), '1 ngày liên tiếp');
  });
}
