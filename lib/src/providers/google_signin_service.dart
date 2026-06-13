import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/trade/trade_home_page.dart';

class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  static Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      final googleKey = await account!.authentication;

      final signInWithGoogleEndpoint = Uri(
          scheme: 'https',
          host: 'micelio.onrender.com',
          path: '/api/users/google');

      final session = await http
          .post(signInWithGoogleEndpoint, body: {'token': googleKey.idToken});
            
      final decodedJson = json.decode(session.body);
      final user = decodedJson['user'];

      GetStorage().write('user', user);
      GetStorage().write('google', 'user');
      
      User myUser = User.fromJson(GetStorage().read('user') ?? {});
      if (myUser.id != null) {     
        saveTokenInBackend(myUser, null);
        Get.off(() => TradeHomePage());
      } else {
        Get.snackbar('Login fallido', 'Error con el Google sign in');
      }
      return account;
    } catch (e) {
      print('Error en google Signin $e');
      return null;
    }
  }

  static Future<void> saveTokenInBackend(User user, String? token) async { 
    FirebaseMessaging messaging = FirebaseMessaging.instance;          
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
        print(' token guardado en el backend: ${response.body}');
      } else {
        print('Error al guardar el token en el backend: ${response.body}');
      }
    } catch (e) {
      print('Excepción al guardar token en backend: $e');
    }
  }

  static Future signOut() async {
    await _googleSignIn.signOut();
  }
}
