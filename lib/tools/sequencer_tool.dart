import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/progressions.dart';
import '../models/beat.dart';
import '../services/audio_service.dart';
import '../services/background.dart';
import '../services/beat_engine.dart';
import '../services/beat_store.dart';
import '../services/dsp.dart';
import '../services/music_theory.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import 'arrange_tool.dart' show Section, fmtTime;
import 'beat_sheets.dart';
import 'beat_fx_panel.dart';
import 'beat_song_view.dart';
import '../l10n/lang.dart';

class _Preset {
  final String name;
  final int bpm;
  final double swing;
  final Map<DrumSound, String> rows; // 'x' = mạnh, 'o' = nhẹ, '.' = tắt
  final String bass; // '0'..'7' = bậc tính từ nốt gốc hợp âm, '.' = nghỉ
  final int key;
  final bool minor;
  final BassSound sound;
  final List<int> progression;
  final String chordRhythm; // 'x' = đánh hợp âm
  final ChordSound chordSound;
  final String melody; // '0'..'9' = bậc âm giai, '.' = nghỉ
  final LeadSound lead;
  final bool chord7;
  const _Preset(
    this.name,
    this.bpm,
    this.swing,
    this.rows,
    this.bass,
    this.key,
    this.minor,
    this.sound, {
    required this.progression,
    required this.chordRhythm,
    required this.chordSound,
    this.melody = '................',
    this.lead = LeadSound.bell,
    this.chord7 = false,
  });
}

const _presets = [
  _Preset(
    'House',
    124,
    0,
    {
      DrumSound.kick: 'x...x...x...x...',
      DrumSound.clap: '....x.......x...',
      DrumSound.closedHat: '.o.o.o.o.o.o.o.o',
      DrumSound.openHat: '..x...x...x...x.',
    },
    '..0...0...0...4.',
    9,
    true,
    BassSound.pluck,
    progression: [0, 5, 2, 6],
    chordRhythm: '..x...x...x...x.',
    chordSound: ChordSound.stab,
    melody: '4...4.2.0...2...',
    lead: LeadSound.pluck,
  ),
  _Preset(
    'Boom bap',
    90,
    0.45,
    {
      DrumSound.kick: 'x......x..x.....',
      DrumSound.snare: '....x.......x...',
      DrumSound.closedHat: 'x.o.x.o.x.o.x.o.',
      DrumSound.perc: '...............o',
    },
    '0......0..4.....',
    2,
    true,
    BassSound.sub808,
    progression: [0, 3],
    chordRhythm: 'x.......x.......',
    chordSound: ChordSound.keys,
    chord7: true,
  ),
  _Preset(
    'Trap',
    140,
    0,
    {
      DrumSound.kick: 'x..x......x.....',
      DrumSound.clap: '........x.......',
      DrumSound.snare: '........x.......',
      DrumSound.closedHat: 'xoxoxoxoxoxxxoxo',
      DrumSound.openHat: '..............x.',
    },
    '0..0......4.....',
    4,
    true,
    BassSound.sub808,
    progression: [0, 5],
    chordRhythm: 'x...............',
    chordSound: ChordSound.pad,
    melody: '7..6..4...4.2...',
    lead: LeadSound.bell,
  ),
  _Preset(
    'Pop / Rock',
    110,
    0,
    {DrumSound.kick: 'x.......x.x.....', DrumSound.snare: '....x.......x...', DrumSound.closedHat: 'x.o.x.o.x.o.x.o.'},
    '0...0...0...4...',
    0,
    false,
    BassSound.pluck,
    progression: [0, 4, 5, 3],
    chordRhythm: 'x...x...x...x...',
    chordSound: ChordSound.keys,
    melody: '4.4.5.4.2...0...',
    lead: LeadSound.flute,
  ),
  _Preset(
    'Lofi',
    80,
    0.5,
    {DrumSound.kick: 'x......x..x.....', DrumSound.snare: '....x.......x...', DrumSound.closedHat: 'x.o.x.o.x.o.x.o.'},
    '0.......4.......',
    0,
    false,
    BassSound.pluck,
    progression: [3, 2, 1, 0],
    chordRhythm: 'x.........x.....',
    chordSound: ChordSound.keys,
    melody: '4...2...1.0.....',
    lead: LeadSound.flute,
    chord7: true,
  ),
  _Preset(
    'Techno',
    130,
    0,
    {
      DrumSound.kick: 'x...x...x...x...',
      DrumSound.closedHat: '..x...x...x...x.',
      DrumSound.clap: '....x.......x...',
      DrumSound.perc: '.o..o..o.o..o..o',
    },
    '..0...0...0.7.0.',
    9,
    true,
    BassSound.acid,
    progression: [0],
    chordRhythm: '...x.......x..x.',
    chordSound: ChordSound.stab,
  ),
  _Preset(
    'Reggaeton',
    95,
    0,
    {DrumSound.kick: 'x...x...x...x...', DrumSound.snare: '...x..x....x..x.', DrumSound.closedHat: 'o.o.o.o.o.o.o.o.'},
    '0..0..0.0..0..0.',
    2,
    true,
    BassSound.sub808,
    progression: [0, 6, 5, 6],
    chordRhythm: 'x..x..x...x..x..',
    chordSound: ChordSound.pluck,
    melody: '..4.4.2...2.0...',
    lead: LeadSound.pluck,
  ),
  _Preset(
    'Drum & Bass',
    172,
    0,
    {DrumSound.kick: 'x.........x.....', DrumSound.snare: '....x.......x...', DrumSound.closedHat: 'o.o.o.o.o.o.o.o.'},
    '0.........0..2..',
    4,
    true,
    BassSound.reese,
    progression: [0, 5, 3, 4],
    chordRhythm: 'x...............',
    chordSound: ChordSound.pad,
  ),
];

