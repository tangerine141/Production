import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_production_academy/models/beat.dart';
import 'package:music_production_academy/services/audio_service.dart';
import 'package:music_production_academy/services/beat_engine.dart';
import 'package:music_production_academy/services/beat_store.dart';
import 'package:music_production_academy/services/dsp.dart';
import 'package:music_production_academy/services/progress_service.dart';
import 'package:music_production_academy/theme/app_style.dart';
import 'package:music_production_academy/tools/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Beat không hiệu ứng, chỉ dùng những gì test bật lên.
Beat dryBeat() => Beat(name: 'FX', bpm: 120, sidechain: 0, leadReverb: 0, chordReverb: 0, leadDelay: 0);

double rms(Float32List s, int from, int to) {
  from = from.clamp(0, s.length);
  to = to.clamp(from, s.length);
  if (to == from) return 0;
  var sum = 0.0;
  for (var i = from; i < to; i++) {
    sum += s[i] * s[i];
  }
  return math.sqrt(sum / (to - from));
}

/// Năng lượng dải cao (> [hz]) của đoạn [from, to).
double highEnergy(Float32List s, int from, int to, {double hz = 3000}) {
  final f = Biquad.highPass(hz);
  final part = Float32List.fromList(s.sublist(from, to));
  f.processBuffer(part);
  return rms(part, 0, part.length);
}

double lowEnergy(Float32List s, int from, int to, {double hz = 150}) {
  final f = Biquad.lowPass(hz);
  final part = Float32List.fromList(s.sublist(from, to));
  f.processBuffer(part);
  return rms(part, 0, part.length);
}

