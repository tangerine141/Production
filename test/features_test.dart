import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/main.dart';
import 'package:music_production_academy/models/beat.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/beat_engine.dart';
import 'package:music_production_academy/services/beat_store.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/services/file_share.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/services/reminder_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Đọc các sự kiện note-on trong một file MIDI (đủ dùng cho kiểm thử).
({int format, int tracks, int ppq, List<(int track, int tick, int status, int note)> notes, int tempo}) parseMidi(Uint8List b) {
  final d = ByteData.sublistView(b);
  expect(String.fromCharCodes(b.sublist(0, 4)), 'MThd');
  final format = d.getUint16(8);
  final nTracks = d.getUint16(10);
  final ppq = d.getUint16(12);
  var off = 14;
  final notes = <(int, int, int, int)>[];
  var tempo = 0;
  for (var t = 0; t < nTracks; t++) {
    expect(String.fromCharCodes(b.sublist(off, off + 4)), 'MTrk');
    final len = d.getUint32(off + 4);
    var p = off + 8;
    final end = p + len;
    var tick = 0;
    int vlq() {
      var v = 0;
      while (true) {
        final c = b[p++];
        v = (v << 7) | (c & 0x7F);
        if (c & 0x80 == 0) return v;
      }
    }

    var sawEnd = false;
    while (p < end) {
      tick += vlq();
      final st = b[p++];
      if (st == 0xFF) {
        final type = b[p++];
        final l = vlq();
        if (type == 0x51) tempo = (b[p] << 16) | (b[p + 1] << 8) | b[p + 2];
        if (type == 0x2F) sawEnd = true;
        p += l;
      } else if (st & 0xF0 == 0xC0) {
        p += 1;
      } else {
        final note = b[p++];
        final vel = b[p++];
        if (st & 0xF0 == 0x90 && vel > 0) notes.add((t, tick, st, note));
      }
    }
    expect(sawEnd, isTrue, reason: 'track $t phải có End of Track');
    off = end;
  }
  expect(off, b.length);
  return (format: format, tracks: nTracks, ppq: ppq, notes: notes, tempo: tempo);
}

