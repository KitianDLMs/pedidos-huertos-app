import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotiService {
  static final NotiService _instance = NotiService._internal();
  factory NotiService() => _instance;
  
  final notificationPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  
  NotiService._internal();

  bool get isInitialized => _isInitialized;
  
  Future<void> initNotification() async {
    if (_isInitialized) return;

    const initSettingsAndroid = AndroidInitializationSettings('@mipmap/launcher_icon');
    const initSettiongsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettiongsIOS
    );
    
    await notificationPlugin.initialize(initSettings, 
    // onSelectNotification: onTapNotification    
    );
    _isInitialized = true;
  }
  
  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel_id', 
        'Daily Notifications', 
        channelDescription: 'Daily Notification Channel',
        importance: Importance.max,
        priority: Priority.high,        
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
  }) async {
    final details = notificationDetails();
    await notificationPlugin.show(
      id, 
      title, 
      body, 
      details,
    );
  }
  
  Future<void> onTapNotification() async {
    
  }
}
