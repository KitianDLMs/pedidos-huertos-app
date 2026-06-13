import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:flutter/material.dart';

class CategoriesProvider extends GetConnect {
  String url = Environment.API_URL + 'api/categories';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future<List<Category>> getAllByTrade(String id) async {    
    Response response = await get('$url/getAllByTrade/$id', headers: {            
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
    
    List<Category> categories = Category.fromJsonList(response.body['data']);

    return categories;
  }

  Future<List<Category>> getAll() async {
    Response response = await get('$url/getAll', headers: {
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
    
    List<Category> categories = Category.fromJsonList(response.body['data'][0]);

    return categories;
  }

  Future<ResponseApi> create(Category category) async {
    Response response = await post('$url/create', category.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }
}
