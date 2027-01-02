import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/lang.dart';

/// Danh hiệu theo tổng XP.
class Rank {
  final int minXp;
  final String _title;
  String get title => tr(_title);
  final String emoji;
  const Rank(this.minXp, this._title, this.emoji);
}

const ranks = [
  Rank(0, 'Người mới', '🎧'),
  Rank(100, 'Beatmaker tập sự', '🥁'),
  Rank(300, 'Beatmaker', '🎛️'),
  Rank(700, 'Producer', '🎹'),
  Rank(1500, 'Mix Engineer', '🎚️'),
  Rank(3000, 'Mastering Pro', '💿'),
  Rank(5000, 'Huyền thoại phòng thu', '🏆'),
];

/// Mức XP cho từng hoạt động.
abstract final class Xp {
  static const theory = 20;
  static const practice = 15;
  static const quizPass = 30;
  static const examPass = 100;
  static const toolDaily = 5;
  static const earCorrect = 3;
  static const beatSaved = 10;
  static const genreGuide = 15;
}

/// Lưu tiến độ học: bài đã đọc, bài thực hành đã làm, điểm quiz,
/// và hệ thống động lực: XP, chuỗi ngày học (streak), mục tiêu ngày.
class ProgressService extends ChangeNotifier {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  /// Đồng hồ (thay được trong kiểm thử).
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  SharedPreferences? _prefs;
  final Set<String> _theoryDone = {};
  final Set<String> _practiceDone = {};
  final Map<String, int> _quizBest = {};
  final Map<String, int> _toolScores = {};

  // ---- Động lực ----
  int _totalXp = 0;
  final Map<String, int> _dailyXp = {}; // 'yyyy-mm-dd' -> XP trong ngày
  final Set<String> _awarded = {}; // các phần thưởng một lần (tránh “cày” lại)
  int _bestStreak = 0;
  int _dailyGoal = 30;

