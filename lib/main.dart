import 'package:material_ui/material_ui.dart';

import 'preview.dart';
import 'screens/home_screen.dart';
import 'services/progress_service.dart';
import 'theme/app_style.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService.instance.load();
  await StyleController.instance.load();
  runApp(const ProductionAcademyApp());
}

class ProductionAcademyApp extends StatelessWidget {
  const ProductionAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StyleController.instance,
      builder: (context, _) => MaterialApp(
        title: 'Production Academy',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(StyleController.instance.tokens),
        home: previewHome() ?? const HomeShell(),
      ),
    );
  }
}
