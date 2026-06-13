import 'package:flutter/material.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/detail/restaurant_products_detail_page.dart';
import 'package:pedidoshuertos/src/providers/categories_provider.dart';
import 'package:pedidoshuertos/src/providers/products_provider.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class RestaurantProductsListController extends GetxController {
  CategoriesProvider categoriesProvider = CategoriesProvider();
  ProductsProvider productsProvider = ProductsProvider();

  List<Product> selectedProducts = [];

  List<Category> categories = <Category>[].obs;
  var isLoading = true.obs;
  var items = 0.obs;

  var productName = ''.obs;
  Timer? searchOnStoppedTyping;

  RestaurantProductsListController() {
    getCategories();
    if (GetStorage().read('shopping_bag') != null) {
      if (GetStorage().read('shopping_bag') is List<Product>) {
        selectedProducts = GetStorage().read('shopping_bag');
      } else {
        selectedProducts =
            Product.fromJsonList(GetStorage().read('shopping_bag'));
      }

      selectedProducts.forEach((p) {
        items.value = items.value + (p.quantity!);
      });
    }
  }

  void onChangeText(String text) {
    const duration = Duration(milliseconds: 800);
    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping?.cancel();
    }

    searchOnStoppedTyping = Timer(duration, () {
      productName.value = text;
    });
  }

  @override
  void onInit() {
    super.onInit();
    getCategories();
  }

  Future<void> getCategories() async {
    var user = GetStorage().read('user');
    isLoading.value = true;
    try {
      user == null
          ? categories.assignAll(
              await categoriesProvider.getAllByTrade(user['tradeId']))
          : null;

      user['roles'].length == 3
          ? categories.assignAll(
              await categoriesProvider.getAllByTrade(user['tradeId']))
          : categories.assignAll(
              await categoriesProvider.getAllByTrade(user['tradeId']));
    } catch (e) {
      print('Error al cargar categorías: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProduct(dynamic product) async {
      try {
        String productId;
        if (product is Product) {
          productId = product.id!;
        } else if (product is String) {
          productId = product;
        } else {
          throw Exception('Tipo de producto no soportado');
        }
        final response = await productsProvider.deleteProduct(productId);
        if (response == true) {
          getCategories();
          Get.snackbar(
            'Producto eliminado',
            'El producto ha sido eliminado correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 2),
          );
        } else {
          Get.snackbar(
            'Error',
            'No se pudo eliminar el producto',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 2),
          );
        }
      } catch (e) {
        Get.snackbar(
          'Error',
          'Ocurrió un error al eliminar el producto',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
        print('Error al eliminar producto: $e');
      }
    }

  Future<List<Product>> getProducts(
      String idCategory, String productName) async {
    try {
      return productName.isEmpty
          ? await productsProvider.findByCategory(idCategory)
          : await productsProvider.findByNameAndCategory(
              idCategory, productName);
    } catch (e) {
      print('Error al cargar productos: $e');
      return [];
    }
  }

  void goToOrderCreate() {
    Get.toNamed('/client/orders/create');
  }

  void openBottomSheet(BuildContext context, Product product) async {
    showMaterialModalBottomSheet(
      context: context,
      builder: (context) => RestaurantProductsDetailPage(
        product: product,
      ),
    );
  }
}
