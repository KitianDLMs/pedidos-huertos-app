import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/client/products/list/client_products_list_controller.dart';

class ClientProductsDetailController extends GetxController {
  List<Product> selectedProducts = [];
  ClientProductsListController productsListController = Get.find();
  var selectedOptions = <String, List<OptionItem>>{}.obs;
  int getSelectedCount(String optionName) {
    return selectedOptions[optionName]?.length ?? 0;
  }

  bool isItemSelected(String optionName, OptionItem item) {
    return selectedOptions[optionName]?.contains(item) ?? false;
  }

  OptionItem? getSelectedItem(String optionName) {
    return selectedOptions[optionName]?.isNotEmpty == true
        ? selectedOptions[optionName]!.first
        : null;
  }

  void toggleItem(
    Product product,
    RxInt counter,
    String optionName,
    OptionItem item,
    bool isSelected,
    RxDouble price,
  ) {
    final items = selectedOptions[optionName] ?? [];
    if (isSelected) {
      items.add(item);
    } else {
      items.remove(item);
    }
    selectedOptions[optionName] = items;

    price.value = calculateFinalPrice(product, counter.value);
  }

  void selectSingleItem(
    Product product,
    RxInt counter,
    String optionName,
    OptionItem item,
    RxDouble price,
  ) {
    selectedOptions[optionName] = [item];
    price.value = calculateFinalPrice(product, counter.value);
  }

  void checkIfProductsWasAdded(Product product, var price, var counter) {
    selectedOptions.clear();
    price.value = product.price ?? 0.0;
    if (GetStorage().read('shopping_bag') != null) {
      if (GetStorage().read('shopping_bag') is List<Product>) {
        selectedProducts = GetStorage().read('shopping_bag');
      } else {
        selectedProducts =
            Product.fromJsonList(GetStorage().read('shopping_bag'));
      }
      int index =
          selectedProducts.indexWhere((p) => p.cartKey == product.cartKey);

      if (index != -1) {
        counter.value = selectedProducts[index].quantity!;
        price.value = calculateFinalPrice(product, counter.value);
      }
    }
  }

  void addToBag(Product product, RxInt counter) {
    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      if (counter.value > 0) {
        product.quantity = counter.value;
        addToShoppingBag(product);
        Fluttertoast.showToast(msg: 'Producto agregado al carrito');
        counter.value = 0;
      } else {
        Fluttertoast.showToast(
            msg: 'Debes seleccionar al menos un item para agregar');
      }
    } else {
      Fluttertoast.showToast(msg: 'Error al obtener el trade.');
    }
  }

  void addToShoppingBag(Product product) {
    var trade = GetStorage().read('trade');
    if (trade == null || trade.id == null) return;

    List<Option> selectedOptionsList = [];
    selectedOptions.forEach((optionName, items) {
      if (items.isNotEmpty) {
        selectedOptionsList.add(
          Option(
            name: optionName,
            items: items
                .map((i) => OptionItem(
                      name: i.name,
                      price: i.price,
                      selected: true,
                    ))
                .toList(),
            required: false,
            multiple: items.length > 1,
            maxSelections: items.length,
          ),
        );
      }
    });

    Product productToSave = product.copyWith(options: selectedOptionsList);

    List<dynamic> savedProducts =
        GetStorage().read('shopping_bag_${trade.id}') ?? [];

    var index = savedProducts.indexWhere((item) {
      final keyFromStorage = Product.fromJson(item).buildCartKey();
      return keyFromStorage == productToSave.buildCartKey();
    });

    if (index == -1) {
      savedProducts.add(productToSave.toJson());
    } else {
      savedProducts[index]['quantity'] += product.quantity ?? 1;
    }

    GetStorage().write('shopping_bag_${trade.id}', savedProducts);
  }

  void addItem(Product product, RxDouble price, RxInt counter) {
    if (product.stock != null && product.stock! > counter.value) {
    } else {
      Fluttertoast.showToast(msg: 'No hay más stock.');
      Get.snackbar(
        'Error',
        'No hay más stock',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
      return;
    }
    counter.value += 1;
    price.value = calculateFinalPrice(product, counter.value);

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
      price.value = calculateFinalPrice(product, counter.value);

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

  double calculateFinalPrice(Product product, int quantity) {
    double basePrice = product.price ?? 0.0;

    double optionsTotal = 0.0;
    if (product.options != null && product.options!.isNotEmpty) {
      for (var option in product.options!) {
        for (var item in option.items) {
          if (item.selected || isItemSelected(option.name, item)) {
            optionsTotal += item.price;
          }
        }
      }
    }

    return (basePrice + optionsTotal) * quantity;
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
