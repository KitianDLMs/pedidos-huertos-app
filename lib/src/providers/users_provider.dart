import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';

class UsersProvider extends GetConnect {
  String url = '${Environment.API_URL}api/users';
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future<void> saveTokenInBackend(User user, String? token) async {           
    try {
      final response = await http.post(
          Uri.parse('$url/token'),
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

  Future<Response> create(User user) async {
    Response response = await post('$url/create', user.toJson(),
        headers: {'Content-Type': 'application/json'});
    return response;
  }

  Future<List<User>> findDeliveryMen() async {
    Response response = await get('$url/findDeliveryMen', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    if (response.statusCode == 401) {
      Get.snackbar('Peticion denegada',
          'No autorizado',
          backgroundColor: const Color(0xFFFFA000),
          colorText: const Color(0xFFFFFFFF));
      return [];
    }

    List<User> users = User.fromJsonList(response.body['data']);

    return users;
  }

  Future<Stream> createWithImage(User user, File image) async {
    Uri uri = Uri.parse('${Environment.API_URL_OLD}/api/users/createWithImage');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(http.MultipartFile(
        'image', http.ByteStream(image.openRead().cast()), await image.length(),
        filename: basename(image.path)));
    request.fields['user'] = json.encode(user);
    final response = await request.send();
    return response.stream.transform(utf8.decoder);
  }

  Future<ResponseApi> createUserWithImageGetX(User user, File image) async {
    FormData form = FormData({
      'image': MultipartFile(image, filename: basename(image.path)),
      'user': json.encode(user)
    });
    Response response = await post('$url/createWithImage', form);

    if (response.body == null) {
      Get.snackbar('Error en la peticion', 'No se pudo crear el usuario');
      return ResponseApi();
    }
    ResponseApi responseApi = ResponseApi.fromJson(response.body);
    return responseApi;
  }

  Future<ResponseApi> login(String email, String password) async {
    try {
      final token = await messaging.getToken();
      if (token != null) {
        final box = GetStorage();
        box.write('token', token);
      }
      Response response = await post(
          '$url/login', {'email': email, 'password': password},
          headers: {'Content-Type': 'application/json'});

      if (response.body == null) {
        Get.snackbar('Error', 'No se pudo ejecutar la peticion');
        return ResponseApi();
      }      
      User user = User.fromJson(response.body['data']);
      await saveTokenInBackend(user, token);
      ResponseApi responseApi = ResponseApi.fromJson(response.body);
      return responseApi;
    } catch (e) {
      return ResponseApi();
    }
  }

  Future<ResponseApi> update(User user) async {
    Response response =
        await put('$url/updateWithoutImage', user.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    if (response.body == null) {
      Get.snackbar('Error', 'No se pudo actualizar la informacion');
      return ResponseApi();
    }

    if (response.statusCode == 401) {
      Get.snackbar('Error', 'No estas autorizado para realizar esta peticion');
      return ResponseApi();
    }

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }

  Future<Stream> updateWithImage(User user, File image) async {
    Uri uri = Uri.http(Environment.API_URL_OLD, '/api/users/update');
    final request = http.MultipartRequest('PUT', uri);
    request.files.add(http.MultipartFile(
        'image', http.ByteStream(image.openRead().cast()), await image.length(),
        filename: basename(image.path)));
    request.fields['user'] = json.encode(user);
    final response = await request.send();
    return response.stream.transform(utf8.decoder);
  }

  Future<ResponseApi> updateNotificationToken(String id, String token) async {
    Response response = await put('$url/updateNotificationToken', {
      'id': id,
      'token': token
    }, headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    if (response.body == null) {
      Get.snackbar('Error', 'No se pudo actualizar la informacion');
      return ResponseApi();
    }

    if (response.statusCode == 401) {
      Get.snackbar('Error', 'No estas autorizado para realizar esta peticion');
      return ResponseApi();
    }

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }

  deleteUser(id) async {
    Response response = await delete('$url/delete/$id', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    return response;
  }

  Future<ResponseApi> updatToOffline(String userId) async {
    Response response = await put(
      '$url/updatToOffline',
      {'id': userId, 'isOnline': false},
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      }      
    );
    if (response.body == null) {
      Get.snackbar('Error', 'No se pudo actualizar la información');
      return ResponseApi();
    }

    if (response.statusCode == 401) {
      Get.snackbar('Error', 'No estás autorizado para realizar esta petición');
      return ResponseApi();
    }

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }
}
