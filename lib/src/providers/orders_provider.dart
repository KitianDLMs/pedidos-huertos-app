import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:flutter/material.dart';

class OrdersProvider extends GetConnect {
  String url = Environment.API_URL + 'api/orders';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future<List<Order>> findAll() async {
    Response response = await get('$url/findAll', headers: {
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

    if (response.status.isOk) {
      List<dynamic> data = response.body['data'];

      List<Order> orders = Order.fromJsonList(data);

      return orders;
    }

    return [];
  }

  Future<List<Order>> findByStatus(String status) async {
    Response response = await get('$url/findByStatus/$status', headers: {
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

    if (response.status.isOk) {
      List<dynamic> data = response.body['data'];

      List<Order> orders = Order.fromJsonList(data);

      return orders;
    }

    return [];
  }

  Future<List<Order>> findByDeliveryAndStatus(
      String idDelivery, String status) async {
    Response response =
        await get('$url/findByDeliveryAndStatus/$idDelivery/$status', headers: {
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
    List<Order> orders = Order.fromJsonList(response.body['data']);

    return orders;
  }

  Future<List<Order>> findByClientAndStatus(
      String idClient, String status) async {
    String newUrl = '$url/findByClientAndStatus/$idClient/$status';
    Response response =
        await get('$url/findByClientAndStatus/$idClient/$status', headers: {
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
    List<Order> orders = Order.fromJsonList(response.body['data']);

    return orders;
  }

  Future<ResponseApi> createPorPagar(Order order) async {
    try {
      final body = jsonEncode(order.toJson());

      Response response = await post(
        '$url/createPorPagar',
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': userSession.token ?? ''
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        ResponseApi responseApi = ResponseApi.fromJson(response.body);
        return responseApi;
      } else {
        if (response.status.code == 402) {
          return ResponseApi(
            success: false,
            data: 402,
            message: response.body['message'],
          );
        }        
        return ResponseApi(
          success: false,
          message: 'Error al procesar la solicitud en el servidor',
        );
      }
    } catch (e) {
      print('Error al crear la orden: $e');
      return ResponseApi(
        success: false,
        message: 'Hubo un error al intentar crear la orden',
      );
    }
  }

  Future<ResponseApi> create(Order order) async {
    try {
      final body = jsonEncode(order.toJson());

      Response response = await post(
        '$url/create',
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': userSession.token ?? ''
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ResponseApi responseApi = ResponseApi.fromJson(response.body);
        return responseApi;
      } else {
        print('Error del servidor: ${response.status}');
        return ResponseApi(
          success: false,
          message: 'Error al procesar la solicitud en el servidor',
        );
      }
    } catch (e) {
      print('Error al crear la orden: $e');
      return ResponseApi(
        success: false,
        message: 'Hubo un error al intentar crear la orden',
      );
    }
  }

  Future<ResponseApi> updateToDispatched(Order order) async {
    Response response =
        await put('$url/updateToDispatched', order.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });    
    ResponseApi responseApi = ResponseApi.fromJson(response.body);
    return responseApi;
  }

  Future<ResponseApi> updateToOnTheWay(Order order) async {
    Response response =
        await put('$url/updateToOnTheWay', order.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }

  Future<ResponseApi> updateToDelivered(Order order) async {
    Response response =
        await put('$url/updateToDelivered', order.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    print('response.body ${response.body}');
    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }

  Future<ResponseApi> updateLatLng(Order order) async {
    Response response =
        await put('$url/updateLatLng', order.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }
}
