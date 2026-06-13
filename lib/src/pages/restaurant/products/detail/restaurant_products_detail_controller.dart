import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/list/restaurant_products_list_controller.dart';
import 'package:pedidoshuertos/src/providers/products_provider.dart';

class RestaurantProductsDetailController extends GetxController {
  File? imageFile;
  bool onClearance = false;
  bool onPromotion = false;
  bool onSale = false;
  List<Product> selectedProducts = [];
  RestaurantProductsListController productsListController = Get.find();

  void checkIfProductsWasAdded(Product product, var price, var counter) {
    price.value = (product.price ?? 0.0).toInt().toDouble();

    if (GetStorage().read('shopping_bag') != null) {
      if (GetStorage().read('shopping_bag') is List<Product>) {
        selectedProducts = GetStorage().read('shopping_bag');
      } else {
        selectedProducts =
            Product.fromJsonList(GetStorage().read('shopping_bag'));
      }
      int index = selectedProducts.indexWhere((p) => p.id == product.id);

      if (index != -1) {
        counter.value = selectedProducts[index].quantity!;
        price.value = product.price! * counter.value;
      }
    }
  }

  Future<void> pickImage(BuildContext context, Product product) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {      
      imageFile = File(pickedFile.path);
      update();          
    }
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: Colors.black,
              ),
              SizedBox(height: 20),
              Text(
                "Actualizando producto...",
                style: TextStyle(color: Colors.black),
              ),
            ],
          ),
        );
      },
    );
  }
  
  void updateProduct(BuildContext context, Product product, String name,
      String description, double price, int stock, File? imageFile, bool onClearance, bool onPromotion, bool onSale) async {
    ProductsProvider productsProvider = new ProductsProvider();
    if (name.isEmpty || description.isEmpty || price <= 0 || stock < 0) {
      Fluttertoast.showToast(
          msg: "Todos los campos son obligatorios y deben ser válidos.");
      return;
    }    
    _showLoadingDialog(context);
    product.name = name;
    product.description = description;
    product.price = price;
    product.stock = stock;
    product.onClearance = onClearance;
    product.onPromotion = onPromotion;
    product.onSale = onSale;
    ResponseApi responseApi;
    if (imageFile != null) {      
      responseApi = await productsProvider.updateWithImage(product, imageFile);
    } else {      
      responseApi = await productsProvider.update(product);
    }
    Navigator.of(context).pop();
    if (responseApi.success == true) {
      Get.snackbar(
        'Éxito',
        'Producto actualizado correctamente.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Error',
        'Hubo un error al actualizar el producto.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }   
  }

  void _saveProductToStorage(Product product) {
    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      List<dynamic> savedProducts =
          GetStorage().read('shopping_bag_${trade.id}') ?? [];
      var existingProduct = savedProducts.firstWhere(
        (item) => item["id"] == product.id,
        orElse: () => null,
      );

      if (existingProduct != null) {
        // Actualizamos el producto en el carrito
        existingProduct["name"] = product.name;
        existingProduct["description"] = product.description;
        existingProduct["price"] = product.price;
        existingProduct["stock"] = product.stock;
      } else {
        savedProducts.add(product.toJson());
      }

      GetStorage().write('shopping_bag_${trade.id}', savedProducts);
    }
  }

  void addToBag(Product product, RxInt counter) {
    var userSession = User.fromJson(GetStorage().read('user') ?? {});
    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      // if (userSession.id != null) {
        if (counter.value > 0) {
          product.quantity = counter.value;
          addToShoppingBag(product);
          Fluttertoast.showToast(msg: 'Producto agregado al carrito');
        } else {
          Fluttertoast.showToast(
              msg: 'Debes seleccionar al menos un item para agregar');
        }
      // } else {
      //   Fluttertoast.showToast(
      //       msg: 'Debes iniciar sesión para agegar',
      //       toastLength: Toast.LENGTH_LONG);
      // }
    } else {
      Fluttertoast.showToast(msg: 'Error al obtener el trade.');
    }
  }

  void addToShoppingBag(Product product) {
    var trade = GetStorage().read('trade');

    if (trade != null && trade.id != null) {
      List<dynamic> savedProducts =
          GetStorage().read('shopping_bag_${trade.id}') ?? [];

      var matchingProducts =
          savedProducts.where((item) => item["id"] == product.id);

      if (matchingProducts.isEmpty) {
        savedProducts.add(product.toJson());
      } else {
        var existingProduct = matchingProducts.first;
        existingProduct["quantity"] += product.quantity;
      }

      GetStorage().write('shopping_bag_${trade.id}', savedProducts);
    }
  }

  void addItem(Product product, RxDouble price, RxInt counter) {
    counter.value += 1;
    price.value = product.price! * counter.value;

    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      List<dynamic> savedProducts =
          GetStorage().read('shopping_bag_${trade.id}') ?? [];

      var existingProduct = selectedProducts.any((p) => p.id == product.id)
          ? selectedProducts.firstWhere((p) => p.id == product.id)
          : null;

      if (existingProduct == null) {
        return;
      }

      if (existingProduct != null) {
        existingProduct.quantity = counter.value;
      } else {
        product.quantity = counter.value;
        savedProducts.add(product.toJson());
      }

      GetStorage().write('shopping_bag_${trade.id}', savedProducts);
    }
  }

  void removeItem(Product product, RxDouble price, RxInt counter) {
    if (counter.value > 0) {
      counter.value = counter.value - 1;
      price.value = product.price! * counter.value;

      var trade = GetStorage().read('trade');
      if (trade != null && trade.id != null) {
        List<dynamic> savedProducts =
            GetStorage().read('shopping_bag_${trade.id}') ?? [];

        var existingProduct = savedProducts.firstWhere(
          (item) => item["id"] == product.id,
          orElse: () => null,
        );

        if (existingProduct != null) {
          if (counter.value == 0) {
            savedProducts.removeWhere((item) => item["id"] == product.id);
          } else {
            existingProduct["quantity"] = counter.value;
          }

          GetStorage().write('shopping_bag_${trade.id}', savedProducts);
        }
      }
    }
  }

  void createPreferenceBody() {
    var selectedProducts = GetStorage().read('shopping_bag') ?? [];
  }

  Map<String, dynamic> convertToServerFormat(List<dynamic> preferences) {
    return {
      'items': preferences.map((preference) {
        return {
          'title': preference.name,
          'quantity': preference.quantity,
          'unit_price': preference.price,
          'currency_id': "CLP",
        };
      }).toList(),
      'back_urls': {
        'success': "https://www.facebook.com/",
        'failure': "https://www.instagram.com/",
        'pending': "https://www.whatsapp.com/",
      },
      'auto_return': "approved",
    };
  }
}
