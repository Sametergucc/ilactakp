import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createChannels();
  }

  Future<void> _createChannels() async {
    const medicationChannel = AndroidNotificationChannel(
      AppConstants.medicationChannelId,
      'İlaç Hatırlatıcıları',
      description: 'İlaç alma zamanı geldiğinde bildirim gönderir',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    const waterChannel = AndroidNotificationChannel(
      AppConstants.waterChannelId,
      'Su İçme Hatırlatıcıları',
      description: 'Su içme zamanını hatırlatır',
      importance: Importance.defaultImportance,
    );

    const checkInChannel = AndroidNotificationChannel(
      AppConstants.checkInChannelId,
      'Günlük Kontrol Hatırlatıcısı',
      description: 'Günlük sağlık verilerini kaydetmenizi hatırlatır',
      importance: Importance.defaultImportance,
    );

    const workoutChannel = AndroidNotificationChannel(
      AppConstants.workoutChannelId,
      'Antrenman Hatırlatıcıları',
      description: 'Antrenman yapmayı hatırlatır',
      importance: Importance.defaultImportance,
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(medicationChannel);
    await androidPlugin?.createNotificationChannel(waterChannel);
    await androidPlugin?.createNotificationChannel(checkInChannel);
    await androidPlugin?.createNotificationChannel(workoutChannel);
  }

  void _onNotificationTap(NotificationResponse response) {
    // Navigation handled via deep links or state
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleMedicationReminder({
    required int notificationId,
    required String medicationName,
    required String dose,
    required DateTime scheduledTime,
    bool repeating = true,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    await _plugin.zonedSchedule(
      notificationId,
      '💊 İlaç Zamanı',
      '$medicationName - $dose',
      tzTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.medicationChannelId,
          'İlaç Hatırlatıcıları',
          channelDescription: 'İlaç alma zamanı geldiğinde bildirim gönderir',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color.fromARGB(255, 139, 92, 246),
          actions: [
            const AndroidNotificationAction('taken', 'Alındı',
                showsUserInterface: true),
            const AndroidNotificationAction('skip', 'Atla',
                showsUserInterface: false),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents:
          repeating ? DateTimeComponents.time : null,
    );
  }

  Future<void> scheduleWaterReminder({
    required int intervalHours,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    await cancelWaterReminders();

    final now = DateTime.now();
    int notificationId = AppConstants.waterReminderNotificationId;

    for (int h = startTime.hour; h <= endTime.hour; h += intervalHours) {
      final reminderTime = DateTime(now.year, now.month, now.day, h, 0);
      final tzTime = tz.TZDateTime.from(reminderTime, tz.local);

      await _plugin.zonedSchedule(
        notificationId++,
        '💧 Su İçme Zamanı',
        'Günlük su hedefine ulaşmak için biraz su iç!',
        tzTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.waterChannelId,
            'Su İçme Hatırlatıcıları',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> scheduleCheckInReminder({
    required TimeOfDay time,
  }) async {
    await cancelCheckInReminder();

    final now = DateTime.now();
    final reminderTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final tzTime = tz.TZDateTime.from(reminderTime, tz.local);

    await _plugin.zonedSchedule(
      AppConstants.checkInNotificationId,
      '📊 Günlük Sağlık Kontrolü',
      'Bugünkü sağlık verilerini kaydetmeyi unutma!',
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.checkInChannelId,
          'Günlük Kontrol Hatırlatıcısı',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> showRestTimerNotification({
    required int seconds,
  }) async {
    await Future.delayed(Duration(seconds: seconds));
    await _plugin.show(
      AppConstants.restTimerNotificationId,
      '⏱️ Dinlenme Süresi Bitti',
      'Bir sonraki sete başlamaya hazırsın!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.workoutChannelId,
          'Antrenman Hatırlatıcıları',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> scheduleWorkoutStreakReminder() async {
    final now = DateTime.now();
    final reminderTime = DateTime(now.year, now.month, now.day + 2, 10, 0);
    final tzTime = tz.TZDateTime.from(reminderTime, tz.local);

    await _plugin.zonedSchedule(
      AppConstants.workoutStreakNotificationId,
      '🏋️ Antrenman Serisini Koru!',
      '2 gündür antrenman yapmadın. Serine devam et!',
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.workoutChannelId,
          'Antrenman Hatırlatıcıları',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelMedicationReminder(int notificationId) async {
    await _plugin.cancel(notificationId);
  }

  Future<void> cancelWaterReminders() async {
    for (int i = AppConstants.waterReminderNotificationId;
        i < AppConstants.waterReminderNotificationId + 24;
        i++) {
      await _plugin.cancel(i);
    }
  }

  Future<void> cancelCheckInReminder() async {
    await _plugin.cancel(AppConstants.checkInNotificationId);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
