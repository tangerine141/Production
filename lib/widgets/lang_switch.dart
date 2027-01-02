import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../services/reminder_service.dart';
import '../theme/app_style.dart';

/// Khi đổi ngôn ngữ: vẽ lại toàn bộ cây widget (kể cả các widget `const`) mà vẫn giữ nguyên
/// màn hình đang mở và trạng thái của nó.
class LangRebuild extends StatefulWidget {
  final Widget child;
  const LangRebuild({super.key, required this.child});

  @override
  State<LangRebuild> createState() => _LangRebuildState();
}

class _LangRebuildState extends State<LangRebuild> {
  @override
  void initState() {
    super.initState();
    LangController.instance.addListener(_changed);
  }

  @override
  void dispose() {
    LangController.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
    // Lời nhắc đã lên lịch mang câu chữ cũ, cần đặt lại.
    ReminderService.instance.reschedule();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Nút đổi nhanh VI ↔ EN trên đầu trang chủ.
class LangButton extends StatelessWidget {
  const LangButton({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = LangController.instance.lang;
    final other = lang == AppLang.vi ? AppLang.en : AppLang.vi;
    return IconButton.filledTonal(
      key: const Key('lang-button'),
      tooltip: lang == AppLang.vi ? 'Switch to English' : 'Chuyển sang tiếng Việt',
      onPressed: () => LangController.instance.set(other),
      // Hiện ngôn ngữ đang dùng.
      icon: Text(lang.short, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
    );
  }
}

/// Chọn ngôn ngữ trong màn Giao diện.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LangController.instance,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.translate_rounded, color: context.style.primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Ngôn ngữ · Language', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AppLang>(
              showSelectedIcon: false,
              segments: [for (final l in AppLang.values) ButtonSegment(value: l, label: Text(l.label))],
              selected: {LangController.instance.lang},
              onSelectionChanged: (v) => LangController.instance.set(v.first),
            ),
          ),
        ],
      ),
    );
  }
}
