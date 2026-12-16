import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/progress_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService.instance.load();
  runApp(const ProductionAcademyApp());
}

class ProductionAcademyApp extends StatelessWidget {
  const ProductionAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF7C4DFF),
      brightness: Brightness.dark,
      surface: const Color(0xFF121218),
    );
    return MaterialApp(
      title: 'Production Academy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0E0E13),
        cardTheme: CardThemeData(
          color: scheme.surfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(centerTitle: false, backgroundColor: Color(0xFF0E0E13)),
      ),
      home: const HomeShell(),
    );
  }
}