/// Đọc các sự kiện Control Change (kênh, số CC, giá trị, tick) của file MIDI.
List<(int, int, int, int)> midiCCs(Uint8List b) {
  final d = ByteData.sublistView(b);
  final n = d.getUint16(10);
  var off = 14;
  final out = <(int, int, int, int)>[];
  for (var t = 0; t < n; t++) {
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

    while (p < end) {
      tick += vlq();
      final st = b[p++];
      if (st == 0xFF) {
        p++;
        final l = vlq();
        p += l;
      } else if (st & 0xF0 == 0xC0) {
        p += 1;
      } else {
        final a = b[p++], v = b[p++];
        if (st & 0xF0 == 0xB0) out.add((st & 0x0F, a, v, tick));
      }
    }
    off = end;
  }
  return out;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AudioService.instance.testHook = (_, _, _) {};
    await ProgressService.instance.load();
  });

  group('Hiệu ứng: sidechain, reverb, delay', () {
    test('Đường sidechain tụt đúng mức ngay sau kick rồi hồi lại trước phách kế', () {
      final b = dryBeat()..sidechain = 0.8;
      final bar = BeatEngine.barSamples(b);
      final beat = bar ~/ 4;
      final env = BeatEngine.sidechainCurve(b, [(0, 1.0), (beat, 1.0)], bar);
      final atk = (0.004 * kSampleRate).round();
      expect(env[atk], closeTo(0.2, 0.01), reason: 'tụt còn 1 − 0.8');
      expect(env[beat - 50], greaterThan(0.95), reason: 'hồi gần đủ trước phách kế tiếp');
      expect(env[beat ~/ 4], inExclusiveRange(0.2, 0.95));
      // Kick nhẹ thì nhún ít hơn; tắt sidechain thì phẳng.
      expect(BeatEngine.sidechainCurve(b, [(0, 0.5)], bar)[atk], closeTo(0.6, 0.01));
      expect(BeatEngine.sidechainCurve(b..sidechain = 0, [(0, 1.0)], bar).every((v) => v == 1), isTrue);
    });

    test('Sidechain làm bass nhỏ lại ngay sau kick (kick vẫn kích dù kéo fader về 0)', () {
      Beat make(double sc) {
        final b = dryBeat()..sidechain = sc;
        b.volume[trackKey(DrumSound.kick)] = 0; // không nghe kick, chỉ để kích sidechain
        for (final i in [0, 4, 8, 12]) {
          b.pattern.drums[DrumSound.kick]![i] = 1;
          b.pattern.bass[i] = 0;
        }
        b.bassSound = BassSound.reese;
        return b;
      }

      final dry = BeatEngine.renderLoop(make(0));
      final ducked = BeatEngine.renderLoop(make(0.8));
      final beat = BeatEngine.barSamples(make(0)) ~/ 4;
      final early = (from: (0.01 * kSampleRate).round(), to: (0.05 * kSampleRate).round());
      final late = (from: (beat * 0.8).round(), to: (beat * 0.95).round());
      expect(rms(ducked, beat + early.from, beat + early.to) / rms(dry, beat + early.from, beat + early.to), lessThan(0.5));
      expect(rms(ducked, beat + late.from, beat + late.to) / rms(dry, beat + late.from, beat + late.to), greaterThan(0.75));
    });

    test('Delay vọng đúng thời gian, nhỏ dần; reverb có đuôi tắt dần', () {
      final d = Delay(0.25, feedback: 0.5);
      final out = <double>[for (var i = 0; i < kSampleRate; i++) d.process(i == 0 ? 1.0 : 0.0)];
      final n = (0.25 * kSampleRate).round();
      expect(out[n], closeTo(1, 1e-6));
      expect(out.sublist(1, n).every((v) => v == 0), isTrue);
      final echo2 = out.sublist(2 * n - 5, 2 * n + 5).map((v) => v.abs()).reduce(math.max);
      expect(echo2, inExclusiveRange(0.05, 0.5));

      final r = Reverb(size: 0.8);
      final rv = Float32List.fromList([for (var i = 0; i < 2 * kSampleRate; i++) r.process(i == 0 ? 1.0 : 0.0)]);
      expect(rv.every((v) => v.isFinite), isTrue);
      final early = rms(rv, 0, kSampleRate ~/ 4);
      final late = rms(rv, (1.5 * kSampleRate).round(), 2 * kSampleRate);
      expect(early, greaterThan(0));
      expect(late, lessThan(early * 0.3));
    });

    test('Reverb/delay của giai điệu để lại đuôi sau khi bài kết thúc', () {
      Beat make(double rev, double del) {
        final b = dryBeat()
          ..leadReverb = rev
          ..leadDelay = del
          ..leadSound = LeadSound.pluck;
        b.pattern.melody[12] = 4;
        b.song.add(SongSection(label: 'Verse', bars: 1, layers: {Layer.melody}));
        return b;
      }

      final bar = BeatEngine.barSamples(make(0, 0));
      final tail = (from: bar + kSampleRate ~/ 4, to: bar + kSampleRate);
      final dry = BeatEngine.renderSong(make(0, 0));
      final wet = BeatEngine.renderSong(make(0.6, 0.4));
      expect(rms(wet, tail.from, tail.to), greaterThan(rms(dry, tail.from, tail.to) * 3 + 1e-4));
      expect(wet.every((v) => v.isFinite && v.abs() <= 1), isTrue);
    });
  });

  group('Automation theo đoạn', () {
    Beat padSong(SectionAuto auto, {Set<Layer>? layers, bool riser = false}) {
      final b = dryBeat()..chordSound = ChordSound.pad;
      b.pattern.chordHits[0] = true;
      b.pattern.drums[DrumSound.closedHat]!.fillRange(0, 16, 1);
      for (final i in [0, 4, 8, 12]) {
        b.pattern.bass[i] = 0;
      }
      b.song.add(SongSection(label: 'Build-up', bars: 4, layers: layers ?? {...Layer.values}, auto: auto, riser: riser));
      return b;
    }

    test('Tần số cắt: mở dần 250 Hz → ~18 kHz, đóng dần thì ngược lại', () {
      expect(BeatEngine.autoCutoff(SectionAuto.filterOpen, 0), closeTo(250, 1));
      expect(BeatEngine.autoCutoff(SectionAuto.filterOpen, 1), closeTo(18000, 1));
      expect(BeatEngine.autoCutoff(SectionAuto.filterClose, 0), closeTo(18000, 1));
      expect(BeatEngine.autoCutoff(SectionAuto.highPassRise, 1), closeTo(1000, 1));
      var last = 0.0;
      for (var i = 0; i <= 10; i++) {
        final f = BeatEngine.autoCutoff(SectionAuto.filterOpen, i / 10);
        expect(f, greaterThan(last));
        last = f;
      }
    });

    test('Lọc mở dần: ô nhịp đầu tối, ô nhịp cuối sáng', () {
      final open = BeatEngine.renderSong(padSong(SectionAuto.filterOpen));
      final plain = BeatEngine.renderSong(padSong(SectionAuto.none));
      final bar = BeatEngine.barSamples(dryBeat());
      final first = highEnergy(open, 0, bar), last = highEnergy(open, 3 * bar, 4 * bar);
      expect(first, lessThan(last * 0.2), reason: 'đầu đoạn gần như không có dải cao');
      expect(last, greaterThan(highEnergy(plain, 3 * bar, 4 * bar) * 0.5), reason: 'cuối đoạn đã mở gần hết');
      // Không automation thì dải cao đều nhau.
      expect(highEnergy(plain, 0, bar), closeTo(highEnergy(plain, 3 * bar, 4 * bar), highEnergy(plain, 0, bar) * 0.3));
    });

    test('Cắt trầm dần: bass mỏng dần tới cuối đoạn', () {
      final a = BeatEngine.renderSong(padSong(SectionAuto.highPassRise, layers: {Layer.bass}));
      final bar = BeatEngine.barSamples(dryBeat());
      expect(lowEnergy(a, 3 * bar + bar ~/ 2, 4 * bar), lessThan(lowEnergy(a, 0, bar) * 0.3));
    });

    test('Riser: chỉ ở 4 ô nhịp cuối đoạn và to dần', () {
      final b = dryBeat()..song.add(SongSection(label: 'Build-up', bars: 8, layers: {}, riser: true));
      final a = BeatEngine.renderSong(b);
      final bar = BeatEngine.barSamples(b);
      expect(rms(a, 0, 4 * bar), 0, reason: 'đoạn không có lớp nào → 4 ô đầu im lặng');
      expect(rms(a, 7 * bar, 8 * bar), greaterThan(rms(a, 4 * bar, 5 * bar) * 2));
      expect(rms(a, 7 * bar, 8 * bar), greaterThan(0.01));
    });

    test('Mẫu bố cục: Intro/Build-up mở lọc (Build-up có riser), Outro đóng lọc', () {
      SongSection f(String n) => SongSection.forName(n, 8, patternCount: 2);
      expect(f('Build-up').auto, SectionAuto.filterOpen);
      expect(f('Build-up').riser, isTrue);
      expect(f('Intro').auto, SectionAuto.filterOpen);
      expect(f('Outro').auto, SectionAuto.filterClose);
      expect(f('Chorus').hasFx, isFalse);
    });

    test('MIDI: CC74 theo automation lọc, CC91 theo reverb', () {
      final b = padSong(SectionAuto.filterOpen)..leadReverb = 0.5;
      b.song.add(SongSection(label: 'Drop', bars: 2));
      final cc = midiCCs(BeatEngine.exportMidi(b, song: true));
      final bright = cc.where((c) => c.$1 == 1 && c.$2 == 74).toList()..sort((x, y) => x.$4.compareTo(y.$4));
      expect(bright.length, 4 * 4 + 1, reason: '4 điểm mỗi ô nhịp + 1 điểm trả về 127 ở Drop');
      expect(bright.first.$3, lessThan(5));
      for (var i = 1; i < 16; i++) {
        expect(bright[i].$3, greaterThanOrEqualTo(bright[i - 1].$3));
      }
      expect(bright.last.$3, 127);
      expect(bright.last.$4, 4 * 16 * (BeatEngine.ppq ~/ 4), reason: 'reset đúng đầu đoạn Drop');
      expect(cc.where((c) => c.$1 == 2 && c.$2 == 91).single.$3, 64);
    });

    test('JSON: lưu hiệu ứng & automation; beat cũ nhận giá trị mặc định', () {
      final b = padSong(SectionAuto.highPassRise, riser: true)
        ..sidechain = 0.7
        ..leadReverb = 0.45
        ..chordReverb = 0.05
        ..leadDelay = 0.6
        ..delayTime = DelayTime.quarter;
      final c = Beat.fromJson(b.toJson());
      expect(c.sidechain, 0.7);
      expect(c.leadReverb, 0.45);
      expect(c.chordReverb, 0.05);
      expect(c.leadDelay, 0.6);
      expect(c.delayTime, DelayTime.quarter);
      expect(c.song.single.auto, SectionAuto.highPassRise);
      expect(c.song.single.riser, isTrue);
      final old = Beat.fromJson({
        'name': 'cũ',
        'bpm': 100,
        'song': [
          {'label': 'Verse', 'pattern': 0, 'bars': 4},
        ],
      });
      expect(old.sidechain, 0.35);
      expect(old.delayTime, DelayTime.dotted);
      expect(old.song.single.auto, SectionAuto.none);
    });

    test('Dựng cả bài dài có FX vẫn nhanh', () {
      final b = padSong(SectionAuto.filterOpen, riser: true)
        ..sidechain = 0.5
        ..leadReverb = 0.5
        ..leadDelay = 0.4;
      for (var i = 0; i < 12; i++) {
        b.song.add(SongSection(label: 'Verse', bars: 8, auto: i.isEven ? SectionAuto.filterClose : SectionAuto.none));
      }
      final sw = Stopwatch()..start();
      final a = BeatEngine.renderSong(b);
      sw.stop();
      expect(a.length, 100 * BeatEngine.barSamples(b) + 2 * kSampleRate);
      expect(sw.elapsedMilliseconds, lessThan(8000));
    });
  });

  group('Beat Studio – bảng hiệu ứng & automation (giao diện)', () {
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

    Future<void> reveal(WidgetTester t, Finder f) async {
      if (f.evaluate().isEmpty) {
        final sc = find.byType(Scrollable).first;
        t.state<ScrollableState>(sc).position.jumpTo(0);
        await t.pump();
        if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 250, scrollable: sc);
      }
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
    }

    Future<void> tapF(WidgetTester t, Finder f) async {
      await reveal(t, f);
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    Future<Beat> draft(WidgetTester t) async {
      await t.pump(const Duration(seconds: 1));
      return (await BeatStore.instance.loadDraft())!;
    }

    testWidgets('Gói FX nhanh, nhịp delay hiển thị ms theo BPM', (t) async {
      await open(t);
      await tapF(t, find.text('Club / EDM'));
      var b = await draft(t);
      expect(b.sidechain, 0.65);
      expect(b.leadDelay, 0.3);
      await tapF(t, find.text('1/4'));
      expect(find.text('= 484 ms ở 124 BPM'), findsOneWidget); // House 124 BPM
      await tapF(t, find.text('Khô'));
      b = await draft(t);
      expect([b.sidechain, b.leadReverb, b.chordReverb, b.leadDelay], [0, 0, 0, 0]);
      expect(b.delayTime, DelayTime.quarter);
      await reveal(t, find.textContaining('vạch hồng: kick'));
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('Automation & riser cho từng đoạn trong chế độ Bài hát', (t) async {
      await open(t);
      await tapF(t, find.text('Bài hát'));
      await tapF(t, find.text('Build-up'));
      await reveal(t, find.text('Lọc mở dần'));
      expect(find.text('Lọc mở dần'), findsOneWidget);
      var b = await draft(t);
      expect(b.song.single.auto, SectionAuto.filterOpen);
      expect(b.song.single.riser, isTrue);
      await tapF(t, find.byTooltip('Automation của đoạn'));
      await t.tap(find.text('Cắt trầm dần').last);
      await t.pumpAndSettle();
      await tapF(t, find.widgetWithText(FilterChip, 'Riser'));
      b = await draft(t);
      expect(b.song.single.auto, SectionAuto.highPassRise);
      expect(b.song.single.riser, isFalse);
      expect(find.text('Cắt trầm dần'), findsOneWidget);
    });
  });
}
