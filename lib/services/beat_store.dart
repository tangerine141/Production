import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/beat.dart';

/// Lưu các beat của người dùng và bản nháp đang làm dở.
class BeatStore extends ChangeNotifier {
  BeatStore._();
  static final BeatStore instance = BeatStore._();

  static const _key = 'beats_v1';
  static const _draftKey = 'beat_draft_v1';

  List<Beat> _beats = [];
  List<Beat> get beats => List.unmodifiable(_beats);

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  Future<void> load() async {
    final p = await _p;
    final raw = p.getString(_key);
    _beats = [];
    var damaged = false;
    if (raw != null) {
      try {
        for (final e in jsonDecode(raw) as List) {
          try {
            _beats.add(Beat.fromJson(e as Map<String, dynamic>));
          } catch (_) {
            damaged = true;
          }
        }
      } catch (_) {
        damaged = true;
      }
    }
    // Giữ lại bản gốc, để lần lưu sau không xoá mất phần chưa đọc được.
    if (damaged) await p.setString('${_key}_damaged', raw!);
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = await _p;
    await p.setString(_key, jsonEncode(_beats.map((b) => b.toJson()).toList()));
    notifyListeners();
  }

  bool exists(String name) => _beats.any((b) => b.name.toLowerCase() == name.trim().toLowerCase());

  /// Lưu (ghi đè nếu trùng tên). Beat mới nhất đứng đầu danh sách.
  Future<void> save(Beat beat) async {
    final b = beat.copy()
      ..name = beat.name.trim()
      ..savedAt = DateTime.now();
    _beats.removeWhere((e) => e.name.toLowerCase() == b.name.toLowerCase());
    _beats.insert(0, b);
    await _persist();
  }

  Future<void> delete(String name) async {
    _beats.removeWhere((e) => e.name == name);
    await _persist();
  }

  Future<void> saveDraft(Beat beat) async {
    final p = await _p;
    await p.setString(_draftKey, jsonEncode(beat.toJson()));
  }

  Future<Beat?> loadDraft() async {
    final p = await _p;
    final raw = p.getString(_draftKey);
    if (raw == null) return null;
    try {
      return Beat.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
