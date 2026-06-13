import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pedidoshuertos/src/providers/localnotification/local_notification.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Random random = Random();
  var id = random.nextInt(100000);
  var mensaje = message.data;
  var body = mensaje['body'];
  var title = mensaje['title'];

  LocalNotification.showLocalNotification(id: id, title: title, body: body);
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationsBloc() : super(NotificationsInitial()) {
    _onForegroundMessage();        
    FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
    FirebaseMessaging.onMessage.listen(_onMessageHandler);    
    FirebaseMessaging.onMessageOpenedApp.listen(_onOpenMessageOpenApp);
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

  // void getToken() async {
  //   final settings = await messaging.getNotificationSettings();
  //   UsersProvider usersProvider = UsersProvider();
  //   if (settings.authorizationStatus != AuthorizationStatus.authorized) return;
  //   final token = await messaging.getToken();
  //   print('token $token');
  //   usersProvider.saveTokenInBackend(userSession, token);
  //   if (token != null) {
  //     final box = GetStorage();
  //     box.write('token', token);
  //   }
  // }

  void _onForegroundMessage() {
    FirebaseMessaging.onMessage.listen(handleRemoteMessage);
  }

  static Future<void> _backgroundHandler(RemoteMessage message) async {
    print('onBackgroundHandler ${message.notification!.title}');    
    _showNotification(message);
  }

  static Future<void> _onMessageHandler(RemoteMessage message) async {
    print('onMessageHandler ${message.notification!.body}');
    _showNotification(message);
  }

  static Future<void> _onOpenMessageOpenApp(RemoteMessage message) async {
    print('onOpenMessageOpenApp ${message.messageId}');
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

  void handleRemoteMessage(RemoteMessage message) {    
    Random random = Random();
    var id = random.nextInt(100000);    
    var title = message.notification?.title ?? message.data['title'];
    var body = message.notification?.body ?? message.data['body'];

    LocalNotification.showLocalNotification(id: id, title: title, body: body);
  }
}