void main() {
  late DateTime now;
  final p = ProgressService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 3, 10, 9);
    p.clock = () => now;
    ReminderService.instance.clock = () => now;
    AudioService.instance.testHook = (_, _, _) {};
    await p.load();
  });

  group('XP & chuỗi ngày', () {
    test('Thưởng một lần, không “cày” lại bằng cách bỏ tick rồi tick lại', () {
      p.setTheoryDone('b1', true);
      p.setTheoryDone('b1', false);
      p.setTheoryDone('b1', true);
      expect(p.totalXp, Xp.theory);
      p.setPracticeDone('b1', 0, true);
      p.setPracticeDone('b1', 1, true);
      expect(p.todayXp, Xp.theory + 2 * Xp.practice);
    });

    test('Quiz đạt ≥70% được thưởng, thi tổng kết thưởng lớn hơn', () {
      p.recordQuiz('b1', 50);
      expect(p.totalXp, 2); // có làm bài → vẫn được ghi nhận học hôm nay
      p.recordQuiz('b1', 80);
      expect(p.totalXp, 2 + Xp.quizPass);
      p.recordQuiz('exam_basic', 90);
      expect(p.totalXp, 2 + Xp.quizPass + Xp.examPass + 2);
    });

    test('Chuỗi ngày: liên tiếp, nguy cơ mất, đứt chuỗi', () {
      expect(p.streak, 0);
      p.addXp(10);
      expect(p.streak, 1);
      now = DateTime(2026, 3, 11, 20);
      expect(p.streak, 1, reason: 'hôm nay chưa học nhưng chuỗi vẫn còn');
      expect(p.streakAtRisk, isTrue);
      p.addXp(5);
      expect(p.streak, 2);
      expect(p.streakAtRisk, isFalse);
      now = DateTime(2026, 3, 12, 8);
      p.addXp(5);
      expect(p.streak, 3);
      expect(p.bestStreak, 3);
      now = DateTime(2026, 3, 15, 8); // bỏ 2 ngày
      expect(p.streak, 0);
      p.addXp(5);
      expect(p.streak, 1);
      expect(p.bestStreak, 3);
      final week = p.lastDays(7);
      expect(week.length, 7);
      expect(week.last.$1, DateTime(2026, 3, 15));
      expect(week.map((e) => e.$2).toList(), [0, 10, 5, 5, 0, 0, 5]);
    });

    test('Mục tiêu ngày và danh hiệu', () {
      p.setDailyGoal(50);
      p.addXp(40);
      expect(p.goalMetToday, isFalse);
      p.addXp(10);
      expect(p.goalMetToday, isTrue);
      expect(p.rank.title, 'Người mới');
      p.addXp(60);
      expect(p.rank.title, 'Beatmaker tập sự');
      expect(p.nextRank!.title, 'Beatmaker');
      expect(p.rankProgress, closeTo(10 / 200, 1e-9));
    });

    test('Giới hạn thưởng theo ngày (luyện tai tối đa 10 lần)', () {
      for (var i = 0; i < 15; i++) {
        p.addCapped('ear', Xp.earCorrect, 10);
      }
      expect(p.totalXp, 10 * Xp.earCorrect);
      now = DateTime(2026, 3, 11, 9);
      expect(p.addCapped('ear', Xp.earCorrect, 10), Xp.earCorrect);
    });

    test('Mở công cụ: +5 XP mỗi công cụ mỗi ngày', () {
      p.recordToolOpened('synth');
      p.recordToolOpened('synth');
      p.recordToolOpened('chords');
      expect(p.totalXp, 2 * Xp.toolDaily);
    });

    test('Lưu & đọc lại XP, chuỗi sau khi mở lại app', () async {
      p.addXp(30);
      now = DateTime(2026, 3, 11, 9);
      p.addXp(30);
      await Future<void>.delayed(Duration.zero);
      await p.load();
      expect(p.totalXp, 60);
      expect(p.streak, 2);
    });
  });

  group('Nhắc học', () {
    test('Lên lịch 7 ngày, bỏ hôm nay khi đã học hoặc đã quá giờ', () async {
      final r = ReminderService.instance;
      await r.setTime(20, 30);
      // Tắt: không có lịch.
      expect(r.scheduled, isEmpty);
      await r.setEnabled(true);
      var plan = r.plan();
      expect(plan.length, 7);
      expect(plan.first, DateTime(2026, 3, 10, 20, 30));
      // Học rồi → bỏ hôm nay.
      p.addXp(5);
      plan = r.plan();
      expect(plan.first, DateTime(2026, 3, 11, 20, 30));
      expect(plan.last, DateTime(2026, 3, 17, 20, 30));
      // Đã quá giờ nhắc hôm nay.
      now = DateTime(2026, 3, 11, 21);
      expect(r.plan().first, DateTime(2026, 3, 12, 20, 30));
      await r.setEnabled(false);
      expect(r.scheduled, isEmpty);
    });

    test('Nội dung nhắc nói về chuỗi khi đang có chuỗi', () {
      final (title, body) = ReminderService.message(0, 5);
      expect(title, contains('5 ngày'));
      expect(body, contains('6 ngày'));
      final (t2, _) = ReminderService.message(3, 0);
      expect(t2, isNotEmpty);
    });
  });

  group('Beat: dựng âm thanh & xuất file', () {
    Beat sample() {
      final b = Beat(name: 'Lofi đêm mưa', bpm: 90, swing: 0.4);
      b.drums[DrumSound.kick]!
        ..[0] = 1
        ..[10] = 1;
      b.drums[DrumSound.snare]!
        ..[4] = 1
        ..[12] = 0.55;
      for (var i = 0; i < 16; i += 2) {
        b.drums[DrumSound.closedHat]![i] = 0.55;
      }
      b.bass
        ..[0] = 0
        ..[6] = 3
        ..[10] = 7;
      return b;
    }

    test('Ô nhịp có độ dài đúng theo BPM, không clip, có bass', () {
      final b = sample();
      final bar = BeatEngine.renderBar(b);
      expect(bar.length, (60 / 90 * 4 * kSampleRate).round());
      expect(bar.every((v) => v.isFinite && v.abs() <= 1), isTrue);
      // Tắt hết trống: vẫn còn tiếng bass.
      b.muted.addAll(DrumSound.values.map(trackKey));
      final bassOnly = BeatEngine.renderBar(b);
      expect(bassOnly.fold<double>(0, (a, v) => a + v * v), greaterThan(100));
      b.muted.add(bassTrack);
      expect(BeatEngine.renderBar(b).every((v) => v == 0), isTrue);
    });

    test('Mọi âm sắc bass đều hợp lệ', () {
      for (final s in BassSound.values) {
        final n = BeatEngine.bassNote(s, 45, 0.4);
        expect(n.every((v) => v.isFinite && v.abs() <= 1.0001), isTrue, reason: s.label);
      }
    });

    test('Nốt bass ngân tới nốt kế tiếp, tối đa 4 bước, dừng ở cuối ô nhịp', () {
      final b = sample();
      expect(BeatEngine.bassLength(b, 0), 4);
      expect(BeatEngine.bassLength(b, 6), 4);
      expect(BeatEngine.bassLength(b, 10), 4);
      b.bass[14] = 2;
      expect(BeatEngine.bassLength(b, 14), 2);
      expect(b.bassMidi(0), 45); // A2
      expect(b.bassMidi(7), 57); // A3
      b.minor = false;
      expect(b.bassMidi(2) - b.bassMidi(0), 4); // quãng 3 trưởng
    });

    test('WAV 4 ô nhịp: header RIFF đúng, độ dài chính xác', () {
      final b = sample();
      final wav = BeatEngine.exportWav(b, bars: 4);
      final d = ByteData.sublistView(wav);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(d.getUint32(24, Endian.little), kSampleRate);
      final samples = (wav.length - 44) ~/ 2;
      expect(samples, 4 * (60 / 90 * 4 * kSampleRate).round());
    });

    test('MIDI: format 1, tempo đúng, đủ nốt trống (kênh 10) và bass', () {
      final b = sample();
      b.drums[DrumSound.perc]![3] = 1; // bước lẻ → bị swing đẩy trễ
      final m = parseMidi(BeatEngine.exportMidi(b, bars: 2));
      expect(m.format, 1);
      expect(m.tracks, 5); // tempo, trống, bass, hợp âm, giai điệu
      expect(m.tempo, (60000000 / 90).round());
      final drumHits = b.drums.values.fold<int>(0, (a, r) => a + r.where((v) => v > 0).length);
      final drums = m.notes.where((n) => n.$1 == 1).toList();
      final bass = m.notes.where((n) => n.$1 == 2).toList();
      expect(drums.length, drumHits * 2);
      expect(drums.every((n) => n.$3 == 0x99), isTrue, reason: 'trống ở kênh 10');
      expect(bass.map((n) => n.$4).take(3).toList(), [45, 50, 57]);
      // Kick ở bước 0 của ô nhịp 2 = tick 16 * 24.
      expect(drums.any((n) => n.$4 == 36 && n.$2 == 16 * (BeatEngine.ppq ~/ 4)), isTrue);
      // Swing đẩy bước lẻ trễ hơn.
      final sw = drums.where((n) => n.$4 == 37).first;
      expect(sw.$2, ((3 + 0.4 * 0.5) * 24).round());
    });

    test('Tên file an toàn (bỏ dấu), JSON lưu/đọc giữ nguyên', () {
      final b = sample();
      expect(BeatEngine.fileName(b, 'wav'), 'Lofi_dem_mua_90bpm.wav');
      b.volume['kick'] = 0.5;
      b.muted.add('perc');
      final c = Beat.fromJson(b.toJson());
      expect(c.name, b.name);
      expect(c.bass, b.bass);
      expect(c.drums[DrumSound.snare], b.drums[DrumSound.snare]);
      expect(c.vol('kick'), 0.5);
      expect(c.muted, {'perc'});
      expect(BeatEngine.renderBar(c), BeatEngine.renderBar(b));
    });
  });

  group('Beat Studio (giao diện)', () {
    Future<void> open(WidgetTester t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(StyleController.instance.tokens),
          home: ToolScreen(tool: toolById('sequencer')!),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('Lưu beat, mở lại từ thư viện, xóa', (t) async {
      await BeatStore.instance.load();
      await open(t);
      await t.tap(find.text('Trap'));
      await t.pumpAndSettle();
      await t.tap(find.text('Lưu'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Trap số 1');
      await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await t.pumpAndSettle();
      expect(BeatStore.instance.beats.single.name, 'Trap số 1');
      expect(BeatStore.instance.beats.single.bpm, 140);
      expect(find.text('Beat của tôi (1)'), findsOneWidget);
      expect(p.totalXp, Xp.toolDaily + Xp.beatSaved);

      // Đổi sang preset khác rồi mở lại beat đã lưu.
      await t.tap(find.text('House'));
      await t.pumpAndSettle();
      expect(find.textContaining('124 BPM'), findsOneWidget);
      await t.tap(find.text('Beat của tôi (1)'));
      await t.pumpAndSettle();
      await t.tap(find.text('Trap số 1').last);
      await t.pumpAndSettle();
      expect(find.textContaining('140 BPM'), findsOneWidget);

      // Xóa.
      await t.tap(find.text('Beat của tôi (1)'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Xóa Trap số 1'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Xóa'));
      await t.pumpAndSettle();
      expect(BeatStore.instance.beats, isEmpty);
    });

    testWidgets('Xuất WAV và MIDI qua bảng chia sẻ', (t) async {
      final shared = <(String, String, Uint8List)>[];
      FileShare.testHook = (bytes, name, mime) async => shared.add((name, mime, bytes));
      addTearDown(() => FileShare.testHook = null);
      await open(t);
      for (final (option, bars) in [('WAV – file âm thanh', 4), ('MIDI – nốt nhạc cho DAW', 8)]) {
        await t.tap(find.text('Xuất'));
        await t.pumpAndSettle();
        if (bars == 8) {
          await t.tap(find.text('8 ô nhịp'));
          await t.pumpAndSettle();
        }
        await t.tap(find.text(option));
        await t.pumpAndSettle();
      }
      expect(shared.map((e) => e.$1).toList(), ['House_124bpm.wav', 'House_124bpm.mid']);
      expect(shared[0].$2, 'audio/wav');
      expect(String.fromCharCodes(shared[0].$3.sublist(0, 4)), 'RIFF');
      expect((shared[0].$3.length - 44) ~/ 2, 4 * (60 / 124 * 4 * kSampleRate).round());
      final midi = parseMidi(shared[1].$3);
      expect(midi.notes.where((n) => n.$1 == 1 && n.$4 == 36).length, 4 * 8, reason: '4 kick × 8 ô nhịp');
      expect(find.text('Đã xuất House_124bpm.mid'), findsOneWidget);
    });

    testWidgets('Bấm ô bassline phát nốt và cập nhật pattern; mixer, bản nháp', (t) async {
      final played = <Float32List>[];
      AudioService.instance.testHook = (k, s, _) => played.add(s);
      await open(t);
      await t.tap(find.text('Xóa'));
      await t.pumpAndSettle();
      // Hàng “Gốc · A3” (nốt gốc cao của hợp âm Am): bấm ô đầu tiên.
      final label = find.text('Gốc · A3');
      await t.scrollUntilVisible(label, 200, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(label);
      await t.pumpAndSettle();
      final row = t.getRect(label);
      await t.tapAt(Offset(row.left + 78 + 6, row.center.dy));
      await t.pumpAndSettle();
      expect(played, isNotEmpty);
      await t.pump(const Duration(seconds: 1)); // lưu nháp
      final draft = await BeatStore.instance.loadDraft();
      expect(draft!.bass[0], 7);
      // Mixer mở được.
      await t.scrollUntilVisible(find.text('Mixer'), 200, scrollable: find.byType(Scrollable).first);
      await t.tap(find.text('Mixer'));
      await t.pumpAndSettle();
      expect(find.text('Bass'), findsWidgets);
    });
  });

  group('Chế độ tối', () {
    testWidgets('Pastel Pop đổi được Sáng/Tối, style khác luôn sáng', (t) async {
      await StyleController.instance.set(AppStyleId.pastel);
      await StyleController.instance.setMode(ThemeMode.dark);
      addTearDown(() => StyleController.instance.setMode(ThemeMode.light));
      await t.pumpWidget(const ProductionAcademyApp());
      await t.pumpAndSettle();
      Brightness b() => Theme.of(t.element(find.text('Production Academy'))).brightness;
      expect(b(), Brightness.dark);
      expect(t.element(find.text('Production Academy')).style.card, darkStyles[AppStyleId.pastel]!.card);
      await StyleController.instance.set(AppStyleId.mint);
      await t.pumpAndSettle();
      expect(b(), Brightness.light);
      expect(StyleController.instance.hasDark, isFalse);
      await StyleController.instance.set(AppStyleId.pastel);
      await t.pumpAndSettle();
      expect(b(), Brightness.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_mode'), 'dark');
    });
  });

  group('Trang chủ hiển thị động lực', () {
    testWidgets('Thẻ mục tiêu ngày cập nhật, hiện thông báo +XP', (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await StyleController.instance.set(AppStyleId.pastel);
      await t.pumpWidget(const ProductionAcademyApp());
      await t.pumpAndSettle();
      expect(find.text('0 ngày liên tiếp'), findsOneWidget);
      p.setTheoryDone('b1', true);
      await t.pump();
      expect(find.text('+20 XP  ·  Hôm nay 20/30'), findsOneWidget);
      expect(find.text('1 ngày liên tiếp'), findsOneWidget);
      expect(find.text('Còn 10 XP để đạt mục tiêu ngày'), findsOneWidget);
      await t.pumpAndSettle(const Duration(seconds: 2));
      p.setPracticeDone('b1', 0, true);
      await t.pump();
      expect(find.textContaining('Đạt mục tiêu ngày'), findsOneWidget);
      await t.pumpAndSettle(const Duration(seconds: 3));
    });
  });
}
