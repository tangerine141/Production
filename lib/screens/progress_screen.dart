import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../services/progress_service.dart';
import '../services/reminder_service.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import 'lesson_screen.dart';
import 'level_screen.dart';
import 'style_picker_screen.dart';
import '../l10n/lang.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final s = context.style;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final p = ProgressService.instance;
          final lessons = allLessons().toList();
          final theory = lessons.where((e) => p.theoryDone(e.$2.id)).length;
          final practiceTotal = lessons.fold<int>(0, (a, e) => a + e.$2.practice.length);
          final practice = lessons.fold<int>(0, (a, e) => a + p.practiceCount(e.$2.id));
          final quizPassed = lessons.where((e) => (p.quizBest(e.$2.id) ?? 0) >= 70).length;
          return MaxWidth(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                Text(tr('Tiến độ của bạn'), style: tt.headlineSmall),
                const SizedBox(height: 16),
                _XpPanel(p: p),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat(context, Icons.menu_book_rounded, s.primary, '$theory/${lessons.length}', tr('Lý thuyết')),
                    const SizedBox(width: 10),
                    _stat(context, Icons.build_rounded, s.secondary, '$practice/$practiceTotal', tr('Bài tập')),
                    const SizedBox(width: 10),
                    _stat(context, Icons.emoji_events_rounded, s.tertiary, '$quizPassed/${lessons.length}', tr('Quiz đạt')),
                  ],
                ),
                for (var li = 0; li < allLevels.length; li++) ...[
                  SectionTitle(
                    tr('Cấp {0} · {1}', [li + 1, allLevels[li].title]),
                    trailing: Text(
                      '${(levelProgress(allLevels[li]) * 100).round()}%',
                      style: TextStyle(color: s.levelColor(li), fontWeight: FontWeight.w800),
                    ),
                  ),
                  StyledCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final les in allLevels[li].lessons)
                          ListTile(
                            dense: true,
                            title: Text(les.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: StyledProgressBar(
                                value: p.lessonProgress(les.id, les.practice.length),
                                color: s.levelColor(li),
                                height: 5,
                              ),
                            ),
                            trailing: Text(p.quizBest(les.id) == null ? '–' : '${p.quizBest(les.id)}%'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LessonScreen(level: allLevels[li], lesson: les),
                              ),
                            ),
                          ),
                        if (p.quizBest('exam_${allLevels[li].id}') != null)
                          ListTile(
                            dense: true,
                            leading: Icon(Icons.workspace_premium_rounded, color: s.levelColor(li)),
                            title: Text(tr('Thi tổng kết: {0}%', [p.quizBest('exam_${allLevels[li].id}')])),
                          ),
                      ],
                    ),
                  ),
                ],
                SectionTitle(tr('Kỷ lục Luyện tai EQ')),
                StyledCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final (i, n) in [(0, tr('Dễ')), (1, tr('Thường')), (2, tr('Khó'))])
                        Column(
                          children: [
                            Text('${p.toolBest('eq_trainer_$i')}%', style: tt.titleLarge),
                            Text(n, style: tt.bodySmall?.copyWith(color: s.textMuted)),
                          ],
                        ),
                    ],
                  ),
                ),
                SectionTitle(tr('Cài đặt')),
                StyledCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _GoalSetting(p: p),
                      const Divider(height: 1),
                      const _ReminderSetting(),
                      const Divider(height: 1),
                      const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 12), child: ThemeModeSelector()),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: Text(tr('Giao diện')),
                        subtitle: Text(s.name),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StylePickerScreen())),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.restart_alt_rounded, color: Theme.of(context).colorScheme.error),
                        title: Text(tr('Đặt lại tiến độ'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        onTap: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: Text(tr('Xóa toàn bộ tiến độ?')),
                              content: Text(tr('Thao tác này không thể hoàn tác.')),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Hủy'))),
                                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Xóa'))),
                              ],
                            ),
                          );
                          if (ok == true) await p.reset();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext context, IconData icon, Color c, String value, String label) {
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: StyledCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon, c, size: 32),
            const SizedBox(height: 10),
            Text(value, style: tt.titleLarge?.copyWith(fontSize: 18)),
            Text(context.style.label(label), style: tt.bodySmall?.copyWith(color: context.style.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// XP tổng, chuỗi, kỷ lục và biểu đồ XP 14 ngày.
class _XpPanel extends StatelessWidget {
  final ProgressService p;
  const _XpPanel({required this.p});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final days = p.lastDays(14);
    final maxXp = days.fold<int>(p.dailyGoal, (a, e) => e.$2 > a ? e.$2 : a);
    Widget fig(String v, String label, IconData icon, Color c) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: c, size: 22),
          const SizedBox(height: 4),
          Text(v, style: tt.titleLarge?.copyWith(fontSize: 18)),
          Text(label, style: tt.labelSmall?.copyWith(color: s.textMuted)),
        ],
      ),
    );
    return StyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(p.rank.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.rank.title, style: tt.titleLarge),
                    Text(
                      p.nextRank == null
                          ? tr('Danh hiệu cao nhất!')
                          : tr('Còn {0} XP để lên {1}', [p.nextRank!.minXp - p.totalXp, p.nextRank!.title]),
                      style: tt.bodySmall?.copyWith(color: s.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StyledProgressBar(value: p.rankProgress, color: s.secondary),
          const SizedBox(height: 14),
          Row(
            children: [
              fig('${p.totalXp}', tr('Tổng XP'), Icons.bolt_rounded, s.primary),
              fig('${p.streak}', tr('Chuỗi hiện tại'), Icons.local_fire_department_rounded, s.tertiary),
              fig('${p.bestStreak}', tr('Kỷ lục chuỗi'), Icons.military_tech_rounded, s.secondary),
            ],
          ),
          const SizedBox(height: 16),
          Text(tr('XP 14 ngày qua'), style: tt.labelLarge),
          const SizedBox(height: 8),
          SizedBox(
            height: 92,
            child: Stack(
              children: [
                // Vạch mục tiêu ngày.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16 + 70 * p.dailyGoal / maxXp,
                  child: Container(height: 1, color: s.primary.withValues(alpha: 0.35)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (d, xp) in days)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: xp == 0 ? 3 : 70 * xp / maxXp,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                gradient: xp >= p.dailyGoal ? s.hero : null,
                                color: xp >= p.dailyGoal ? null : s.primary.withValues(alpha: xp == 0 ? 0.12 : 0.35),
                                borderRadius: BorderRadius.circular(s.radius < 10 ? 1 : 4),
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 12,
                              child: Text('${d.day}', style: TextStyle(fontSize: 9, color: s.textMuted)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalSetting extends StatelessWidget {
  final ProgressService p;
  const _GoalSetting({required this.p});

  @override
  Widget build(BuildContext context) {
    const goals = [(20, 'Nhẹ'), (30, 'Vừa'), (50, 'Chăm'), (100, 'Cày')];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_outlined),
              SizedBox(width: 16),
              Expanded(
                child: Text(tr('Mục tiêu mỗi ngày'), style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final (xp, name) in goals)
                  ButtonSegment(
                    value: xp,
                    label: Text('${tr(name)}\n$xp XP', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                  ),
              ],
              selected: {p.dailyGoal},
              onSelectionChanged: (v) => p.setDailyGoal(v.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderSetting extends StatelessWidget {
  const _ReminderSetting();

  @override
  Widget build(BuildContext context) {
    final r = ReminderService.instance;
    return ListenableBuilder(
      listenable: r,
      builder: (context, _) {
        final time = '${r.hour.toString().padLeft(2, '0')}:${r.minute.toString().padLeft(2, '0')}';
        if (!ReminderService.supported) {
          return ListTile(
            leading: Icon(Icons.notifications_off_outlined),
            title: Text(tr('Nhắc học hằng ngày')),
            subtitle: Text(tr('Có trên ứng dụng Android/iOS')),
          );
        }
        return Column(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(tr('Nhắc học hằng ngày')),
              subtitle: Text(r.enabled ? tr('Lúc {0} · bỏ qua nếu hôm nay đã học', [time]) : tr('Tắt')),
              value: r.enabled,
              onChanged: (v) async {
                final ok = await r.setEnabled(v);
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(tr('Chưa được cấp quyền thông báo. Hãy bật trong Cài đặt của máy.'))));
                }
              },
            ),
            if (r.enabled)
              ListTile(
                leading: const SizedBox(width: 24),
                title: Text(tr('Giờ nhắc')),
                trailing: Text(time, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
                    helpText: tr('Chọn giờ nhắc học'),
                  );
                  if (t != null) await r.setTime(t.hour, t.minute);
                },
              ),
          ],
        );
      },
    );
  }
}
