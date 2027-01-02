import 'package:material_ui/material_ui.dart';

import 'l10n/lang.dart';
import 'preview.dart';
import 'screens/home_screen.dart';
import 'services/progress_service.dart';
import 'services/reminder_service.dart';
import 'widgets/lang_switch.dart';
import 'widgets/xp_toast.dart';
import 'theme/app_style.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService.instance.load();
  await StyleController.instance.load();
  await LangController.instance.load();
  await applyPreviewLang();
  await ReminderService.instance.load();
  runApp(const ProductionAcademyApp());
}

class ProductionAcademyApp extends StatelessWidget {
  const ProductionAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LangRebuild(
      child: ListenableBuilder(
        listenable: StyleController.instance,
        builder: (context, _) => MaterialApp(
          title: 'Production Academy',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: XpToast.messengerKey,
          theme: buildTheme(StyleController.instance.tokens),
          darkTheme: buildTheme(StyleController.instance.darkTokens),
          themeMode: StyleController.instance.effectiveMode,
          home: XpToast(child: previewHome() ?? const HomeShell()),
        ),
      ),
    );
  }
}