/// Nạp nội dung preset vào [p]; nếu [globals] thì đổi cả tempo, giọng, âm sắc của beat.
/// Hiệu ứng mặc định theo thể loại: (sidechain, reverb giai điệu, reverb hợp âm, delay, thời gian delay).
const _presetFx = <String, (double, double, double, double, DelayTime)>{
  'House': (0.6, 0.3, 0.2, 0.25, DelayTime.dotted),
  'Techno': (0.55, 0.25, 0.25, 0.3, DelayTime.dotted),
  'Drum & Bass': (0.4, 0.3, 0.25, 0.2, DelayTime.eighth),
  'Reggaeton': (0.3, 0.25, 0.15, 0.2, DelayTime.eighth),
  'Pop / Rock': (0.25, 0.3, 0.15, 0.15, DelayTime.quarter),
  'Trap': (0.15, 0.4, 0.2, 0.25, DelayTime.dotted),
  'Boom bap': (0.1, 0.2, 0.1, 0.1, DelayTime.quarter),
  'Lofi': (0.2, 0.45, 0.3, 0.2, DelayTime.dotted),
};

void _applyPreset(Beat b, Pattern p, _Preset pr, {required bool globals}) {
  for (final d in DrumSound.values) {
    final row = pr.rows[d] ?? '................';
    for (var i = 0; i < Pattern.steps; i++) {
      p.drums[d]![i] = switch (row[i]) {
        'x' => 1.0,
        'o' => 0.55,
        _ => 0.0,
      };
    }
  }
  for (var i = 0; i < Pattern.steps; i++) {
    p.bass[i] = int.tryParse(pr.bass[i]) ?? -1;
    p.melody[i] = int.tryParse(pr.melody[i]) ?? -1;
    p.chordHits[i] = pr.chordRhythm[i] == 'x';
  }
  p.progression
    ..clear()
    ..addAll(pr.progression);
  if (globals) {
    b
      ..name = pr.name
      ..bpm = pr.bpm.toDouble()
      ..swing = pr.swing
      ..keyRoot = pr.key
      ..minor = pr.minor
      ..chord7 = pr.chord7
      ..bassSound = pr.sound
      ..chordSound = pr.chordSound
      ..leadSound = pr.lead;
    final fx = _presetFx[pr.name];
    if (fx != null) {
      b
        ..sidechain = fx.$1
        ..leadReverb = fx.$2
        ..chordReverb = fx.$3
        ..leadDelay = fx.$4
        ..delayTime = fx.$5;
    }
  }
}

Beat _fromPreset(_Preset p) {
  final b = Beat();
  _applyPreset(b, b.pattern, p, globals: true);
  return b;
}

enum _Mode { pattern, song }

/// Beat Studio: trống + bass + hợp âm + giai điệu theo pattern, ghép pattern thành bài,
/// mixer, lưu beat và xuất WAV/MIDI.
class SequencerTool extends StatefulWidget {
  /// Bố cục bài để dựng ngay khi mở (từ công cụ “Bố cục bài hát”).
  final List<Section>? initialSections;

  /// Beat mở sẵn (vd. beat mẫu của một dòng nhạc). Nháp đang có sẽ được lưu vào thư viện trước.
  final Beat? initialBeat;
  const SequencerTool({super.key, this.initialSections, this.initialBeat});

  @override
  State<SequencerTool> createState() => _SequencerToolState();
}

class _SequencerToolState extends State<SequencerTool> {
  static const tracks = DrumSound.values;
  Beat beat = _fromPreset(_presets.first);
  _Mode mode = _Mode.pattern;
  bool playing = false;
  _Mode playMode = _Mode.pattern;
  int step = -1;
  int playBar = -1; // ô nhịp đang phát (trong vòng pattern hoặc trong bài)
  DateTime? _start;
  Timer? _ticker;
  Timer? _debounce;
  Timer? _draftTimer;
  double _loopSec = 0;
  final _rnd = math.Random();

