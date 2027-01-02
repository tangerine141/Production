import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/course_data.dart';
import 'data/genres/genres.dart';
import 'l10n/lang.dart';
import 'screens/genre_screens.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/level_screen.dart';
import 'screens/style_picker_screen.dart';
import 'tools/tool_registry.dart';
import 'widgets/figure_samples.dart';
import 'widgets/figures.dart';
import 'widgets/styled.dart';

/// Chỉ dùng trên web để chụp ảnh xem trước: `?lang=en`.
Future<void> applyPreviewLang() async {
  if (!kIsWeb) return;
  final lang = AppLang.values.asNameMap()[Uri.base.queryParameters['lang']];
  if (lang != null) await LangController.instance.set(lang);
}

/// Chỉ dùng trên web để chụp ảnh xem trước: `?screen=level|lesson|tool:ID|tools|picker`
Widget? previewHome() {
  if (!kIsWeb) return null;
  final q = Uri.base.queryParameters['screen'];
  if (q == null) return null;
  if (q == 'tools') return const HomeShell(initialTab: 1);
  if (q == 'glossary') return const HomeShell(initialTab: 2);
  if (q == 'progress') return const HomeShell(initialTab: 3);
  if (q == 'picker') return const StylePickerScreen();
  if (q == 'level') return LevelScreen(level: allLevels[1]);
  if (q.startsWith('level:')) return LevelScreen(level: allLevels[int.parse(q.substring(6))]);
  if (q == 'lesson') return LessonScreen(level: allLevels[1], lesson: allLevels[1].lessons[0]);
  if (q == 'practice') return LessonScreen(level: allLevels[1], lesson: allLevels[1].lessons[0], initialTab: 1);
  if (q == 'figs') {
    return AppScaffold(
      appBar: AppBar(title: const Text('Hình minh hoạ')),
      body: ListView(padding: const EdgeInsets.all(16), children: [for (final f in figureSamples) FigureView(f.figure, f.caption)]),
    );
  }
  if (q.startsWith('lesson:')) {
    final hit = allLessons().where((e) => e.$2.id == q.substring(7)).firstOrNull;
    if (hit != null) return LessonScreen(level: hit.$1, lesson: hit.$2);
  }
  if (q == 'genres') return const GenreLibraryScreen();
  if (q.startsWith('genre:')) {
    final g = genreById(q.substring(6));
    if (g != null) return GenreGuideScreen(guide: g);
  }
  if (q.startsWith('tool:')) {
    final t = toolById(q.substring(5));
    if (t != null) return ToolScreen(tool: t);
  }
  return null;
}