  /// Lắng nghe khi có XP mới (dùng để dời lịch nhắc học).
  final List<void Function(int amount)> onXp = [];

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    _theoryDone
      ..clear()
      ..addAll(p.getStringList('theory') ?? []);
    _practiceDone
      ..clear()
      ..addAll(p.getStringList('practice') ?? []);
    _quizBest.clear();
    _toolScores.clear();
    for (final e in p.getStringList('quiz') ?? <String>[]) {
      final i = e.lastIndexOf('=');
      if (i > 0) _quizBest[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    for (final e in p.getStringList('tools') ?? <String>[]) {
      final i = e.lastIndexOf('=');
      if (i > 0) _toolScores[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    _totalXp = p.getInt('xp_total') ?? 0;
    _bestStreak = p.getInt('streak_best') ?? 0;
    _dailyGoal = p.getInt('daily_goal') ?? 30;
    _dailyXp.clear();
    final raw = p.getString('xp_daily');
    if (raw != null) {
      try {
        (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) => _dailyXp[k] = v as int);
      } catch (e) {
        debugPrint('Bad xp history: $e'); // bỏ lịch sử XP hỏng, giữ phần còn lại
      }
    }
    _awarded
      ..clear()
      ..addAll(p.getStringList('xp_awarded') ?? []);
    notifyListeners();
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setStringList('theory', _theoryDone.toList());
    p.setStringList('practice', _practiceDone.toList());
    p.setStringList('quiz', _quizBest.entries.map((e) => '${e.key}=${e.value}').toList());
    p.setStringList('tools', _toolScores.entries.map((e) => '${e.key}=${e.value}').toList());
    p.setInt('xp_total', _totalXp);
    p.setInt('streak_best', _bestStreak);
    p.setInt('daily_goal', _dailyGoal);
    p.setString('xp_daily', jsonEncode(_dailyXp));
    p.setStringList('xp_awarded', _awarded.toList());
  }

  // ==================================================================
  // XP & streak
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime get _today {
    final n = clock();
    return DateTime(n.year, n.month, n.day);
  }

  int get totalXp => _totalXp;
  int get dailyGoal => _dailyGoal;
  int get todayXp => _dailyXp[dayKey(_today)] ?? 0;
  bool get goalMetToday => todayXp >= _dailyGoal;
  bool get studiedToday => todayXp > 0;

  int xpOn(DateTime day) => _dailyXp[dayKey(day)] ?? 0;

  /// XP 7 ngày gần nhất, phần tử cuối là hôm nay.
  List<(DateTime, int)> lastDays([int n = 7]) => [
    for (var i = n - 1; i >= 0; i--)
      (() {
        final d = DateTime(_today.year, _today.month, _today.day - i);
        return (d, xpOn(d));
      })(),
  ];

  /// Số ngày học liên tiếp. Nếu hôm nay chưa học, chuỗi vẫn được tính tới hôm qua
  /// (người học còn cả ngày hôm nay để giữ chuỗi).
  int get streak {
    var d = _today;
    if (xpOn(d) == 0) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (xpOn(d) > 0) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  int get bestStreak => _bestStreak < streak ? streak : _bestStreak;

  /// Chuỗi đang có nguy cơ mất: hôm qua có học nhưng hôm nay chưa.
  bool get streakAtRisk => !studiedToday && streak > 0;

  Rank get rank => ranks.lastWhere((r) => _totalXp >= r.minXp);
  Rank? get nextRank => ranks.where((r) => r.minXp > _totalXp).firstOrNull;

  /// Tiến độ tới danh hiệu kế tiếp (0..1).
  double get rankProgress {
    final n = nextRank;
    if (n == null) return 1;
    final c = rank;
    return (_totalXp - c.minXp) / (n.minXp - c.minXp);
  }

  void setDailyGoal(int xp) {
    _dailyGoal = xp;
    _save();
    notifyListeners();
  }

  /// Cộng XP. Nếu [onceKey] khác null, phần thưởng chỉ được nhận một lần.
  /// Trả về số XP thực nhận.
  int addXp(int amount, {String? onceKey}) {
    if (amount <= 0) return 0;
    if (onceKey != null && !_awarded.add(onceKey)) return 0;
    _totalXp += amount;
    final k = dayKey(_today);
    _dailyXp[k] = (_dailyXp[k] ?? 0) + amount;
    // Chỉ giữ 120 ngày gần nhất.
    if (_dailyXp.length > 120) {
      final keys = _dailyXp.keys.toList()..sort();
      for (final old in keys.take(_dailyXp.length - 120)) {
        _dailyXp.remove(old);
      }
    }
    if (streak > _bestStreak) _bestStreak = streak;
    _save();
    notifyListeners();
    for (final f in List.of(onXp)) {
      f(amount);
    }
    return amount;
  }

  /// Đã nhận phần thưởng một lần [key] chưa.
  bool awarded(String key) => _awarded.contains(key);

  /// Thưởng có giới hạn số lần mỗi ngày (vd: luyện tai đúng tối đa 10 lần/ngày).
  int addCapped(String tag, int amount, int maxPerDay) {
    final d = dayKey(_today);
    for (var i = 0; i < maxPerDay; i++) {
      final k = '$tag:$d:$i';
      if (!_awarded.contains(k)) return addXp(amount, onceKey: k);
    }
    return 0;
  }

  /// Mở một công cụ: +5 XP, mỗi công cụ một lần mỗi ngày.
  void recordToolOpened(String toolId) => addXp(Xp.toolDaily, onceKey: 'tool:$toolId:${dayKey(_today)}');

  // ==================================================================
  bool theoryDone(String lessonId) => _theoryDone.contains(lessonId);
  void setTheoryDone(String lessonId, bool v) {
    v ? _theoryDone.add(lessonId) : _theoryDone.remove(lessonId);
    _save();
    notifyListeners();
    if (v) addXp(Xp.theory, onceKey: 'theory:$lessonId');
  }

  bool practiceDone(String lessonId, int i) => _practiceDone.contains('$lessonId#$i');
  void setPracticeDone(String lessonId, int i, bool v) {
    v ? _practiceDone.add('$lessonId#$i') : _practiceDone.remove('$lessonId#$i');
    _save();
    notifyListeners();
    if (v) addXp(Xp.practice, onceKey: 'practice:$lessonId#$i');
  }

  int practiceCount(String lessonId) => _practiceDone.where((e) => e.startsWith('$lessonId#')).length;

  /// Điểm cao nhất (phần trăm) hoặc null nếu chưa làm.
  int? quizBest(String lessonId) => _quizBest[lessonId];
  void recordQuiz(String lessonId, int percent) {
    if ((_quizBest[lessonId] ?? -1) < percent) {
      _quizBest[lessonId] = percent;
      _save();
      notifyListeners();
    }
    // Làm bài kiểm tra luôn được ghi nhận là “đã học hôm nay”, đạt thì có thưởng lớn.
    final exam = lessonId.startsWith('exam_');
    if (percent >= 70) {
      addXp(exam ? Xp.examPass : Xp.quizPass, onceKey: 'quiz:$lessonId');
    }
    addXp(2, onceKey: 'quiztry:$lessonId:${dayKey(_today)}');
  }

  int toolBest(String id) => _toolScores[id] ?? 0;
  void recordTool(String id, int score) {
    if ((_toolScores[id] ?? 0) < score) {
      _toolScores[id] = score;
      _save();
      notifyListeners();
    }
  }

  /// Tiến độ bài học 0..1: lý thuyết 40%, thực hành 30%, quiz đạt (>=70%) 30%.
  double lessonProgress(String lessonId, int practiceTotal) {
    var p = theoryDone(lessonId) ? 0.4 : 0.0;
    if (practiceTotal > 0) p += 0.3 * practiceCount(lessonId).clamp(0, practiceTotal) / practiceTotal;
    final q = quizBest(lessonId);
    if (q != null) p += q >= 70 ? 0.3 : 0.15 * q / 70;
    return p.clamp(0, 1);
  }

  bool lessonCompleted(String lessonId, int practiceTotal) => lessonProgress(lessonId, practiceTotal) >= 0.999;

  Future<void> reset() async {
    _theoryDone.clear();
    _practiceDone.clear();
    _quizBest.clear();
    _toolScores.clear();
    _totalXp = 0;
    _dailyXp.clear();
    _awarded.clear();
    _bestStreak = 0;
    _save();
    notifyListeners();
  }
}
