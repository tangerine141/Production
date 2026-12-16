import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lưu tiến độ học: bài đã đọc, bài thực hành đã làm, điểm quiz.
class ProgressService extends ChangeNotifier {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  SharedPreferences? _prefs;
  final Set<String> _theoryDone = {};
  final Set<String> _practiceDone = {};
  final Map<String, int> _quizBest = {};
  final Map<String, int> _toolScores = {};

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _theoryDone.addAll(_prefs!.getStringList('theory') ?? []);
    _practiceDone.addAll(_prefs!.getStringList('practice') ?? []);
    for (final e in _prefs!.getStringList('quiz') ?? <String>[]) {
      final i = e.lastIndexOf('=');
      if (i > 0) _quizBest[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    for (final e in _prefs!.getStringList('tools') ?? <String>[]) {
      final i = e.lastIndexOf('=');
      if (i > 0) _toolScores[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    notifyListeners();
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setStringList('theory', _theoryDone.toList());
    p.setStringList('practice', _practiceDone.toList());
    p.setStringList('quiz', _quizBest.entries.map((e) => '${e.key}=${e.value}').toList());
    p.setStringList('tools', _toolScores.entries.map((e) => '${e.key}=${e.value}').toList());
  }

  bool theoryDone(String lessonId) => _theoryDone.contains(lessonId);
  void setTheoryDone(String lessonId, bool v) {
    v ? _theoryDone.add(lessonId) : _theoryDone.remove(lessonId);
    _save();
    notifyListeners();
  }

  bool practiceDone(String lessonId, int i) => _practiceDone.contains('$lessonId#$i');
  void setPracticeDone(String lessonId, int i, bool v) {
    v ? _practiceDone.add('$lessonId#$i') : _practiceDone.remove('$lessonId#$i');
    _save();
    notifyListeners();
  }

  int practiceCount(String lessonId) =>
      _practiceDone.where((e) => e.startsWith('$lessonId#')).length;

  /// Điểm cao nhất (phần trăm) hoặc null nếu chưa làm.
  int? quizBest(String lessonId) => _quizBest[lessonId];
  void recordQuiz(String lessonId, int percent) {
    if ((_quizBest[lessonId] ?? -1) < percent) {
      _quizBest[lessonId] = percent;
      _save();
      notifyListeners();
    }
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

  bool lessonCompleted(String lessonId, int practiceTotal) =>
      lessonProgress(lessonId, practiceTotal) >= 0.999;

  Future<void> reset() async {
    _theoryDone.clear();
    _practiceDone.clear();
    _quizBest.clear();
    _toolScores.clear();
    _save();
    notifyListeners();
  }
}
