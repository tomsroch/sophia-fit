import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

// Mensagens de motivação
const _messages = [
  'Vamos Sophia! 💪 O teu treino começa em 30 minutos. Tu consegues!',
  'Sophia, em 30 min é hora de brilhar! 🌸 Cada treino conta.',
  '30 minutos para o teu treino! 🔥 A versão mais forte de ti espera.',
  'Ei Sophia! 💛 Lembras-te porque começaste? 30 min para treinar!',
  'Hoje é dia de treino, Sophia! ⚡ Em 30 minutos vais sentir-te incrível.',
  'O teu corpo agradece cada treino 🌿 — começa em 30 minutos!',
  'Sophia, 30 min! 🏋️ Movimento é saúde. Vai lá!',
];

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (kIsWeb) return; // notificações não suportadas no browser
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _plugin.initialize(settings);
    _initialized = true;
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }

  /// Agenda notificação diária 30 min antes da hora escolhida
  static Future<void> scheduleDailyReminder(int hour, int minute) async {
    if (kIsWeb) return;
    await _plugin.cancelAll();

    // Calcular hora da notificação = hora do treino - 30 min
    int notifHour = hour;
    int notifMinute = minute - 30;
    if (notifMinute < 0) {
      notifMinute += 60;
      notifHour -= 1;
      if (notifHour < 0) notifHour = 23;
    }

    final location = tz.local;
    final now = tz.TZDateTime.now(location);

    // Próxima ocorrência desta hora
    var scheduled = tz.TZDateTime(
      location,
      now.year, now.month, now.day,
      notifHour, notifMinute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'workout_reminder',
      'Lembrete de Treino',
      channelDescription: 'Notificação 30 minutos antes do treino',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final msgIndex = DateTime.now().millisecond % _messages.length;

    await _plugin.zonedSchedule(
      0,
      '🏋️ Hora de treinar, Sophia!',
      _messages[msgIndex],
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repete diariamente
    );
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  // Persistência da hora escolhida
  static Future<void> saveSchedule(int hour, int minute, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notif_hour', hour);
    await prefs.setInt('notif_minute', minute);
    await prefs.setBool('notif_enabled', enabled);
  }

  static Future<Map<String, dynamic>> loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hour': prefs.getInt('notif_hour') ?? 9,
      'minute': prefs.getInt('notif_minute') ?? 0,
      'enabled': prefs.getBool('notif_enabled') ?? false,
    };
  }
}
