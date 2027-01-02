import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'en_ui.dart';

enum AppLang {
  vi('Tiếng Việt', 'VI'),
  en('English', 'EN');

  final String label;
  final String short;
  const AppLang(this.label, this.short);
}

/// Ngôn ngữ hiển thị của app, lưu lại giữa các lần mở. Mặc định là tiếng Việt.
class LangController extends ChangeNotifier {
  LangController._();
  static final instance = LangController._();
  static const _key = 'app_lang';

  AppLang _lang = AppLang.vi;
  AppLang get lang => _lang;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = AppLang.values.asNameMap()[prefs.getString(_key)] ?? AppLang.vi;
    notifyListeners();
  }

  Future<void> set(AppLang value) async {
    if (value == _lang) return;
    _lang = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value.name);
  }
}

bool get isEn => LangController.instance.lang == AppLang.en;

final _slot = RegExp(r'\{(\d+)\}');
final _counted = RegExp(r'\{(\d+)\} (day|bar|section|question|semitone|pattern|step|point|lesson|genre|second)s\b');

/// Câu giao diện theo ngôn ngữ đang chọn. [vi] là câu tiếng Việt gốc (cũng là khóa tra bản dịch);
/// `{0}`, `{1}`… được thay bằng [args].
String tr(String vi, [List<Object?> args = const []]) {
  var text = isEn ? (enUi[vi] ?? vi) : vi;
  if (args.isEmpty) return text;
  // Tiếng Anh: đếm 1 thì dùng số ít (“1 bar”, không phải “1 bars”).
  if (isEn) text = text.replaceAllMapped(_counted, (m) => '${args[int.parse(m[1]!)]}' == '1' ? '{${m[1]}} ${m[2]}' : m[0]!);
  return text.replaceAllMapped(_slot, (m) => '${args[int.parse(m[1]!)]}');
}
