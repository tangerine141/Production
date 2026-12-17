import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/course_data.dart';
import 'data/genres/genres.dart';
import 'screens/genre_screens.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/level_screen.dart';
import 'screens/style_picker_screen.dart';
import 'tools/tool_registry.dart';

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
  if (q == 'lesson') return LessonScreen(level: allLevels[1], lesson: allLevels[1].lessons[0]);
  if (q == 'practice') return LessonScreen(level: allLevels[1], lesson: allLevels[1].lessons[0], initialTab: 1);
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
