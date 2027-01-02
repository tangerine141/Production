import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'progress_service.dart';
import '../l10n/lang.dart';

/// Nhắc học mỗi ngày bằng thông báo cục bộ (Android/iOS).
///
/// Thay vì một lịch lặp cố định, app đặt sẵn các thông báo một lần cho 7 ngày tới
/// và đặt lại mỗi khi mở app hoặc nhận XP. Nhờ vậy, nếu hôm nay bạn đã học thì
/// thông báo của hôm nay bị hủy — chỉ nhắc khi thật sự cần.
class ReminderService extends ChangeNotifier {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const _baseId = 100;
  static const _days = 7;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _enabled = false;
  int _hour = 20;
  int _minute = 0;

  /// Đồng hồ (thay được trong kiểm thử).
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  /// Các thời điểm đã đặt lịch gần nhất (để hiển thị & kiểm thử).
  List<DateTime> scheduled = const [];

  bool get enabled => _enabled;
  int get hour => _hour;
  int get minute => _minute;

  /// Thông báo chỉ hoạt động trên điện thoại.
  static bool get supported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _enabled = p.getBool('reminder_on') ?? false;
    _hour = p.getInt('reminder_h') ?? 20;
    _minute = p.getInt('reminder_m') ?? 0;
    ProgressService.instance.onXp.add(_onXp);
    await reschedule();
  }

  bool _todayHadXp = false;
  void _onXp(int _) {
    // Chỉ cần đặt lại lịch lần đầu có XP trong ngày (để hủy lời nhắc hôm nay).
    final had = ProgressService.instance.studiedToday;
    if (had && !_todayHadXp) reschedule();
    _todayHadXp = had;
  }

  Future<bool> _init() async {
    if (_ready) return true;
    if (!supported) return false;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Reminder init error: $e');
    }
    return _ready;
  }

  /// Bật/tắt nhắc học. Khi bật sẽ xin quyền thông báo. Trả về false nếu bị từ chối.
  Future<bool> setEnabled(bool v) async {
    if (v && supported) {
      final ok = await _requestPermission();
      if (!ok) return false;
    }
    _enabled = v;
    final p = await SharedPreferences.getInstance();
    await p.setBool('reminder_on', v);
    notifyListeners();
    await reschedule();
    return true;
  }

  Future<void> setTime(int hour, int minute) async {
    _hour = hour;
    _minute = minute;
    final p = await SharedPreferences.getInstance();
    await p.setInt('reminder_h', hour);
    await p.setInt('reminder_m', minute);
    notifyListeners();
    await reschedule();
  }

  Future<bool> _requestPermission() async {
    if (!await _init()) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } catch (e) {
      debugPrint('Reminder permission error: $e');
      return false;
    }
  }

  /// Tính các thời điểm nhắc cho [_days] ngày tới (giờ địa phương).
  /// Bỏ qua hôm nay nếu đã học hoặc đã quá giờ nhắc.
  @visibleForTesting
  List<DateTime> plan() {
    final now = clock();
    final studied = ProgressService.instance.studiedToday;
    final out = <DateTime>[];
    for (var i = 0; i <= _days; i++) {
      final at = DateTime(now.year, now.month, now.day + i, _hour, _minute);
      if (i == 0 && (studied || !at.isAfter(now))) continue;
      out.add(at);
      if (out.length == _days) break;
    }
    return out;
  }

  /// Nội dung lời nhắc, thay đổi theo chuỗi ngày học.
  static (String, String) message(int dayOffset, int streak) {
    if (streak > 0 && dayOffset == 0) {
      return (
        tr('🔥 Giữ chuỗi {0} ngày!', [streak]),
        tr('Chỉ 5 phút hôm nay là đủ để chuỗi lên {0} ngày. Mở một bài học hoặc chơi beat nào!', [streak + 1]),
      );
    }
    const tips = [
      ('🎧 Đến giờ luyện tai rồi', 'Một vòng Luyện tai EQ 2 phút giúp bạn nghe mix rõ hơn mỗi ngày.'),
      ('🥁 Làm một beat nhỏ nhé?', 'Mở Beat Studio, thử một preset rồi đổi vài nốt — lưu lại beat của bạn.'),
      ('🎹 Một bài học ngắn thôi', 'Mỗi bài chỉ 15–25 phút. Học đều mỗi ngày quan trọng hơn học dồn.'),
      ('🎚️ Producer giỏi luyện mỗi ngày', 'Hôm nay thử Compressor Lab hoặc làm một bài quiz để giữ nhịp học.'),
    ];
    final (title, body) = tips[(streak + dayOffset) % tips.length];
    return (tr(title), tr(body));
  }

  Future<void> reschedule() async {
    final times = _enabled ? plan() : <DateTime>[];
    scheduled = times;
    if (!supported || !await _init()) return;
    try {
      for (var i = 0; i <= _days; i++) {
        await _plugin.cancel(id: _baseId + i);
      }
      final now = clock();
      final today = DateTime(now.year, now.month, now.day);
      final streak = ProgressService.instance.streak;
      for (var i = 0; i < times.length; i++) {
        final at = times[i];
        final offset = DateTime(at.year, at.month, at.day).difference(today).inDays;
        final (title, body) = message(offset, streak);
        await _plugin.zonedSchedule(
          id: _baseId + i,
          // Đổi giờ địa phương sang UTC theo đúng ngày đó (xử lý cả giờ mùa hè).
          scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_reminder',
              tr('Nhắc học hằng ngày'),
              channelDescription: tr('Lời nhắc giữ chuỗi ngày học'),
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
        );
      }
    } catch (e) {
      debugPrint('Reminder schedule error: $e');
    }
  }
}
