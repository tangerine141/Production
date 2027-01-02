import 'package:material_ui/material_ui.dart';

import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../l10n/lang.dart';

/// Hiện thông báo nhỏ “+20 XP” mỗi khi người học nhận XP,
/// và chúc mừng khi đạt mục tiêu ngày.
class XpToast extends StatefulWidget {
  final Widget child;
  const XpToast({super.key, required this.child});

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  State<XpToast> createState() => _XpToastState();
}

class _XpToastState extends State<XpToast> {
  @override
  void initState() {
    super.initState();
    ProgressService.instance.onXp.add(_show);
  }

  @override
  void dispose() {
    ProgressService.instance.onXp.remove(_show);
    super.dispose();
  }

  void _show(int amount) {
    final m = XpToast.messengerKey.currentState;
    if (m == null || !mounted) return;
    final p = ProgressService.instance;
    final s = context.style;
    final justMetGoal = p.goalMetToday && p.todayXp - amount < p.dailyGoal;
    final text = justMetGoal
        ? tr('🎉 Đạt mục tiêu ngày! Chuỗi {0} ngày 🔥', [p.streak])
        : tr('+{0} XP  ·  Hôm nay {1}/{2}', [amount, p.todayXp, p.dailyGoal]);
    m
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 92),
          duration: Duration(milliseconds: justMetGoal ? 2600 : 1400),
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          content: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: s.hero,
                borderRadius: BorderRadius.circular(100),
                boxShadow: [BoxShadow(color: s.primary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(justMetGoal ? Icons.celebration_rounded : Icons.bolt_rounded, color: s.onHero, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(color: s.onHero, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
