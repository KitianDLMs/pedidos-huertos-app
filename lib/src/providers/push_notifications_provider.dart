import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pedidoshuertos/src/providers/localnotification/local_notification.dart';
import 'package:pedidoshuertos/src/providers/users_provider.dart';

class PushNotificationsProvider extends ChangeNotifier {
  static FirebaseMessaging messaging = FirebaseMessaging.instance;
  static String? token;
  static final StreamController<String> _messageStream =
      StreamController.broadcast();
  static Stream<String> get messageStream => _messageStream.stream;

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> _backgroundHandler(RemoteMessage message) async {
    _messageStream.add(message.notification?.title ?? 'no title');
    _showNotification(message);
  }

  static Future<void> _onMessageHandler(RemoteMessage message) async {
    _messageStream.add(message.notification?.title ?? 'no title');
    _showNotification(message);
  }

  static Future<void> _onOpenMessageOpenApp(RemoteMessage message) async {
    _messageStream.add(message.notification?.title ?? 'no title');
  }

  static Future<void> initializeApp() async {    
    await Firebase.initializeApp();
    
    FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
    FirebaseMessaging.onMessage.listen(_onMessageHandler);
    FirebaseMessaging.onMessageOpenedApp.listen(_onOpenMessageOpenApp);
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,      
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        debugPrint("Notification tapped with payload: ${response.payload}");
      },
    );
  }

  static void _showNotification(RemoteMessage message) async {
    RemoteNotification? notification = await message.notification;
    AndroidNotification? android = await message.notification?.android;
    if (notification != null) {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'default_channel', 
        'Default Channel', 
        channelDescription: 'Canal predeterminado para mostrar notificaciones',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _localNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        platformDetails,
      );
    }
  }

  static closeStreams() {
    _messageStream.close();
  }

  void requestPermission(BuildContext context) async {
    NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true);
    await LocalNotification.requestPermissionLocalNotifications();
    settings.authorizationStatus;
  }

  void saveToken(String idUser) async {
    String? token = await FirebaseMessaging.instance.getToken();
    UsersProvider usersProvider = UsersProvider();
    if (token != null) {
      await usersProvider.updateNotificationToken(idUser, token);
    }
  }
}