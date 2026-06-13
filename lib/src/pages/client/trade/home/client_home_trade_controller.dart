import 'package:flutter/material.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/rating.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/trade..dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/products/detail/client_products_detail_page.dart';
import 'package:pedidoshuertos/src/providers/categories_provider.dart';
import 'package:pedidoshuertos/src/providers/products_provider.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/providers/trade_provider.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class ClientHomeTradeController extends GetxController {
  final CategoriesProvider categoriesProvider = CategoriesProvider();
  final ProductsProvider productsProvider = ProductsProvider();
  final TradeProvider tradeProvider = TradeProvider();
  final TextEditingController openingHoursController = TextEditingController();
  final TextEditingController closingHoursController = TextEditingController();

  Timer? searchOnStoppedTyping;
  var trade = Rxn<Trade>();
  var categories = <Category>[].obs;
  var selectedProducts = <Product>[];
  var isLoading = false.obs;
  var items = 0.obs;
  var productName = ''.obs;
  var isOpen = false.obs;
  var ratings = <Rating>[].obs;
  var tradeId = '';

  @override
  void onInit() {
    super.onInit();
    fetchTrade();
    fetchRatings();
  }

  Future<void> deleteRating(String tradeId, String ratingId) async {
    try {
      isLoading(true);
      ResponseApi response =
          await tradeProvider.deleteRating(tradeId, ratingId);

      if (response.success == true) {        
        ratings.removeWhere((r) => r.id == ratingId);
        Get.snackbar('Éxito', 'Calificación eliminada correctamente', backgroundColor: Colors.green,
            colorText: Colors.white);
      } else {
        Get.snackbar('Error', response.message ?? 'No se pudo eliminar');
      }
    } catch (e) {
      print('Error al eliminar rating: $e');
      Get.snackbar('Error', 'Ocurrió un problema al eliminar');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchTrade() async {
    try {
      isLoading(true);
      var storage = GetStorage().read('trade');
      trade.value = await tradeProvider.getById(storage.id);
      if (trade.value != null) {
        tradeId = trade.value!.id!;
        openingHoursController.text = trade.value!.openingHours ?? '';
        closingHoursController.text = trade.value!.closingHours ?? '';
        isOpen.value = trade.value!.isOpen ?? false;
      }
    } catch (e) {
      print('Error al obtener el trade: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchRatings() async {
    try {
      isLoading(true);
      var storage = GetStorage().read('trade');
      ratings.value = await tradeProvider.getRatings(storage.id);
    } catch (e) {
      print('Error al obtener ratings: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateHours() async {
    try {
      isLoading(true);
      if (trade.value == null) return;

      Map<String, dynamic> updatedFields = {
        'isOpen': isOpen.value,
      };
      if (openingHoursController.text != trade.value!.openingHours) {
        updatedFields['openingHours'] = openingHoursController.text;
      }
      if (closingHoursController.text != trade.value!.closingHours) {
        updatedFields['closingHours'] = closingHoursController.text;
      }

      if (updatedFields.isNotEmpty) {
        ResponseApi response =
            await tradeProvider.update(updatedFields, trade.value!.id!);
        if (response.success == true) {
          await fetchTrade();
          Get.snackbar(
              'Éxito', response.message ?? 'Horario actualizado correctamente');
        } else {
          Get.snackbar('Error', response.message ?? 'No se pudo actualizar');
        }
      }
    } catch (e) {
      print('Error al actualizar el horario: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> toggleOpenStatus() async {
    try {
      isLoading(true);
      if (trade.value == null) return;

      bool newStatus = !isOpen.value;
      ResponseApi response =
          await tradeProvider.update({'isOpen': newStatus}, trade.value!.id!);

      if (response.success == true) {
        isOpen.value = newStatus;
        Get.snackbar('Éxito', 'Estado actualizado correctamente');
      } else {
        Get.snackbar(
            'Error', response.message ?? 'No se pudo actualizar el estado');
      }
    } catch (e) {
      print('Error al actualizar el estado de apertura: $e');
    } finally {
      isLoading(false);
    }
  }
}
