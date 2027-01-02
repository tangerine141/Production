import 'package:flutter/services.dart';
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
  // Một phần dữ liệu đọc lỗi cũng không được làm app kẹt ở màn hình trắng.
  for (final load in [
    ProgressService.instance.load,
    StyleController.instance.load,
    LangController.instance.load,
    applyPreviewLang,
    ReminderService.instance.load,
  ]) {
    try {
      await load();
    } catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
    }
  }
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
          // Cho cả những màn không có thanh tiêu đề.
          builder: (context, child) =>
              AnnotatedRegion<SystemUiOverlayStyle>(value: systemBarsFor(Theme.of(context).brightness), child: child!),
          home: XpToast(child: previewHome() ?? const HomeShell()),
        ),
      ),
    );
  }
}
