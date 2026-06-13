import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:http/http.dart' as http;
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:path/path.dart';

class ProductsProvider extends GetConnect {
  String url = Environment.API_URL + 'api/products';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future<List<Product>> findByCategory(String idCategory) async {
    Response response = await get('$url/findByCategory/$idCategory', headers: {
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

    List<Product> products = Product.fromJsonList(response.body['data']);

    return products;
  }

  Future<List<Product>> findByNameAndCategory(
      String idCategory, String name) async {    
    Response response =
        await get('$url/findByNameAndCategory/$idCategory/$name', headers: {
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

    List<Product> products = Product.fromJsonList(response.body);

    return products;
  }

  Future<String> create(Product product, List<File> images) async {
    Uri uri = Uri.parse('${Environment.API_URL}api/products/create');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    };
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(headers);

    for (int i = 0; i < images.length; i++) {
      request.files.add(http.MultipartFile(
          'image',
          http.ByteStream(images[i].openRead().cast()),
          await images[i].length(),
          filename: basename(images[i].path)));
    }
    request.fields['product'] = json.encode(product);
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    return responseBody;
  }

  Future<ResponseApi> update(Product product) async {
    Response response =
        await put('$url/update/${product.id}', product.toJson(), headers: {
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

  Future<ResponseApi> updateWithImage(Product product, File imageFile) async {
    Uri uri = Uri.parse('${Environment.API_URL}api/products/updateWithImage/${product.id}');
    final request = http.MultipartRequest('PUT', uri);

    request.files.add(
      http.MultipartFile(
      'image',
      http.ByteStream(imageFile.openRead().cast()),
      await imageFile.length(),
      filename: basename(imageFile.path),
      ),
    );

    request.fields['product'] = json.encode(product);

    final streamedResponse = await request.send();
    final responseString = await streamedResponse.stream.bytesToString();

    try {
      if (streamedResponse.statusCode == 200) {
        return ResponseApi.fromJson(json.decode(responseString));
      } else {
        Get.snackbar('Error', 'No se pudo actualizar el producto con imagen');        
        return ResponseApi.fromJson(json.decode(responseString));
      }
    } catch (e) {
      Get.snackbar('Error', 'Respuesta inesperada del servidor');
      print('Error al decodificar la respuesta: $e');      
      return ResponseApi();
    }
  }
  
  Future<bool> deleteProduct(dynamic id) async {
    try {      
      Response response = await delete('$url/delete/$id', headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      });      
      if (response.statusCode == 200) {
        return true;
      } else {
        Get.snackbar('Error', 'No se pudo eliminar el producto');
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Ocurrió un error al eliminar el producto');
      print('Error en ProductsProvider.delete: $e');
      return false;
    }
  }
}
