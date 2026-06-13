import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/address.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:flutter/material.dart';

class AddressProvider extends GetConnect {
  String url = Environment.API_URL + 'api/address';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  Future<Response> getNeighborhoodsFromApi() async {
    return await get('$url/neighborhoods', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
  }

  Future<List<String>> getCompanies() async {
    try {
      Response response = await get('$url/neighborhoods',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': userSession.token ?? ''
          });

      if (response.statusCode == 200) {
        var data = response.body;

        if (data is List) {
          return data.map((e) => e['name'].toString()).toList();
        } else {
          throw Exception("Formato inesperado, esperaba lista de empresas");
        }
      } else {
        throw Exception("Error al obtener empresas: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error en la solicitud: $e");
    }
  }

  Future<Map<String, double>> fetchDeliveryPrices() async {
    try {      
      Response response = await get('$url/neighborhoods', headers: {
        'Content-Type': 'application/json',
        'Authorization': userSession.token ?? ''
      });

      if (response.statusCode == 200) {
        var neighborhoods = response.body;

        if (neighborhoods is List) {
          Map<String, double> deliveryPrices = {};

          for (var neighborhood in neighborhoods) {
            if (neighborhood is Map<String, dynamic>) {
              var name = neighborhood['name'];
              var price = neighborhood['precio'];

              if (name != null && price != null && price is num) {
                deliveryPrices[name] =
                    (price as num).toDouble().roundToDouble();
              }
            }
          }

          return deliveryPrices;
        } else {
          throw Exception(
              "Formato inesperado para 'neighborhoods'. Esperaba una lista.");
        }
      } else {
        throw Exception(
            "Error al cargar los precios de entrega: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error en la solicitud: $e");
    }
  }

  Future<List<Address>> findByUser(String idUser) async {
    Response response = await get('$url/findByUser/$idUser', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    if (response.statusCode == 401) {
      Get.snackbar('Peticion denegada',
          'No autorizado',
          backgroundColor: const Color(0xFFFFA000),
          colorText: const Color(0xFFFFFFFF),
          );
      return [];
    }
    if (userSession.id == null) {
      return [];
    }
    List<Address> address = Address.fromJsonList(response.body);
    return address;
  }

  Future<ResponseApi> create(Address address) async {
    Response response = await post('$url/create', address.toJson(), headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    return responseApi;
  }

  Future<Response> deleteAddress(dynamic id) async {
    Response response = await delete('$url/delete/$id', headers: {
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    return response;
  }
}
