import 'package:flutter_test/flutter_test.dart';
import 'package:music_production_academy/data/genres/genres.dart';
import 'package:music_production_academy/models/beat.dart';
import 'package:music_production_academy/models/genre.dart';
import 'package:music_production_academy/services/beat_engine.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/screens/genre_screens.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/beat_store.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/arrange_tool.dart' show sectionPalette;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Dữ liệu dòng nhạc', () {
    test('Đủ nhóm, id duy nhất, có các sub-genre được yêu cầu', () {
      expect(allGenres.length, greaterThanOrEqualTo(35));
      expect(allGenres.map((g) => g.id).toSet().length, allGenres.length);
      for (final f in GenreFamily.values) {
        expect(allGenres.where((g) => g.family == f).length, greaterThanOrEqualTo(4), reason: f.label);
      }
      for (final id in ['indie_rock', 'indie_pop', 'shoegaze', 'neo_soul', 'dream_pop', 'lofi_hiphop']) {
        expect(genreById(id), isNotNull, reason: id);
      }
    });

    test('Mỗi hướng dẫn có đủ nội dung và liên kết hợp lệ', () {
      final palette = {for (final (n, _) in sectionPalette) n};
      for (final g in allGenres) {
        final r = 'dòng ${g.id}';
        expect(g.artists.length, greaterThanOrEqualTo(3), reason: r);
        for (final list in [g.signature, g.drums, g.bass, g.harmony, g.melody, g.sound, g.mix]) {
          expect(list.length, greaterThanOrEqualTo(2), reason: r);
          expect(list.every((s) => s.trim().length > 15), isTrue, reason: r);
        }
        expect(g.steps.length, greaterThanOrEqualTo(4), reason: r);
        expect(g.mistakes, isNotEmpty, reason: r);
        expect(g.bpm.$1, lessThanOrEqualTo(g.bpm.$2), reason: r);
        expect(g.difficulty, inInclusiveRange(1, 3), reason: r);
        for (final (name, bars) in g.arrangement) {
          expect(palette, contains(name), reason: '$r: đoạn “$name” không có trong bảng đoạn');
          expect(bars, inInclusiveRange(1, 64), reason: r);
        }
        for (final id in g.related) {
          expect(genreById(id), isNotNull, reason: '$r liên kết tới $id không tồn tại');
          expect(id, isNot(g.id));
        }
      }
    });

    test('Beat mẫu: pattern 16 bước hợp lệ, BPM trong khoảng của thể loại và Beat Studio', () {
      final drumChars = RegExp(r'^[xo.]{16}$');
      for (final g in allGenres) {
        final rc = g.recipe;
        final r = 'beat ${g.id}';
        expect(rc.bpm, inInclusiveRange(60, 180), reason: r);
        expect(rc.bpm, inInclusiveRange(g.bpm.$1, g.bpm.$2), reason: '$r: BPM mẫu ngoài khoảng ${g.bpmLabel}');
        for (final row in [...rc.drums.values, ...?rc.drumsB?.values]) {
          expect(row, matches(drumChars), reason: r);
        }
        expect(rc.bass, matches(RegExp(r'^[0-7.]{16}$')), reason: r);
        expect(rc.melody, matches(RegExp(r'^[0-9.]{16}$')), reason: r);
        if (rc.melodyB != null) expect(rc.melodyB, matches(RegExp(r'^[0-9.]{16}$')), reason: r);
        expect(rc.chords, matches(RegExp(r'^[x.]{16}$')), reason: r);
        expect(rc.progression.length, inInclusiveRange(1, Pattern.maxChords), reason: r);
        expect(rc.progression.every((d) => d >= 0 && d <= 6), isTrue, reason: r);
        expect(rc.key, inInclusiveRange(0, 11), reason: r);
        for (final v in [rc.sidechain, rc.reverb, rc.chordReverb, rc.delay]) {
          expect(v, inInclusiveRange(0, 1), reason: r);
        }
      }
    });

    test('Dựng beat mẫu: 2 pattern, bài theo bố cục, lưu/đọc JSON được, có âm thanh', () {
      for (final g in allGenres) {
        final b = g.toBeat();
        expect(b.name, g.name);
        expect(b.patterns.length, 2);
        expect(b.song.length, g.arrangement.length);
        expect(b.songBars, g.songBars);
        expect(b.bpm, g.recipe.bpm);
        final c = Beat.fromJson(b.toJson());
        expect(c.toJson()..remove('savedAt'), b.toJson()..remove('savedAt'));
        final loop = BeatEngine.renderLoop(b);
        expect(loop.length, b.pattern.bars * BeatEngine.barSamples(b));
        expect(loop.every((v) => v.isFinite && v.abs() <= 1), isTrue, reason: g.id);
        var peak = 0.0;
        for (final v in loop) {
          if (v.abs() > peak) peak = v.abs();
        }
        expect(peak, greaterThan(0.05), reason: '${g.id}: beat mẫu không được im lặng');
      }
    });

    test('Dembow của reggaeton & kick dồn của jersey club đúng vị trí', () {
      final dembow = genreById('reggaeton')!.toBeat().patterns[1].drums[DrumSound.snare]!;
      expect(
        [
          for (var i = 0; i < 16; i++)
            if (dembow[i] > 0) i,
        ],
        [3, 6, 11, 14],
      );
      final drill = genreById('drill')!.recipe.drums[DrumSound.snare]!;
      expect(drill[8], 'x', reason: 'drill: snare half-time ở phách 3');
    });

    test('Tìm kiếm không dấu theo tên, nhóm, nghệ sĩ', () {
      expect(searchGenres('shoegaze').first.id, 'shoegaze');
      expect(searchGenres('shoegaze').map((g) => g.id), contains('dream_pop'), reason: 'dream pop nhắc tới shoegaze');
      expect(searchGenres('neo soul').map((g) => g.id), contains('neo_soul'));
      expect(searchGenres('xyzkhongco'), isEmpty);
      expect(searchGenres('slowdive').single.id, 'shoegaze');
      expect(searchGenres('drum bass').first.id, 'dnb');
      expect(searchGenres('ballad').map((g) => g.id), contains('vpop_ballad'));
      expect(searchGenres('', family: GenreFamily.indie).length, allGenres.where((g) => g.family == GenreFamily.indie).length);
      expect(searchGenres('trap', family: GenreFamily.indie), isEmpty);
    });
  });

  group('Giao diện dòng nhạc', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      AudioService.instance.testHook = (_, _, _) {};
      await ProgressService.instance.load();
      await BeatStore.instance.load();
    });

    Future<void> pump(WidgetTester t, Widget home) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(theme: buildTheme(StyleController.instance.tokens), home: home));
      await t.pumpAndSettle();
    }

    testWidgets('Thư viện: tìm không dấu, lọc theo nhóm, mở hướng dẫn', (t) async {
      await pump(t, const GenreLibraryScreen());
      expect(find.text('Pop & V-pop'), findsWidgets);
      await t.enterText(find.byKey(const Key('genre-search')), 'neo soul');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('genre-card-neo_soul')), findsOneWidget);
      expect(find.byKey(const Key('genre-card-trap')), findsNothing);

      await t.enterText(find.byKey(const Key('genre-search')), 'xyzkhongco');
      await t.pumpAndSettle();
      expect(find.textContaining('Không tìm thấy'), findsOneWidget);

      await t.tap(find.byTooltip('Xóa'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'Indie & Rock'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('genre-card-trap')), findsNothing);
      await t.scrollUntilVisible(find.byKey(const Key('genre-card-shoegaze')), 200, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('genre-card-shoegaze')));
      await t.pumpAndSettle();
      expect(find.byType(GenreGuideScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Shoegaze'), findsOneWidget);
    });

    testWidgets('Hướng dẫn: nghe beat mẫu, đánh dấu đã học (+XP một lần), dòng liên quan', (t) async {
      final played = <int>[];
      AudioService.instance.testHook = (kind, data, _) => played.add(data.length);
      final g = genreById('shoegaze')!;
      await pump(t, GenreGuideScreen(guide: g));
      await t.tap(find.byKey(const Key('genre-play')));
      await t.pumpAndSettle();
      expect(played, isNotEmpty);
      expect(find.text('Dừng'), findsOneWidget);
      await t.tap(find.byKey(const Key('genre-play')));
      await t.pumpAndSettle();
      expect(find.text('Nghe thử beat mẫu'), findsOneWidget);

      final before = ProgressService.instance.totalXp;
      final learned = find.byKey(const Key('genre-learned'));
      await t.scrollUntilVisible(learned, 300, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(learned);
      await t.pumpAndSettle();
      await t.tap(learned);
      await t.pumpAndSettle();
      expect(ProgressService.instance.totalXp, before + Xp.genreGuide);
      expect(genreLearned('shoegaze'), isTrue);
      expect(find.text('Đã học dòng nhạc này'), findsOneWidget);
      expect(ProgressService.instance.addXp(Xp.genreGuide, onceKey: 'genre:shoegaze'), 0);

      final rel = genreById(g.related.first)!;
      await t.tap(find.widgetWithText(ActionChip, rel.name));
      await t.pumpAndSettle();
      expect(find.widgetWithText(AppBar, rel.name), findsOneWidget);
    });

    testWidgets('Mở beat mẫu trong Beat Studio, cất bản nháp cũ vào thư viện', (t) async {
      final old = Beat(name: 'Beat cũ');
      old.pattern.drums[DrumSound.kick]![0] = 1;
      await BeatStore.instance.saveDraft(old);
      final g = genreById('neo_soul')!;
      await pump(t, GenreGuideScreen(guide: g));
      await t.tap(find.byKey(const Key('genre-open-studio')));
      await t.pumpAndSettle();
      expect(find.textContaining('${g.recipe.bpm} BPM'), findsWidgets);
      expect(BeatStore.instance.beats.map((b) => b.name), contains('Beat cũ (nháp)'));
      expect(find.textContaining('Đã cất bản nháp cũ'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      final draft = await BeatStore.instance.loadDraft();
      expect(draft!.name, g.name);
      expect(draft.patterns.length, 2);
      expect(draft.song.length, g.arrangement.length);
    });
  });
}