  // Chế độ bài hát. Giữ theo đối tượng đoạn để kéo đổi thứ tự vẫn đúng đoạn.
  SongSection? _picked; // đoạn đang chọn
  SongSection? _editing; // đoạn đang sửa pattern
  bool loopOne = false; // chỉ nghe lặp đoạn đang chọn
  bool _looping = false; // bản đang phát có lặp một đoạn không
  Float32List? _songData; // bản dựng cả bài, dùng lại khi nhảy đoạn
  int _revision = 0; // tăng mỗi lần beat thay đổi
  int _renderId = 0; // chỉ bản dựng mới nhất được phát
  double _from = 0; // vị trí bắt đầu (giây) khi chưa phát ra tiếng
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Thoát ra ngoài app thì dừng nhạc, không để beat phát mãi ở nền.
    _lifecycle = AppLifecycleListener(onHide: () => playing ? _stop() : null);
    BeatStore.instance.load();
    if (widget.initialSections != null || widget.initialBeat != null) mode = _Mode.song;
    BeatStore.instance.loadDraft().then((d) async {
      if (!mounted) return;
      if (widget.initialBeat != null) {
        if (d != null && !d.isEmpty) {
          final backup = d.copy()..name = tr('{0} (nháp)', [d.name.trim().isEmpty ? 'Beat' : d.name.trim()]);
          await BeatStore.instance.save(backup);
          if (!mounted) return;
          _message(tr('Đã cất bản nháp cũ vào thư viện: “{0}”.', [backup.name]));
        }
        beat = widget.initialBeat!.copy();
        _changed();
        return;
      }
      if (d != null && !d.isEmpty) beat = d;
      if (widget.initialSections != null) {
        final created = applySections(beat, widget.initialSections!);
        if (created) _message(tr('Đã tạo pattern B cho điệp khúc (nhân bản từ A). Hãy làm B “dày” hơn!'));
      }
      _changed(saveDraft: widget.initialSections != null);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker?.cancel();
    _debounce?.cancel();
    if (_draftTimer?.isActive ?? false) BeatStore.instance.saveDraft(beat);
    _draftTimer?.cancel();
    AudioService.instance.stopLoop();
    super.dispose();
  }

  Pattern get pat => beat.pattern;
  double get _stepSec => BeatEngine.stepSec(beat);
  double get _barSec => BeatEngine.barSec(beat);

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          // Nổi phía trên thanh phát để không che nút.
          behavior: beat.song.isNotEmpty && mode == _Mode.song ? SnackBarBehavior.floating : null,
          margin: beat.song.isNotEmpty && mode == _Mode.song ? const EdgeInsets.fromLTRB(12, 0, 12, 76) : null,
        ),
      );
  }

  void _loadBeat(Beat b) {
    beat = b.copy();
    _changed();
  }

  void _changed({bool saveDraft = true}) {
    _songData = null;
    _revision++;
    setState(() {});
    if (saveDraft) {
      _draftTimer?.cancel();
      _draftTimer = Timer(const Duration(milliseconds: 600), () => BeatStore.instance.saveDraft(beat));
    }
    if (!playing) return;
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: playMode == _Mode.song ? 400 : 180), _restart);
  }

  // ---------------------------------------------------------------- phát
  /// Vị trí đoạn đang chọn (0 nếu chưa chọn).
  int get _sel => math.max(0, beat.song.indexWhere((s) => identical(s, _picked)));

  /// Đoạn đang được sửa pattern, hoặc null.
  int? get _editIndex {
    final i = beat.song.indexWhere((s) => identical(s, _editing));
    return i >= 0 && beat.song[i].pattern == beat.current ? i : null;
  }

  int _startBar(int section) => beat.song.take(section).fold(0, (a, s) => a + s.bars);

  /// Dựng lại và phát: đang nghe thì giữ nguyên chỗ, chưa nghe thì bắt đầu từ [_from].
  /// Việc dựng âm thanh chạy ở luồng nền; bản cũ vẫn phát trong lúc chờ.
  Future<void> _restart() async {
    if (playMode == _Mode.song && beat.song.isEmpty) return _stop();
    final id = ++_renderId;
    final whole = playMode == _Mode.song && !_looping;
    final Float32List data;
    if (whole) {
      final cached = _songData;
      if (cached != null) {
        data = cached;
      } else {
        final revision = _revision;
        data = await runInBackground(BeatEngine.renderSong, beat);
        if (revision == _revision) _songData = data;
      }
    } else if (playMode == _Mode.song) {
      data = await runInBackground(BeatEngine.renderSection, (beat, _sel));
    } else {
      data = await runInBackground(BeatEngine.renderLoop, beat);
    }
    if (!mounted || !playing || id != _renderId) return;

    // Giữ nguyên vị trí tương đối để chỉnh khi đang phát không bị “nhảy” về đầu.
    var pos = _from;
    if (_start != null && _loopSec > 0) {
      final el = DateTime.now().difference(_start!).inMicroseconds / 1e6;
      pos = whole ? el : (el % _loopSec);
    }
    if (whole) {
      _loopSec = beat.songBars * _barSec;
      if (pos >= _loopSec) pos = 0;
      _start = DateTime.now().subtract(Duration(microseconds: (pos * 1e6).round()));
      setState(() {}); // bỏ vòng xoay chờ trên nút phát
      // Bỏ phần trước vị trí cần nghe.
      final skip = (pos * kSampleRate).round().clamp(0, data.length - 1);
      await AudioService.instance.playTrack(skip == 0 ? data : data.sublist(skip));
    } else {
      final old = _loopSec;
      _loopSec = data.length / kSampleRate;
      if (old > 0 && old != _loopSec) pos = pos % _loopSec;
      _start = DateTime.now().subtract(Duration(microseconds: (pos * 1e6).round()));
      setState(() {});
      await AudioService.instance.playLoop(data, startAt: Duration(microseconds: (pos * 1e6).round()));
    }
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    // Dừng ở đâu thì chọn đoạn đó, để sửa tiếp ngay.
    if (playing && playMode == _Mode.song && _songPos.$1 >= 0) _picked = beat.song[_songPos.$1];
    await AudioService.instance.stopLoop();
    _start = null;
    _loopSec = 0;
    if (!mounted) return;
    setState(() {
      playing = false;
      step = -1;
      playBar = -1;
    });
  }

  /// Biểu tượng nút phát; xoay tròn khi đang dựng âm thanh lần đầu.
  Widget _playIcon(Color color) {
    if (playing && _start == null) {
      return SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.4, color: color));
    }
    return Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded);
  }

  Future<void> _togglePlay() async {
    if (playing) return _stop();
    if (mode == _Mode.song) return _playSong();
    final edit = _editIndex;
    if (edit != null) {
      _picked = beat.song[edit];
      return _begin(_Mode.song, loop: true);
    }
    return _begin(_Mode.pattern);
  }

  /// Phát bài từ đoạn đang chọn, hoặc lặp riêng đoạn đó.
  Future<void> _playSong() async {
    if (beat.song.isEmpty) {
      _message(tr('Hãy thêm đoạn hoặc chọn một mẫu bố cục trước khi phát cả bài.'));
      return;
    }
    await _begin(_Mode.song, loop: loopOne);
  }

  Future<void> _begin(_Mode kind, {bool loop = false}) async {
    _ticker?.cancel();
    _debounce?.cancel();
    _from = kind == _Mode.song && !loop ? _startBar(_sel) * _barSec : 0.0;
    setState(() {
      playing = true;
      playMode = kind;
      _looping = loop;
      step = -1;
      playBar = -1;
    });
    _start = null;
    _loopSec = 0;
    _ticker = Timer.periodic(const Duration(milliseconds: 20), (_) {
      if (_start == null) return;
      var el = DateTime.now().difference(_start!).inMicroseconds / 1e6;
      if (playMode == _Mode.song && !_looping && el >= _loopSec) {
        _stop().then((_) => _picked = null); // hết bài: quay về đầu
        return;
      }
      if (_looping) el %= _loopSec;
      final s = (el / _stepSec).floor() % Pattern.steps;
      final n = (el / _barSec).floor();
      final bar = playMode == _Mode.pattern ? n % pat.bars : (_looping ? _startBar(_sel) + n : n);
      if (s != step || bar != playBar) {
        setState(() {
          step = s;
          playBar = bar;
        });
      }
    });
    await _restart();
  }

  /// Chọn đoạn; nếu đang phát thì nhảy tới đó ngay.
  void _selectSection(int i) {
    if (i < 0 || i >= beat.song.length) return;
    setState(() => _picked = beat.song[i]);
    if (playing && playMode == _Mode.song) _begin(_Mode.song, loop: _looping);
  }

  void _listenSection(int i) {
    setState(() {
      _picked = beat.song[i];
      loopOne = true;
    });
    _begin(_Mode.song, loop: true);
  }

  void _setLoop(bool value) {
    setState(() => loopOne = value);
    if (playing && playMode == _Mode.song) _begin(_Mode.song, loop: value);
  }

  /// Mở lưới sửa đúng pattern của đoạn; nút Phát sẽ lặp đoạn này.
  void _editSection(int i) {
    final wasPlaying = playing;
    if (playing) _stop();
    setState(() {
      _picked = _editing = beat.song[i];
      beat.current = beat.song[i].pattern;
      mode = _Mode.pattern;
    });
    if (wasPlaying) _begin(_Mode.song, loop: true);
  }

  void _backToSong() {
    if (playing) _stop();
    setState(() {
      _editing = null;
      mode = _Mode.song;
    });
  }

  /// Cho đoạn đang sửa một pattern riêng, sửa không ảnh hưởng đoạn khác.
  void _splitPattern(int i) {
    if (beat.patterns.length >= Beat.maxPatterns) return;
    final name = String.fromCharCode('A'.codeUnitAt(0) + beat.patterns.length);
    beat.patterns.add(pat.copy(name: name));
    beat.current = beat.song[i].pattern = beat.patterns.length - 1;
    _changed();
  }

  /// Ô nhịp đang phát → (đoạn, ô nhịp trong pattern) khi phát cả bài.
  (int section, int barInPattern) get _songPos {
    if (playMode != _Mode.song || playBar < 0) return (-1, -1);
    var acc = 0;
    for (var i = 0; i < beat.song.length; i++) {
      if (playBar < acc + beat.song[i].bars) return (i, playBar - acc);
      acc += beat.song[i].bars;
    }
    return (-1, -1);
  }

  /// Hợp âm (vị trí trong vòng) đang vang của pattern đang chỉnh.
  int get _activeChordSlot {
    if (!playing) return -1;
    if (playMode == _Mode.pattern) return playBar;
    final (sec, b) = _songPos;
    if (sec < 0 || beat.song[sec].pattern != beat.current) return -1;
    return b % pat.bars;
  }

  bool get _showStep => playing && (playMode == _Mode.pattern || (_songPos.$1 >= 0 && beat.song[_songPos.$1].pattern == beat.current));

  void _audition(Float32List data) {
    if (!playing) AudioService.instance.playOnce(data);
  }

  // ---------------------------------------------------------------- chỉnh pattern
  void _toggle(DrumSound t, int i) {
    pat.drums[t]![i] = pat.drums[t]![i] > 0 ? 0 : 1.0;
    _changed();
  }

  void _cycleVelocity(DrumSound t, int i) {
    final v = pat.drums[t]![i];
    pat.drums[t]![i] = v == 0 ? 0.55 : (v > 0.8 ? 0.55 : 1.0);
    _changed();
  }

  void _setBass(int i, int row) {
    pat.bass[i] = pat.bass[i] == row ? -1 : row;
    if (pat.bass[i] >= 0) {
      _audition(BeatEngine.bassNote(beat.bassSound, beat.bassMidi(row, chordDegree: pat.chordAt(0)), _stepSec * 2));
    }
    _changed();
  }

  void _setMelody(int i, int row) {
    pat.melody[i] = pat.melody[i] == row ? -1 : row;
    if (pat.melody[i] >= 0) _audition(BeatEngine.leadNote(beat.leadSound, beat.melodyMidi(row), _stepSec * 2));
    _changed();
  }

  void _setProgression(List<int> degrees, {bool? sevenths}) {
    pat.progression
      ..clear()
      ..addAll(degrees);
    if (sevenths != null) beat.chord7 = sevenths;
    if (!pat.chordHits.contains(true)) pat.chordHits[0] = true;
    _changed();
  }

  /// Nghe thử vòng hợp âm (mỗi hợp âm ngân cả ô nhịp).
  void _auditionProgression(List<int> degrees, {bool? sevenths}) {
    final tmp = beat.copy()..chord7 = sevenths ?? beat.chord7;
    final p = Pattern(progression: degrees, chordHits: List.generate(Pattern.steps, (i) => i == 0));
    final plan = [
      for (var i = 0; i < degrees.length; i++) BarPlay(p, i, {Layer.chords}),
    ];
    runInBackground(BeatEngine.renderOnce, (tmp, plan)).then(AudioService.instance.playOnce);
  }

  void _addPattern() {
    if (beat.patterns.length >= Beat.maxPatterns) return;
    final name = String.fromCharCode('A'.codeUnitAt(0) + beat.patterns.length);
    beat.patterns.add(pat.copy(name: name));
    beat.current = beat.patterns.length - 1;
    _changed();
    _message(tr('Đã tạo pattern {0} (bản sao của {1}). Thay đổi để tạo đoạn mới!', [name, beat.patterns[beat.current - 1].name]));
  }

  Future<void> _deletePattern() async {
    if (beat.patterns.length <= 1) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Xóa pattern {0}?', [pat.name])),
        content: Text(tr('Các đoạn trong bài dùng pattern này cũng bị xóa.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Hủy'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Xóa'))),
        ],
      ),
    );
    if (ok != true) return;
    final idx = beat.current;
    beat.patterns.removeAt(idx);
    beat.song.removeWhere((s) => s.pattern == idx);
    for (final s in beat.song) {
      if (s.pattern > idx) s.pattern--;
    }
    // Đặt lại tên A, B, C… theo thứ tự.
    for (var i = 0; i < beat.patterns.length; i++) {
      beat.patterns[i].name = String.fromCharCode('A'.codeUnitAt(0) + i);
    }
    beat.current = (idx - 1).clamp(0, beat.patterns.length - 1);
    _changed();
  }

  // ---------------------------------------------------------------- lưu / mở / xuất
  Future<void> _save() async {
    final ctrl = TextEditingController(text: beat.name);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Lưu beat')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          decoration: InputDecoration(labelText: tr('Tên beat'), hintText: tr('vd: Lofi đêm mưa')),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Hủy'))),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: Text(tr('Lưu'))),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final overwrite = BeatStore.instance.exists(name);
    beat.name = name.trim();
    await BeatStore.instance.save(beat);
    ProgressService.instance.addCapped('beat', Xp.beatSaved, 3);
    if (!mounted) return;
    setState(() {});
    _message(overwrite ? tr('Đã cập nhật “{0}”', [beat.name]) : tr('Đã lưu “{0}” vào Beat của tôi', [beat.name]));
  }

  Future<void> _openLibrary() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => BeatLibrary(
        onOpen: (b) {
          Navigator.pop(c);
          _loadBeat(b);
        },
      ),
    );
  }

  Future<void> _export() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => ExportSheet(beat: beat, preferSong: mode == _Mode.song),
    );
  }

  Future<void> _showSuggestions() async {
    final ideas = beat.minor ? minorProgressions : majorProgressions;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) {
        final tt = Theme.of(c).textTheme;
        final s = c.style;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Text(tr('Gợi ý vòng hợp âm'), style: tt.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text(
                  tr('Giọng {0} {1} · bấm ▶ để nghe, bấm dòng để dùng.', [noteNames[beat.keyRoot], beat.minor ? tr('thứ') : tr('trưởng')]),
                  style: tt.bodySmall?.copyWith(color: s.textMuted),
                ),
              ),
              for (final idea in ideas)
                () {
                  final chords = diatonicChords(beat.keyRoot, beat.scale, sevenths: idea.sevenths);
                  return ListTile(
                    title: Text(idea.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          idea.degrees.map((d) => chords[d].name).join('  –  '),
                          style: TextStyle(color: s.primary, fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        Text('${idea.degrees.map((d) => chords[d].roman).join('–')} · ${idea.mood}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: tr('Nghe {0}', [idea.name]),
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      onPressed: () => _auditionProgression(idea.degrees, sevenths: idea.sevenths),
                    ),
                    onTap: () {
                      Navigator.pop(c);
                      _setProgression(idea.degrees, sevenths: idea.sevenths);
                      _message(tr('Đã dùng vòng {0}: {1}', [idea.name, idea.degrees.map((d) => chords[d].name).join(' – ')]));
                    },
                  );
                }(),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    final songSec = beat.songBars * _barSec;
    final edit = mode == _Mode.pattern ? _editIndex : null;
    final transport = beat.song.isNotEmpty && (mode == _Mode.song || edit != null);
    final list = ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + (transport ? 0 : MediaQuery.paddingOf(context).bottom)),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(beat.name, style: tt.titleLarge, overflow: TextOverflow.ellipsis),
                  Text(
                    '${beat.bpm.round()} BPM · ${noteNames[beat.keyRoot]} ${beat.minor ? tr('thứ') : tr('trưởng')} · ${beat.patterns.length} pattern${isEn && beat.patterns.length != 1 ? 's' : ''}',
                    style: tt.bodySmall?.copyWith(color: s.textMuted),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: _togglePlay,
              icon: _playIcon(Theme.of(context).colorScheme.onPrimary),
              label: Text(playing ? tr('Dừng') : (mode == _Mode.song ? tr('Phát bài') : tr('Phát'))),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined, size: 18), label: Text(tr('Lưu'))),
            ListenableBuilder(
              listenable: BeatStore.instance,
              builder: (context, _) => OutlinedButton.icon(
                onPressed: _openLibrary,
                icon: const Icon(Icons.library_music_outlined, size: 18),
                label: Text(tr('Beat của tôi ({0})', [BeatStore.instance.beats.length])),
              ),
            ),
            OutlinedButton.icon(onPressed: _export, icon: const Icon(Icons.ios_share_rounded, size: 18), label: Text(tr('Xuất'))),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<_Mode>(
            showSelectedIcon: false,
            segments: [
              const ButtonSegment(value: _Mode.pattern, icon: Icon(Icons.grid_view_rounded), label: Text('Pattern')),
              ButtonSegment(
                value: _Mode.song,
                icon: const Icon(Icons.queue_music_rounded),
                label: Text(
                  beat.song.isEmpty
                      ? tr('Bài hát')
                      : tr('Bài hát · {0}:{1}', [(songSec ~/ 60), (songSec % 60).round().toString().padLeft(2, '0')]),
                ),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (v) {
              if (playing) _stop();
              setState(() {
                mode = v.first;
                _editing = null;
              });
            },
          ),
        ),
        const SizedBox(height: 14),
        if (mode == _Mode.song)
          SongView(
            beat: beat,
            playingSection: playing ? _songPos.$1 : -1,
            selected: _sel,
            playhead: playing && playBar >= 0 ? (playBar + step / Pattern.steps) / math.max(1, beat.songBars) : null,
            onSelect: _selectSection,
            onListen: _listenSection,
            onEdit: _editSection,
            onChanged: _changed,
            onMessage: _message,
          )
        else ...[
          if (edit != null) _editBanner(edit),
          ..._patternEditor(cs, tt, s),
        ],
        const SizedBox(height: 14),
        _tempo(),
        const SizedBox(height: 8),
        FxPanel(beat: beat, onChanged: _changed),
        const SizedBox(height: 8),
        _mixer(tt),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              mode == _Mode.song
                  ? tr(
                      'Mẹo: bài hay cần tương phản. Verse bớt lớp (bỏ giai điệu), Chorus/Drop bật đủ lớp với pattern B dày hơn. Bridge/Breakdown tắt trống để người nghe “thở” trước cao trào cuối. Build-up: lọc mở dần + riser để “kéo” người nghe vào Drop.',
                    )
                  : tr(
                      'Gợi ý: phách chính ở bước 1, 5, 9, 13 (số đậm). Bass nên “khóa” với kick. Giai điệu dễ nhớ khi lặp lại một motif ngắn và rơi vào nốt của hợp âm ở phách mạnh.',
                    ),
              style: tt.bodySmall,
            ),
          ),
        ),
      ],
    );
    return Column(
      children: [
        Expanded(child: list),
        if (transport) _transport(edit ?? (playing && _songPos.$1 >= 0 ? _songPos.$1 : _sel), editing: edit != null),
      ],
    );
  }

  Widget _editBanner(int i) {
    final s = context.style;
    final sec = beat.song[i];
    final shared = beat.song.where((e) => e.pattern == sec.pattern).length;
    final name = beat.patterns[sec.pattern].name;
    return StyledCard(
      borderColor: s.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Đang sửa pattern {0} cho đoạn {1}', [name, sec.label]), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            shared > 1
                ? tr('Pattern này dùng ở {0} đoạn, sửa ở đây sẽ đổi cả {1} đoạn. Bấm Phát để nghe lặp đoạn {2}.', [
                    shared,
                    shared,
                    sec.label,
                  ])
                : tr('Chỉ đoạn này dùng pattern {0}. Bấm Phát để nghe lặp đoạn {1}.', [name, sec.label]),
            style: TextStyle(fontSize: 12.5, color: s.textMuted, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _backToSong,
                icon: const Icon(Icons.queue_music_rounded, size: 18),
                label: Text(tr('Về bài hát')),
              ),
              if (shared > 1 && beat.patterns.length < Beat.maxPatterns)
                OutlinedButton.icon(
                  onPressed: () => _splitPattern(i),
                  icon: const Icon(Icons.call_split_rounded, size: 18),
                  label: Text(tr('Tách riêng cho đoạn này')),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Thanh phát cố định: lùi/tới đoạn, phát, lặp đoạn.
  Widget _transport(int i, {required bool editing}) {
    final s = context.style;
    final sec = beat.song[i];
    final first = _startBar(i);
    final at = playing && playBar >= 0 ? playBar * _barSec + (step % 16) * _stepSec : first * _barSec;
    return Material(
      color: s.cardDecoration().color,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              IconButton(
                tooltip: tr('Đoạn trước'),
                onPressed: i > 0 && !editing ? () => _selectSection(i - 1) : null,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              IconButton.filled(
                key: const Key('transport-play'),
                tooltip: playing ? tr('Dừng nghe') : tr('Nghe từ đoạn này'),
                onPressed: _togglePlay,
                icon: _playIcon(Theme.of(context).colorScheme.onPrimary),
              ),
              IconButton(
                tooltip: tr('Đoạn sau'),
                onPressed: i < beat.song.length - 1 && !editing ? () => _selectSection(i + 1) : null,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${i + 1}. ${sec.label} · pattern ${beat.patterns[sec.pattern].name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    Text(
                      tr('{0} / {1} · ô {2}–{3}', [fmtTime(at), fmtTime(beat.songBars * _barSec), first + 1, first + sec.bars]),
                      style: TextStyle(fontSize: 12, color: s.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('loop-section'),
                tooltip: tr('Lặp riêng đoạn này'),
                isSelected: editing || loopOne,
                onPressed: editing ? null : () => _setLoop(!loopOne),
                icon: const Icon(Icons.repeat_rounded),
                selectedIcon: Icon(Icons.repeat_on_rounded, color: s.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tempo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(tr('BPM: {0}  ·  1 ô nhịp = {1} s', [beat.bpm.round(), _barSec.toStringAsFixed(2)])),
      Slider(
        min: 60,
        max: 180,
        divisions: 120,
        value: beat.bpm,
        onChanged: (v) {
          beat.bpm = v.roundToDouble();
          _changed();
        },
      ),
      Text(tr('Swing: {0}%  (≈ {1}% theo cách tính của DAW)', [(beat.swing * 100).round(), (50 + beat.swing * 25).round()])),
      Slider(
        value: beat.swing,
        onChanged: (v) {
          beat.swing = v;
          _changed();
        },
      ),
    ],
  );

  List<Widget> _patternEditor(ColorScheme cs, TextTheme tt, StyleTokens s) => [
    // Chọn pattern
    Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < beat.patterns.length; i++)
          ChoiceChip(
            label: Text('Pattern ${beat.patterns[i].name}'),
            selected: beat.current == i,
            onSelected: (_) {
              beat.current = i;
              _changed();
            },
          ),
        if (beat.patterns.length < Beat.maxPatterns)
          ActionChip(avatar: const Icon(Icons.copy_rounded, size: 16), label: Text(tr('Nhân bản')), onPressed: _addPattern),
        if (beat.patterns.length > 1)
          IconButton(tooltip: tr('Xóa pattern {0}', [pat.name]), onPressed: _deletePattern, icon: const Icon(Icons.delete_outline_rounded)),
      ],
    ),
    const SizedBox(height: 12),
    Text(beat.patterns.length > 1 ? tr('Mẫu thể loại (nạp vào pattern {0})', [pat.name]) : tr('Mẫu theo thể loại'), style: tt.labelLarge),
    const SizedBox(height: 6),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in _presets)
          ActionChip(
            label: Text(p.name),
            onPressed: () {
              _applyPreset(beat, pat, p, globals: beat.patterns.length == 1);
              _changed();
            },
          ),
        ActionChip(
          avatar: const Icon(Icons.clear, size: 16),
          label: Text(tr('Xóa')),
          onPressed: () {
            for (final t in tracks) {
              pat.drums[t]!.fillRange(0, Pattern.steps, 0);
            }
            pat.bass.fillRange(0, Pattern.steps, -1);
            pat.melody.fillRange(0, Pattern.steps, -1);
            pat.chordHits.fillRange(0, Pattern.steps, false);
            if (beat.patterns.length == 1) beat.name = tr('Beat mới');
            _changed();
          },
        ),
      ],
    ),
    const SizedBox(height: 16),
    _sectionHeader(Icons.grid_on_rounded, tr('Trống'), s.primary, tt),
    Text(
      tr('Chạm ô để bật/tắt. Nhấn giữ để đổi velocity (mạnh/nhẹ). Chạm tên kênh để tắt tiếng, giữ để nghe thử.'),
      style: tt.bodySmall?.copyWith(color: s.textMuted),
    ),
    const SizedBox(height: 8),
    _stepNumbers(cs),
    for (final t in tracks) _row(t, cs),
    const SizedBox(height: 20),
    ..._chordSection(cs, tt, s),
    const SizedBox(height: 20),
    ..._bassSection(cs, tt, s),
    const SizedBox(height: 20),
    ..._melodySection(cs, tt, s),
  ];

  Widget _sectionHeader(IconData icon, String title, Color color, TextTheme tt, {String? track}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ),
        if (track != null) _trackLabel(track, tr('Bật tiếng'), Theme.of(context).colorScheme),
      ],
    ),
  );

  Widget _stepNumbers(ColorScheme cs) => Row(
    children: [
      const SizedBox(width: 78),
      for (var i = 0; i < Pattern.steps; i++)
        Expanded(
          child: Center(
            child: Text(
              i % 4 == 0 ? '${i ~/ 4 + 1}' : '·',
              style: TextStyle(
                fontSize: 11,
                color: _showStep && i == step ? cs.primary : cs.onSurfaceVariant,
                fontWeight: i % 4 == 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _cell({required bool on, required double strength, required int i, required bool muted, required ColorScheme cs, Color? color}) {
    final c = color ?? cs.primary;
    return Container(
      margin: EdgeInsets.only(left: i % 4 == 0 ? 3 : 1, right: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: on
            ? c.withValues(alpha: muted ? 0.25 : strength)
            : (i ~/ 4).isEven
            ? cs.onSurface.withValues(alpha: 0.10)
            : cs.onSurface.withValues(alpha: 0.06),
        border: _showStep && i == step ? Border.all(color: cs.tertiary, width: 2) : null,
      ),
    );
  }

  Widget _trackLabel(String key, String label, ColorScheme cs, {VoidCallback? onLongPress}) {
    final isMuted = beat.muted.contains(key);
    return SizedBox(
      width: 78,
      child: InkWell(
        onTap: () {
          isMuted ? beat.muted.remove(key) : beat.muted.add(key);
          _changed();
        },
        onLongPress: onLongPress,
        child: Row(
          children: [
            Icon(isMuted ? Icons.volume_off : Icons.volume_up, size: 14, color: isMuted ? cs.error : cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                isMuted && label == tr('Bật tiếng') ? tr('Đang tắt') : label,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(DrumSound t, ColorScheme cs) {
    final isMuted = beat.muted.contains(trackKey(t));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          _trackLabel(trackKey(t), t.label, cs, onLongPress: () => AudioService.instance.playOnce(drum(t))),
          for (var i = 0; i < Pattern.steps; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => _toggle(t, i),
                onLongPress: () => _cycleVelocity(t, i),
                child: AspectRatio(
                  aspectRatio: 0.8,
                  child: _cell(on: pat.drums[t]![i] > 0, strength: pat.drums[t]![i] > 0.8 ? 1 : 0.5, i: i, muted: isMuted, cs: cs),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Một hàng ô bấm (dùng cho bass, giai điệu, nhịp hợp âm).
  Widget _gridRow({
    required Widget label,
    required bool Function(int i) on,
    required double Function(int i) strength,
    required void Function(int i) onTap,
    required bool muted,
    required Color color,
    required ColorScheme cs,
    double height = 20,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.5),
    child: Row(
      children: [
        SizedBox(width: 78, child: label),
        for (var i = 0; i < Pattern.steps; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: SizedBox(
                height: height,
                child: _cell(on: on(i), strength: strength(i), i: i, muted: muted, cs: cs, color: color),
              ),
            ),
          ),
      ],
    ),
  );

  List<Widget> _chordSection(ColorScheme cs, TextTheme tt, StyleTokens s) {
    final color = s.tertiary;
    final active = _activeChordSlot;
    // Bước đang ngân của hợp âm (hiển thị nhạt).
    final held = List.filled(Pattern.steps, false);
    for (var i = 0; i < Pattern.steps; i++) {
      if (!pat.chordHits[i]) continue;
      for (var k = 1; k < BeatEngine.chordLength(pat, i); k++) {
        held[i + k] = true;
      }
    }
    return [
      _sectionHeader(Icons.piano_rounded, tr('Hợp âm'), color, tt, track: chordTrack),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DropdownButton<int>(
            value: beat.keyRoot,
            underline: const SizedBox.shrink(),
            items: [
              for (var k = 0; k < 12; k++) DropdownMenuItem(value: k, child: Text(tr('Giọng {0}', [noteNames[k]]))),
            ],
            onChanged: (v) {
              beat.keyRoot = v ?? 0;
              _changed();
            },
          ),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: true, label: Text(tr('Thứ'))),
              ButtonSegment(value: false, label: Text(tr('Trưởng'))),
            ],
            selected: {beat.minor},
            onSelectionChanged: (v) {
              beat.minor = v.first;
              _changed();
            },
          ),
          FilterChip(
            label: Text(tr('Hợp âm 7')),
            selected: beat.chord7,
            onSelected: (v) {
              beat.chord7 = v;
              _changed();
            },
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(tr('Vòng hợp âm (mỗi hợp âm 1 ô nhịp)'), style: tt.labelLarge),
      const SizedBox(height: 6),
      Row(
        children: [
          for (var slot = 0; slot < pat.progression.length; slot++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: PopupMenuButton<int>(
                  tooltip: tr('Đổi hợp âm ô {0}', [slot + 1]),
                  onSelected: (v) {
                    if (v < 0) {
                      pat.progression.removeAt(slot);
                    } else {
                      pat.progression[slot] = v;
                      _audition(BeatEngine.chordNote(beat.chordSound, beat.chordMidis(v), _barSec / 2));
                    }
                    _changed();
                  },
                  itemBuilder: (_) => [
                    for (var d = 0; d < 7; d++) PopupMenuItem(value: d, child: Text('${beat.chordRoman(d)}  ·  ${beat.chordName(d)}')),
                    if (pat.progression.length > 1) ...[const PopupMenuDivider(), PopupMenuItem(value: -1, child: Text(tr('Bỏ ô này')))],
                  ],
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: active == slot ? color : color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(s.radius < 10 ? 4 : 14),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          beat.chordName(pat.progression[slot]),
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: active == slot ? Colors.white : s.text),
                        ),
                        Text(
                          beat.chordRoman(pat.progression[slot]),
                          style: TextStyle(fontSize: 11, color: active == slot ? Colors.white : s.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (pat.progression.length < Pattern.maxChords)
            IconButton.outlined(
              tooltip: tr('Thêm hợp âm'),
              onPressed: () {
                pat.progression.add(pat.progression.last);
                _changed();
              },
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: _showSuggestions,
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
            label: Text(tr('Gợi ý vòng hợp âm')),
          ),
          OutlinedButton.icon(
            onPressed: () => _auditionProgression(List.of(pat.progression)),
            icon: const Icon(Icons.hearing_rounded, size: 18),
            label: Text(tr('Nghe vòng')),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _gridRow(
        label: Text(tr('Nhịp đánh'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        on: (i) => pat.chordHits[i] || held[i],
        strength: (i) => pat.chordHits[i] ? 1 : 0.3,
        onTap: (i) {
          pat.chordHits[i] = !pat.chordHits[i];
          _changed();
        },
        muted: beat.muted.contains(chordTrack),
        color: color,
        cs: cs,
        height: 26,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (name, rhythm) in chordRhythms)
            ActionChip(
              label: Text(name, style: const TextStyle(fontSize: 12)),
              onPressed: () {
                for (var i = 0; i < Pattern.steps; i++) {
                  pat.chordHits[i] = rhythm[i] == 'x';
                }
                _changed();
              },
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final c in ChordSound.values)
            ChoiceChip(
              label: Text(c.label),
              selected: beat.chordSound == c,
              onSelected: (_) {
                beat.chordSound = c;
                _changed();
              },
            ),
        ],
      ),
    ];
  }

  List<Widget> _bassSection(ColorScheme cs, TextTheme tt, StyleTokens s) {
    final isMuted = beat.muted.contains(bassTrack);
    final sustain = List.filled(Pattern.steps, -1);
    for (var i = 0; i < Pattern.steps; i++) {
      if (pat.bass[i] < 0) continue;
      for (var k = 1; k < BeatEngine.noteLength(pat.bass, i); k++) {
        sustain[i + k] = pat.bass[i];
      }
    }
    final firstChord = pat.chordAt(0);
    return [
      _sectionHeader(Icons.graphic_eq_rounded, 'Bassline', s.secondary, tt, track: bassTrack),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final b in BassSound.values)
            ChoiceChip(
              label: Text(b.label),
              selected: beat.bassSound == b,
              onSelected: (_) {
                beat.bassSound = b;
                _changed();
              },
            ),
        ],
      ),
      const SizedBox(height: 8),
      for (var row = Pattern.bassRows - 1; row >= 0; row--)
        _gridRow(
          label: Text(
            '${row == 0 || row == 7 ? tr('Gốc') : '${row + 1}'} · ${midiName(beat.bassMidi(row, chordDegree: firstChord))}',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: row % 7 == 0 ? FontWeight.w800 : FontWeight.w500,
              color: row % 7 == 0 ? s.secondary : cs.onSurfaceVariant,
            ),
          ),
          on: (i) => pat.bass[i] == row || sustain[i] == row,
          strength: (i) => pat.bass[i] == row ? 1 : 0.35,
          onTap: (i) => _setBass(i, row),
          muted: isMuted,
          color: s.secondary,
          cs: cs,
        ),
      const SizedBox(height: 4),
      Text(
        tr(
          'Bass đi theo hợp âm: hàng “Gốc” là nốt gốc của hợp âm đang chơi, các hàng khác tính theo bậc từ nốt gốc (tên nốt hiển thị theo hợp âm đầu {0}). Nốt tự ngân tới nốt kế tiếp.',
          [beat.chordName(firstChord)],
        ),
        style: tt.bodySmall?.copyWith(color: s.textMuted),
      ),
    ];
  }

  List<Widget> _melodySection(ColorScheme cs, TextTheme tt, StyleTokens s) {
    final color = s.levelColor(0);
    final isMuted = beat.muted.contains(melodyTrack);
    final sustain = List.filled(Pattern.steps, -1);
    for (var i = 0; i < Pattern.steps; i++) {
      if (pat.melody[i] < 0) continue;
      for (var k = 1; k < BeatEngine.noteLength(pat.melody, i, max: 8); k++) {
        sustain[i + k] = pat.melody[i];
      }
    }
    return [
      _sectionHeader(Icons.music_note_rounded, tr('Giai điệu'), color, tt, track: melodyTrack),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final l in LeadSound.values)
            ChoiceChip(
              label: Text(l.label),
              selected: beat.leadSound == l,
              onSelected: (_) {
                beat.leadSound = l;
                _changed();
              },
            ),
        ],
      ),
      const SizedBox(height: 8),
      for (var row = Pattern.melodyRows - 1; row >= 0; row--)
        _gridRow(
          label: Text(
            midiName(beat.melodyMidi(row)),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: row % 7 == 0 ? FontWeight.w800 : FontWeight.w500,
              color: row % 7 == 0 ? color : cs.onSurfaceVariant,
            ),
          ),
          on: (i) => pat.melody[i] == row || sustain[i] == row,
          strength: (i) => pat.melody[i] == row ? 1 : 0.35,
          onTap: (i) => _setMelody(i, row),
          muted: isMuted,
          color: color,
          cs: cs,
          height: 18,
        ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: () {
              final m = BeatEngine.suggestMelody(beat, pat, _rnd);
              pat.melody.setAll(0, m);
              _changed();
            },
            icon: const Icon(Icons.casino_outlined, size: 18),
            label: Text(tr('Gợi ý giai điệu')),
          ),
          OutlinedButton.icon(
            onPressed: () {
              pat.melody.fillRange(0, Pattern.steps, -1);
              _changed();
            },
            icon: const Icon(Icons.clear, size: 18),
            label: Text(tr('Xóa giai điệu')),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        tr(
          'Các hàng là nốt trong âm giai {0} {1} (đậm = chủ âm) nên luôn “đúng giọng”. Giai điệu 1 ô nhịp lặp lại trên mọi hợp âm — kiểu riff/motif rất phổ biến.',
          [noteNames[beat.keyRoot], beat.minor ? tr('thứ') : tr('trưởng')],
        ),
        style: tt.bodySmall?.copyWith(color: s.textMuted),
      ),
    ];
  }

  Widget _mixer(TextTheme tt) {
    final s = context.style;
    final channels = [
      for (final d in tracks) (trackKey(d), d.label),
      (bassTrack, 'Bass'),
      (chordTrack, tr('Hợp âm')),
      (melodyTrack, tr('Giai điệu')),
    ];
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(Icons.tune_rounded, color: s.primary),
          title: const Text('Mixer', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(tr('Âm lượng từng kênh'), style: tt.bodySmall?.copyWith(color: s.textMuted)),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            for (final (key, label) in channels)
              Row(
                children: [
                  SizedBox(width: 70, child: Text(label, style: const TextStyle(fontSize: 13))),
                  Expanded(
                    child: Slider(
                      value: beat.vol(key),
                      onChanged: (v) {
                        beat.volume[key] = v;
                        _changed();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${gainToDb(beat.vol(key) / 0.8).clamp(-60, 12).toStringAsFixed(0)} dB',
                      textAlign: TextAlign.right,
                      style: tt.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
