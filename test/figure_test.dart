import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/course_data.dart';
import 'package:music_production_academy/data/lesson_guides.dart';
import 'package:music_production_academy/models/course.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/widgets/figure_samples.dart';
import 'package:music_production_academy/widgets/figures.dart';

Iterable<(String, Fig)> allFigs() sync* {
  for (final (_, l) in allLessons()) {
    for (final b in l.theory) {
      if (b is Fig) yield (l.id, b);
    }
  }
}

double peak(List<double> d) => d.fold(0.0, (a, v) => v.abs() > a ? v.abs() : a);

void main() {
  group('Nội dung khóa học', () {
    test('43 bài, mỗi bài nằm trong đúng một chương', () {
      expect(allLevels.map((l) => l.lessons.length), [16, 14, 13]);
      for (final (prefix, l) in [('b', allLevels[0]), ('a', allLevels[1]), ('e', allLevels[2])]) {
        final inChapters = [for (final c in l.chapters) ...c.lessonIds];
        expect(inChapters.toSet(), {for (var i = 1; i <= l.lessons.length; i++) '$prefix$i'});
        expect(l.lessons.map((e) => e.id), inChapters);
      }
    });

    test('Từ điển có đủ từ mới của các bài, không trùng', () {
      final names = fullGlossary.map((g) => g.term.toLowerCase()).toList();
      expect(names.toSet().length, names.length);
      expect(fullGlossary.length, greaterThan(glossary.length));
      expect(names, containsAll(['âm giai', 'thanh điệu', 'multitrack']));
    });

    test('Mỗi bài có phần dẫn dắt', () {
      final ids = [for (final (_, l) in allLessons()) l.id];
      expect(lessonGuides.keys.toSet(), ids.toSet());
      for (final g in lessonGuides.values) {
        expect(g.plain, isNotEmpty);
        expect(g.terms.length, greaterThanOrEqualTo(3));
        expect(g.recap.length, 3);
      }
    });

    test('Mỗi bài có minh hoạ, đủ mục tiêu, thực hành, quiz', () {
      for (final (_, l) in allLessons()) {
        final figs = l.theory.whereType<Fig>().length;
        expect(figs, greaterThanOrEqualTo(l.id == 'b1' || l.id == 'e6' ? 1 : 2), reason: l.id);
        expect(l.objectives.length, greaterThanOrEqualTo(3), reason: l.id);
        expect(l.quiz.length, greaterThanOrEqualTo(4), reason: l.id);
        expect(l.theory.whereType<H>().length, greaterThanOrEqualTo(3), reason: l.id);
        for (final f in l.theory.whereType<Fig>()) {
          expect(f.caption.length, greaterThan(10), reason: l.id);
        }
      }
      expect(allFigs().length, greaterThan(150));
    });

    test('Dữ liệu hình hợp lệ', () {
      for (final (id, f) in [...allFigs(), for (final s in figureSamples) ('sample', s)]) {
        switch (f.figure) {
          case GridFig(:final rows):
            expect(rows, isNotEmpty, reason: id);
            for (final r in rows) {
              expect(RegExp(r'^[xo.]+$').hasMatch(r.steps), isTrue, reason: '$id ${r.label}');
              if (r.sound != null) expect(r.steps.length, 16, reason: '$id ${r.label}');
            }
          case KeysFig(:final notes, :final start, :final octaves, :final labels):
            for (final n in notes) {
              expect(n, inInclusiveRange(start, start + octaves * 12), reason: '$id: nốt $n ngoài bàn phím');
            }
            if (labels != null) expect(labels.length, notes.length, reason: id);
          case RollFig(:final notes, :final steps):
            expect(notes, isNotEmpty, reason: id);
            for (final (s, len, _) in notes) {
              expect(s + len, lessThanOrEqualTo(steps), reason: id);
              expect(len, greaterThan(0), reason: id);
            }
          case EnergyFig(:final sections):
            for (final (_, bars, e) in sections) {
              expect(bars, greaterThan(0));
              expect(e, inInclusiveRange(1, 5));
            }
          case PanFig(:final items):
            for (final (_, pan, depth) in items) {
              expect(pan, inInclusiveRange(-1, 1));
              expect(depth, inInclusiveRange(0, 1));
            }
          case AutoFig(:final points):
            for (var i = 1; i < points.length; i++) {
              expect(points[i].$1, greaterThanOrEqualTo(points[i - 1].$1), reason: '$id: điểm automation phải tăng dần');
            }
          default:
        }
      }
    });

    test('Hình có âm thanh tạo ra tín hiệu thật, không clip', () {
      var n = 0;
      for (final (id, f) in allFigs()) {
        final s = figureSound(f.figure);
        if (s == null) continue;
        final d = s();
        expect(d.length, greaterThan(1000), reason: id);
        final p = peak(d);
        expect(p, greaterThan(0.01), reason: '$id im lặng');
        expect(p, lessThan(4), reason: '$id quá to');
        n++;
      }
      expect(n, greaterThan(25));
    });

    test('Đường cong EQ: bell đúng gain tại tâm, HPF cắt mạnh ở thấp', () {
      expect(FigureBody.eqDb(const EqBand(EqType.bell, 1000, gain: 6, q: 1), 1000), closeTo(6, 0.05));
      expect(FigureBody.eqDb(const EqBand(EqType.highPass, 100, q: 0.707), 20), lessThan(-20));
      expect(FigureBody.eqDb(const EqBand(EqType.highPass, 100, q: 0.707), 2000), closeTo(0, 0.2));
      expect(FigureBody.eqDb(const EqBand(EqType.lowShelf, 100, gain: 5, q: 0.707), 20), closeTo(5, 0.5));
    });
  });

  group('Vẽ hình', () {
    setUp(() => AudioService.instance.testHook = (_, _, _) {});

    for (final dark in [false, true]) {
      testWidgets('Mọi hình trong bài vẽ được (${dark ? 'tối' : 'sáng'}, màn hẹp)', (t) async {
        t.view.physicalSize = const Size(320, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final figs = [...allFigs().map((e) => e.$2), ...figureSamples];
        final tokens = dark ? darkStyles[AppStyleId.pastel]! : appStyles[AppStyleId.pastel]!;
        for (var i = 0; i < figs.length; i += 6) {
          await t.pumpWidget(
            MaterialApp(
              theme: buildTheme(tokens),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(children: [for (final f in figs.skip(i).take(6)) FigureView(f.figure, f.caption)]),
                ),
              ),
            ),
          );
          await t.pump();
          expect(t.takeException(), isNull, reason: 'nhóm hình từ $i');
        }
      });
    }

    testWidgets('Bấm Nghe và bấm phím đàn phát âm thanh', (t) async {
      final played = <int>[];
      AudioService.instance.testHook = (_, d, _) => played.add(d.length);
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(appStyles[AppStyleId.pastel]!),
          home: const Scaffold(
            body: Column(
              children: [
                FigureView(KeysFig([60, 64, 67], chord: true), 'Hợp âm C'),
                FigureView(WaveFig([Wave.sine, Wave.saw]), 'Sóng'),
              ],
            ),
          ),
        ),
      );
      await t.tap(find.text('Nghe'));
      await t.tap(find.text('Saw'));
      await t.pump();
      expect(played.length, 2);
    });
  });
}
