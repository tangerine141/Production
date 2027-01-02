import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/data/progressions.dart';
import 'package:music_production_academy/models/beat.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/beat_engine.dart';
import 'package:music_production_academy/services/beat_store.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/services/file_share.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/arrange_tool.dart';
import 'package:music_production_academy/tools/beat_song_view.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features_test.dart' show parseMidi;

Beat demo() {
  final b = Beat(name: 'Demo', bpm: 120, keyRoot: 9, minor: true); // A thứ
  final p = b.pattern
    ..progression.setAll(0, [0])
    ..progression.addAll([5, 2, 6]); // Am – F – C – G
  p.drums[DrumSound.kick]!
    ..[0] = 1
    ..[8] = 1;
  p.chordHits[0] = true;
  p.bass
    ..[0] = 0
    ..[8] = 4;
  p.melody
    ..[0] = 4
    ..[4] = 2
    ..[8] = 0;
  return b;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AudioService.instance.testHook = (_, _, _) {};
    await ProgressService.instance.load();
  });

  group('Hợp âm & giai điệu', () {
    test('Hợp âm trong giọng: tên, bậc La Mã, voicing gọn', () {
      final b = demo();
      expect([for (final d in b.pattern.progression) b.chordName(d)], ['Am', 'F', 'C', 'G']);
      expect(b.chordRoman(0), 'i');
      expect(b.chordRoman(5), 'VI');
      expect(b.chordMidis(0), [57, 60, 64]); // A3 C4 E4
      expect(b.chordMidis(5), [57, 60, 65]); // A3 C4 F4 (đảo 1 — gần Am)
      for (var d = 0; d < 7; d++) {
        final n = b.chordMidis(d);
        expect(n.last - n.first, lessThanOrEqualTo(13), reason: 'hợp âm bậc $d nằm trong 1 quãng tám');
        expect(n.every((x) => x >= 52 && x <= 67), isTrue);
      }
      b.chord7 = true;
      expect(b.chordName(0), 'Am7');
      expect(b.chordMidis(0).length, 4);
      b
        ..minor = false
        ..keyRoot = 0
        ..chord7 = false;
      expect(
        [
          for (final d in [0, 4, 5, 3]) b.chordName(d),
        ],
        ['C', 'G', 'Am', 'F'],
      );
    });

    test('Bass đi theo nốt gốc của hợp âm', () {
      final b = demo();
      expect(b.bassMidi(0, chordDegree: 0), 45); // A2
      expect(b.bassMidi(0, chordDegree: 5), 41); // F2 (hạ quãng tám)
      expect(b.bassMidi(0, chordDegree: 2), 48); // C3
      expect(b.bassMidi(4, chordDegree: 0), 52); // E3 = quãng 5 của Am
    });

    test('Vòng lặp dài đúng số hợp âm, MIDI có đủ 4 nhạc cụ đúng nốt', () {
      final b = demo();
      final loop = BeatEngine.renderLoop(b);
      expect(loop.length, 4 * BeatEngine.barSamples(b));
      expect(loop.every((v) => v.isFinite && v.abs() <= 1), isTrue);
      final m = parseMidi(BeatEngine.exportMidi(b, bars: 4));
      expect(m.tracks, 5);
      List<int> track(int t) => [for (final n in m.notes.where((n) => n.$1 == t)) n.$4];
      // Bass: nốt gốc rồi quãng 5 của từng hợp âm.
      expect(track(2), [45, 52, 41, 48, 48, 55, 43, 50]);
      // Hợp âm: mỗi ô nhịp một hợp âm 3 nốt.
      final chords = m.notes.where((n) => n.$1 == 3).toList();
      expect(chords.length, 12);
      expect(chords.take(3).map((n) => n.$4).toSet(), {57, 60, 64});
      expect(chords.skip(3).take(3).map((n) => n.$4).toSet(), {57, 60, 65});
      expect(chords.every((n) => n.$3 == 0x91), isTrue, reason: 'hợp âm ở kênh 2');
      // Giai điệu lặp lại mỗi ô nhịp: E5? → bậc 4 của A thứ = E, 2 = C, 0 = A.
      expect(track(4).take(3).toList(), [b.melodyMidi(4), b.melodyMidi(2), b.melodyMidi(0)]);
      expect(track(4).length, 12);
    });

    test('Gợi ý giai điệu: trong khoảng, phách mạnh là nốt hợp âm', () {
      final b = demo();
      for (var seed = 0; seed < 30; seed++) {
        final m = BeatEngine.suggestMelody(b, b.pattern, math.Random(seed));
        expect(m.length, 16);
        expect(m.where((x) => x >= 0).length, greaterThanOrEqualTo(4));
        expect(m.every((x) => x >= -1 && x < Pattern.melodyRows), isTrue);
        for (var i = 0; i < 16; i += 4) {
          if (m[i] >= 0 && i > 0) expect({0, 2, 4}.contains(m[i] % 7), isTrue, reason: 'seed $seed bước $i');
        }
      }
    });

    test('Mọi vòng gợi ý đều hợp lệ và có tên hợp âm', () {
      for (final minor in [true, false]) {
        final b = Beat(minor: minor, keyRoot: 2);
        for (final idea in minor ? minorProgressions : majorProgressions) {
          expect(idea.degrees.length, inInclusiveRange(1, Pattern.maxChords));
          b.chord7 = idea.sevenths;
          for (final d in idea.degrees) {
            expect(b.chordName(d), isNot(contains('?')));
          }
        }
      }
      for (final (_, r) in chordRhythms) {
        expect(r.length, 16);
      }
    });
  });

  group('Ghép pattern thành bài', () {
    test('Áp mẫu bố cục: tạo pattern B, đoạn cao trào dùng B với đủ lớp', () {
      final b = demo();
      final created = applySections(b, songTemplates.first.sections);
      expect(created, isTrue);
      expect(b.patterns.map((p) => p.name), ['A', 'B']);
      expect(b.song.map((s) => s.label).toList(), songTemplates.first.sections.map((s) => s.name).toList());
      final intro = b.song.first;
      expect(intro.layers, {Layer.chords, Layer.melody});
      final chorus = b.song.firstWhere((s) => s.label == 'Chorus');
      expect(chorus.pattern, 1);
      expect(chorus.layers, {...Layer.values});
      expect(b.songBars, songTemplates.first.sections.fold<int>(0, (a, s) => a + s.bars));
    });

    test('Dựng cả bài: độ dài đúng, lớp tắt thì im lặng, MIDI theo đoạn', () {
      final b = demo();
      b.patterns.add(b.pattern.copy(name: 'B'));
      b.song.addAll([
        SongSection(label: 'Intro', bars: 2, layers: {Layer.chords}),
        SongSection(label: 'Chorus', pattern: 1, bars: 4),
      ]);
      final bar = BeatEngine.barSamples(b);
      final audio = BeatEngine.renderSong(b);
      expect(audio.length, 6 * bar + 2 * kSampleRate);
      expect(audio.every((v) => v.isFinite && v.abs() <= 1), isTrue);
      // Cuối bài fade về 0.
      expect(audio.last.abs(), lessThan(1e-3));

      final m = parseMidi(BeatEngine.exportMidi(b, song: true));
      final firstDrum = m.notes.where((n) => n.$1 == 1).map((n) => n.$2).reduce(math.min);
      expect(firstDrum, 2 * 16 * (BeatEngine.ppq ~/ 4), reason: 'Intro không có trống → trống bắt đầu ở ô nhịp 3');
      expect(m.notes.where((n) => n.$1 == 3).length, 6 * 3, reason: 'hợp âm có trong cả 6 ô nhịp');
      expect(m.notes.where((n) => n.$1 == 4).length, 4 * 3, reason: 'giai điệu chỉ có ở Chorus');

      // Tắt tiếng (mixer) bass → không còn nốt bass dù đoạn bật lớp bass.
      b.muted.add(bassTrack);
      expect(parseMidi(BeatEngine.exportMidi(b, song: true)).notes.where((n) => n.$1 == 2), isEmpty);
    });

    test('JSON: lưu/đọc nhiều pattern + bài; đọc được beat định dạng cũ', () {
      final b = demo();
      b.patterns.add(b.pattern.copy(name: 'B')..progression.setAll(0, [3]));
      b.song.add(SongSection(label: 'Verse', pattern: 1, bars: 8, layers: {Layer.drums, Layer.bass}));
      b
        ..chord7 = true
        ..chordSound = ChordSound.pad
        ..leadSound = LeadSound.saw;
      final c = Beat.fromJson(b.toJson());
      expect(c.patterns.length, 2);
      expect(c.patterns[1].progression, [3, 5, 2, 6]);
      expect(c.pattern.melody, b.pattern.melody);
      expect(c.pattern.chordHits, b.pattern.chordHits);
      expect(c.song.single.layers, {Layer.drums, Layer.bass});
      expect(c.chordSound, ChordSound.pad);
      expect(c.leadSound, LeadSound.saw);
      expect(BeatEngine.renderLoop(c), BeatEngine.renderLoop(b));

      // Định dạng v1: chỉ có drums + bass ở cấp ngoài.
      final legacy = Beat.fromJson({
        'name': 'Cũ',
        'bpm': 100,
        'drums': {
          'kick': [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0],
        },
        'bass': [0, -1, -1, -1, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1],
        'key': 2,
        'minor': true,
      });
      expect(legacy.patterns.single.name, 'A');
      expect(legacy.drums[DrumSound.kick]![4], 1);
      expect(legacy.bass[4], 3);
      expect(legacy.pattern.progression, [0]);
      expect(legacy.song, isEmpty);
    });
  });

  group('Beat Studio – hợp âm & bài hát (giao diện)', () {
    Future<void> open(WidgetTester t, {Widget? child}) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(StyleController.instance.tokens),
          home: ToolScreen(tool: toolById(child == null ? 'sequencer' : 'arrange')!, child: child),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<Finder> reveal(WidgetTester t, Finder f) async {
      if (f.evaluate().isEmpty) {
        final sc = find.byType(Scrollable).first;
        t.state<ScrollableState>(sc).position.jumpTo(0);
        await t.pump();
        if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 250, scrollable: sc);
      }
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      return f;
    }

    Future<void> tapF(WidgetTester t, Finder f) async {
      await reveal(t, f);
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    Future<void> tapText(WidgetTester t, String text) => tapF(t, find.text(text));

    testWidgets('Gợi ý vòng hợp âm: nghe thử rồi áp dụng', (t) async {
      final played = <(String, Float32List)>[];
      AudioService.instance.testHook = (k, s, _) => played.add((k, s));
      await open(t);
      await tapText(t, 'Trap'); // E thứ, vòng i–VI
      await reveal(t, find.byTooltip('Đổi hợp âm ô 1'));
      expect(find.text('Em'), findsWidgets);
      expect(find.text('C'), findsWidgets);
      await tapText(t, 'Gợi ý vòng hợp âm');
      expect(find.text('Em  –  C  –  G  –  D'), findsOneWidget); // Epic / EDM trong E thứ
      await t.tap(find.byTooltip('Nghe Epic / EDM'));
      await t.pump();
      expect(played.last.$2.length, greaterThan(4 * BeatEngine.barSamples(Beat(bpm: 140)) - 10));
      await t.tap(find.text('Epic / EDM'));
      await t.pumpAndSettle();
      await reveal(t, find.byTooltip('Đổi hợp âm ô 1'));
      for (final name in ['Em', 'C', 'G', 'D']) {
        expect(find.text(name), findsWidgets);
      }
      expect(find.textContaining('Đã dùng vòng Epic / EDM'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      final draft = await BeatStore.instance.loadDraft();
      expect(draft!.pattern.progression, [0, 5, 2, 6]);
    });

    testWidgets('Gợi ý giai điệu, đổi hợp âm 1 ô qua menu', (t) async {
      await open(t);
      await tapText(t, 'Xóa giai điệu');
      await tapText(t, 'Gợi ý giai điệu');
      await t.pump(const Duration(seconds: 1));
      var draft = await BeatStore.instance.loadDraft();
      expect(draft!.pattern.melody.where((m) => m >= 0), isNotEmpty);
      // House: Am F C G — đổi ô 2 thành Dm (iv).
      await tapF(t, find.byTooltip('Đổi hợp âm ô 2'));
      await t.tap(find.text('iv  ·  Dm'));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      draft = await BeatStore.instance.loadDraft();
      expect(draft!.pattern.progression, [0, 3, 2, 6]);
    });

    testWidgets('Nhân bản pattern, dựng bài từ mẫu, phát cả bài, xuất cả bài', (t) async {
      final played = <(String, Float32List)>[];
      AudioService.instance.testHook = (k, s, _) => played.add((k, s));
      final shared = <String>[];
      FileShare.testHook = (bytes, name, mime) async => shared.add(name);
      addTearDown(() => FileShare.testHook = null);
      await open(t);
      await tapText(t, 'Nhân bản');
      expect(await reveal(t, find.text('Pattern B')), findsOneWidget);
      await tapText(t, 'Bài hát');
      await tapText(t, 'EDM / House');
      expect(await reveal(t, find.text('Drop')), findsWidgets);
      expect(find.textContaining('Đã dựng bố cục EDM / House'), findsOneWidget);

      await tapText(t, 'Phát bài');
      await t.pump(const Duration(milliseconds: 100));
      final edm = songTemplates.firstWhere((x) => x.name == 'EDM / House');
      final bars = edm.sections.fold<int>(0, (a, s) => a + s.bars);
      final beat = Beat(bpm: 124);
      expect(played.last.$1, 'track');
      expect(played.last.$2.length, bars * BeatEngine.barSamples(beat) + 2 * kSampleRate);
      await tapText(t, 'Dừng');

      await tapText(t, 'Xuất');
      expect(find.text('Cả bài'), findsOneWidget);
      await t.tap(find.text('WAV – file âm thanh'));
      await t.pumpAndSettle();
      expect(shared.single, 'House_full_124bpm.wav');
    });

    testWidgets('Đoạn trong bài: tắt lớp, đổi pattern, thêm/xóa đoạn', (t) async {
      await open(t);
      await tapText(t, 'Bài hát');
      expect(find.text('Bài hát chưa có đoạn nào'), findsOneWidget);
      await tapText(t, 'Verse');
      expect(find.text('Ô nhịp 1 · 0:00'), findsOneWidget);
      // Tắt lớp Trống của đoạn Verse.
      await tapF(t, find.widgetWithText(FilterChip, 'Trống'));
      await t.pump(const Duration(seconds: 1));
      final draft = await BeatStore.instance.loadDraft();
      expect(draft!.song.single.layers.contains(Layer.drums), isFalse);
      // Xóa đoạn.
      await tapF(t, find.byTooltip('Tùy chọn đoạn'));
      await t.tap(find.text('Xóa đoạn'));
      await t.pumpAndSettle();
      expect(find.text('Bài hát chưa có đoạn nào'), findsOneWidget);
    });

    testWidgets('Bài hát: chọn đoạn, nghe từ đoạn đó, lặp đoạn, sửa pattern, kéo đổi thứ tự', (t) async {
      final played = <(String, Float32List)>[];
      AudioService.instance.testHook = (k, s, _) => played.add((k, s));
      await open(t);
      await tapText(t, 'Bài hát');
      await tapText(t, 'Pop / V-pop');
      final pop = songTemplates.firstWhere((x) => x.name == 'Pop / V-pop');
      final beat = Beat(bpm: 124);
      final bar = BeatEngine.barSamples(beat);
      final total = pop.sections.fold<int>(0, (a, s) => a + s.bars);
      Future<void> press(Finder f) async {
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 100));
      }

      // Chạm đoạn thứ 3 trên dòng thời gian rồi phát: nghe từ đúng đoạn đó tới hết.
      await tapF(t, find.byKey(const Key('timeline-2')));
      expect(find.textContaining('3. ${pop.sections[2].name}'), findsOneWidget);
      await press(find.byKey(const Key('transport-play')));
      final skipped = pop.sections[0].bars + pop.sections[1].bars;
      expect(played.last.$1, 'track');
      expect(played.last.$2.length, closeTo((total - skipped) * bar + 2 * kSampleRate, 64));
      // Đang phát, bấm “đoạn sau”: nhảy sang đoạn 4 ngay.
      await press(find.byTooltip('Đoạn sau'));
      expect(played.last.$2.length, closeTo((total - skipped - pop.sections[2].bars) * bar + 2 * kSampleRate, 64));
      // Bật lặp: chỉ phát riêng đoạn đang chọn.
      await press(find.byKey(const Key('loop-section')));
      expect(played.last.$1, 'loop');
      expect(played.last.$2.length, pop.sections[3].bars * bar);
      await press(find.byKey(const Key('transport-play'))); // dừng

      // Sửa pattern của đoạn: mở lưới, nghe vẫn là đoạn đó, đổi nốt thì dựng lại.
      await tapText(t, 'Sửa pattern B');
      await reveal(t, find.textContaining('Đang sửa pattern B cho đoạn ${pop.sections[3].name}'));
      await press(find.byKey(const Key('transport-play')));
      expect(played.last.$1, 'loop');
      expect(played.last.$2.length, pop.sections[3].bars * bar);
      await press(find.byKey(const Key('transport-play')));
      // Tách riêng để sửa không đụng đoạn khác.
      await tapText(t, 'Tách riêng cho đoạn này');
      await t.pump(const Duration(seconds: 1));
      var draft = (await BeatStore.instance.loadDraft())!;
      expect(draft.patterns.map((p) => p.name), ['A', 'B', 'C']);
      expect(draft.song.where((s) => s.pattern == 2), hasLength(1));
      await tapText(t, 'Về bài hát');

      // Kéo đoạn đầu xuống dưới đoạn thứ hai.
      await reveal(t, find.byKey(const Key('drag-0')));
      final gesture = await t.startGesture(t.getCenter(find.byKey(const Key('drag-0'))));
      await t.pump(const Duration(milliseconds: 200));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pump(const Duration(milliseconds: 400));
      await gesture.up();
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      draft = (await BeatStore.instance.loadDraft())!;
      expect(draft.song.first.label, pop.sections[1].name);
      expect(draft.song[1].label, pop.sections[0].name);
    });

    testWidgets('Từ “Bố cục bài hát” mở thẳng Beat Studio với bố cục đã chọn', (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(StyleController.instance.tokens),
          home: ToolScreen(tool: toolById('arrange')!),
        ),
      );
      await t.pumpAndSettle();
      await tapText(t, 'Lofi');
      await tapText(t, 'Dựng bài này trong Beat Studio');
      expect(find.text('Beat Studio'), findsOneWidget);
      expect(find.text('Phát bài'), findsOneWidget);
      final lofi = songTemplates.firstWhere((x) => x.name == 'Lofi');
      final barSec = 60 / 124 * 4;
      final total = lofi.sections.fold<int>(0, (a, s) => a + s.bars) * barSec;
      expect(find.text('${total ~/ 60}:${(total % 60).round().toString().padLeft(2, '0')}'), findsOneWidget);
      expect(find.text('Pattern B'), findsNothing); // đang ở chế độ Bài hát
      await t.pump(const Duration(seconds: 1));
      final draft = await BeatStore.instance.loadDraft();
      expect(draft!.song.length, lofi.sections.length);
      expect(draft.patterns.length, 2);
    });
  });
}
