import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/trade/trade_home_page.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:http/http.dart' as http;

class AppleSignInService {
  static String clientId = 'com.echnelapp.signin';
  static String redirectUri = Environment.redirectUrlApple;  

  static void signIn() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          webAuthenticationOptions: WebAuthenticationOptions(
              clientId: clientId, redirectUri: Uri.parse(redirectUri)));

      final signInWithAppleEndpoint = Uri(
          scheme: 'https',
          host: 'micelio.onrender.com',
          path: '/sign_in_with_apple',
          queryParameters: {
            'code': credential.authorizationCode,
            'firstName': credential.givenName,
            'lastName': credential.familyName,
            'useBundleId': Platform.isIOS ? 'true' : 'false',
            if (credential.state != null) 'state': credential.state
          });
      try {
        final session = await http.post(signInWithAppleEndpoint);
        if (session.statusCode == 200) {
          final response = jsonDecode(session.body);
          if (response['ok'] == true) {
            final user = response['user'];
            GetStorage().write('user', user);
            User myUser = User.fromJson(GetStorage().read('user') ?? {});
            if (myUser.id != null) {                     
              saveTokenInBackend(myUser, null);
              Get.off(() => TradeHomePage());
            } else {
              Get.snackbar('Login fallido', 'Error con Apple sign in');
            }
          } else {
            Get.snackbar(
                'Login fallido', response['msg'] ?? 'Error desconocido');
          }
        } else {                    
          Get.snackbar('Login fallido', 'Error en el servicio');
        }
      } catch (e) {        
        Get.snackbar('Error de red', e.toString());
      }
    } catch (e) {
      print('$e');
    }
  }

  static Future<void> saveTokenInBackend(User user, String? token) async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    final settings = await messaging.getNotificationSettings();
    final token = await messaging.getToken();
    if (token != null) {
      final box = GetStorage();
      box.write('token', token);
    }
    try {
      final response = await http.post(
        Uri.parse('https://micelio.onrender.com/api/users/token'),        
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user': user, 'token': token}),
      );
      if (response.statusCode == 200) {
      } else {
        print('Error al guardar el token en el backend: ${response.body}');
      }
    } catch (e) {
      print('Excepción al guardar token en backend: $e');
    }
  }
}
