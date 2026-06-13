import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/promotion.dart';
import 'package:pedidoshuertos/src/models/rating.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/trade..dart';
import 'package:pedidoshuertos/src/models/user.dart';

class TradeProvider extends GetConnect {
  String url = Environment.API_URL + 'api/trade';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future getPromotions() async {
    Response response = await get('$url/offers', headers: {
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

    List<Promotion> trade = Promotion.fromJsonList(response.body);

    return trade;
  }

  Future<List<Trade>> getAll() async {
    Response response = await get(url, headers: {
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

    List<Trade> trade = Trade.fromJsonList(response.body);

    return trade;
  }

  Future<Trade> getById(String id) async {
    Response response = await get('$url/$id', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    if (response.statusCode == 401) {
      Get.snackbar('Peticion denegada',
          'No autorizado',
          backgroundColor: const Color(0xFFFFA000),
          colorText: const Color(0xFFFFFFFF));
    }
    if (response.statusCode == 200) {
      Map<String, dynamic> responseMap = response.body;
      Trade trade = Trade.fromJson(responseMap);
      return trade;
    } else {
      throw Exception('Error al obtener el trade: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> create(Trade trade) async {
    Response response = await post('$url/create', trade.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return {'statusCode': response.status.code, 'responseApi': responseApi};
  }

  Future<ResponseApi> update(Map<String, dynamic> data, String id) async {
    try {
      Response response = await put(
        '$url/update/$id',
        data,
        headers: {
          "Content-Type": "application/json",
          'Authorization': userSession.token ?? ''
        },
      );
      ResponseApi responseApi = ResponseApi.fromJson(response.body);
      return responseApi;
    } catch (e) {
      print('Error al actualizar trade: $e');
      return ResponseApi(success: false, message: 'Error en la actualización');
    }
  }

  deleteOrders(id, tradeId) async {
    Response response = await delete('$url/delete/$id/$tradeId', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    if (response.status.code == 201) {
      Get.offAllNamed('/home-tutorial');
    }
    return response;
  }

  Future<ResponseApi> createRating(    
      String tradeId, Map<dynamic, dynamic> ratingData) async {
    Response response = await post(
      '$url/$tradeId/ratings',
      ratingData,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      },
    );
    return ResponseApi.fromJson(response.body);
  }

  Future<List<Rating>> getRatings(String tradeId) async {
    Response response = await get(
      '$url/$tradeId/ratings',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      },
    );

    if (response.statusCode == 401) {
      Get.snackbar(
        'Petición denegada',
        'Tu usuario no tiene permitido leer esta información',
      );
      return [];
    }
    if (response.body is List) {
      return (response.body as List)
          .map((json) => Rating.fromJson(json))
          .toList();
    } else if (response.body is Map) {
      print("Respuesta inesperada en getRatings (Map): ${response.body}");
      return [];
    } else if (response.body is String) {
      print("Respuesta inesperada en getRatings (String): ${response.body}");
      return [];
    } else {
      print("Respuesta inesperada en getRatings: ${response.body}");
      return [];
    }
  }

  Future<Map<String, dynamic>> getRatingById(
      String tradeId, String ratingId) async {
    Response response = await get(
      '$url/$tradeId/ratings/$ratingId',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      },
    );
    if (response.statusCode == 401) {
      Get.snackbar('Peticion denegada',
          'No autorizado',
          backgroundColor: const Color(0xFFFFA000),
          colorText: const Color(0xFFFFFFFF));
      return {};
    }
    return response.body is Map<String, dynamic> ? response.body : {};
  }

  Future<ResponseApi> updateRating(
      String tradeId, String ratingId, Map<String, dynamic> ratingData) async {
    Response response = await put(
      '$url/$tradeId/ratings/$ratingId',
      ratingData,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      },
    );
    return ResponseApi.fromJson(response.body);
  }

  Future<ResponseApi> deleteRating(String tradeId, String ratingId) async {
    Response response = await delete(
      '$url/$tradeId/ratings/$ratingId',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      },
    );
    return ResponseApi.fromJson(response.body);
  }
}
