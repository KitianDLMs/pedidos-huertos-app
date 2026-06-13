import 'dart:convert';

import 'package:flutter_custom_tabs/flutter_custom_tabs.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:pedidoshuertos/src/models/address.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/payments/pays/aprobado_page.dart';
import 'package:pedidoshuertos/src/pages/client/payments/pays/aprobado_por_page.dart';
import 'package:pedidoshuertos/src/pages/client/payments/pays/pendiente_page.dart';
import 'package:pedidoshuertos/src/pages/client/payments/pays/rechazado_page.dart';
import 'package:pedidoshuertos/src/providers/address_provider.dart';
import 'package:pedidoshuertos/src/providers/mercadopago_provider.dart';
import 'package:pedidoshuertos/src/providers/orders_provider.dart';

class ClientAddressListController extends GetxController {
  List<Address> address = [];
  var deliveryPrices = <String, double>{}.obs;
  var selectedAddressIndex;
  AddressProvider addressProvider = AddressProvider();
  OrdersProvider ordersProvider = OrdersProvider();
  MercadopagoProvider mercadopagoProvider = MercadopagoProvider();
  User user = User.fromJson(GetStorage().read('user') ?? {});
  var addresses = <Address>[].obs;

  var shoppingBag = <Product>[].obs;

  final bag = GetStorage().read('shopping_bag');
  final trade = GetStorage().read('trade');

  var radioValue = RxnInt(null);
  RxDouble totalFinal = 0.0.obs;
  var totalToPay = 0.0.obs;

  final List<String> empresasSinNumero = [
    "Proacer",
    "CMPC",
    "Punto azul",
    "CMN Sename"
  ];

  @override
  void onInit() {
    super.onInit();
    fetchDeliveryPrices();
  }

  void updateTotal() {
    double totalProducts = GetStorage().read('totalProducts') ?? 0;
    double delivery = 0;

    int? radioIndex = radioValue.value;
    if (addresses.isNotEmpty &&
        radioIndex != null &&
        radioIndex >= 0 &&
        radioIndex < addresses.length) {
      final selectedAddress = addresses[radioIndex];
      delivery = deliveryPrices[selectedAddress.neighborhood] ?? 0;
    }

    totalFinal.value = totalProducts + delivery;
    GetStorage().write('totalFinal', totalFinal.value);
  }

  void refreshData() {
    loadAddresses();
    loadShoppingBag();
    calculateTotal();
  }

  void loadAddresses() {
    List<dynamic> addressesJson = GetStorage().read('addresses') ?? [];
    addresses.value = addressesJson.map((e) => Address.fromJson(e)).toList();
  }

  void loadShoppingBag() {
    var trade = GetStorage().read('trade');
    List<dynamic> bagJson =
        GetStorage().read('shopping_bag_${trade['id']}') ?? [];
    shoppingBag.value = bagJson.map((e) => Product.fromJson(e)).toList();
  }

  void calculateTotal() {
    double totalProducts = 0;
    for (var item in shoppingBag) {
      totalProducts += (item.price ?? 0) * (item.quantity ?? 1);
    }

    double deliveryPrice = 0;
    if (addresses.isNotEmpty &&
        radioValue.value != null &&
        radioValue.value! >= 0 &&
        radioValue.value! < addresses.length) {
      final address = addresses[radioValue.value!];
      deliveryPrice = deliveryPrices[address.neighborhood] ?? 0;
    }

    totalToPay.value = totalProducts + deliveryPrice;
  }

  Future<List<Address>> getAddress() async {
    address = await addressProvider.findByUser(user.id ?? '');

    for (var addr in address) {
      if (empresasSinNumero.contains(addr.address) &&
          (addr.number == null || addr.number!.isEmpty)) {
        addr.number = '999';
      }
    }

    Address a = Address.fromJson(GetStorage().read('address') ?? {});

    int index = address.indexWhere((ad) => ad.id == a.id);

    if (index != -1) {
      radioValue.value = index;
    }
    if (address.length <= 0) {
    }

    addresses.value = address;
    return address;
  }

  void createOrderPorPagar(BuildContext context) async {
    Address a = Address.fromJson(GetStorage().read('address') ?? {});
    int index = address.indexWhere((ad) => ad.id == a.id);

    double deliPrice = 0;
    if (deliveryPrices.containsKey(a.neighborhood)) {
      deliPrice = deliveryPrices[a.neighborhood]!;
    }

    List<Product> selectedProducts = [];
    var storedProducts = GetStorage().read('shopping_bag_${trade.id}');
    if (storedProducts is List) {
      try {
        selectedProducts = storedProducts.map((item) {
          if (item is Product) {
            return item;
          } else if (item is Map<String, dynamic>) {
            return Product.fromJson(item);
          } else {
            throw Exception(
                "Elemento inesperado en la lista: $item (${item.runtimeType})");
          }
        }).toList();
      } catch (e) {
        print("Error al procesar los productos almacenados: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista para 'shopping_bag_${trade.id}', pero se recibió: $storedProducts");
    }

    if (selectedProducts.isEmpty) {
      Fluttertoast.showToast(
          msg: "No hay productos en el carrito.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    List<Address> addresses = [];
    var storedAddress = GetStorage().read('address');

    if (storedAddress is List) {
      try {
        addresses = Address.fromJsonList(storedAddress);
      } catch (e) {
        print("Error al procesar las direcciones almacenadas: $e");
      }
    } else if (storedAddress is Map<String, dynamic>) {
      try {
        addresses = [Address.fromJson(storedAddress)];
      } catch (e) {
        print("Error al procesar la dirección almacenada: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista o un objeto para 'address', pero se recibió: $storedAddress");
    }

    if (addresses.isEmpty) {
      print("Error: No hay direcciones disponibles.");
      Fluttertoast.showToast(
          msg: "No hay direcciones disponibles.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }
    Order order = Order(
        clientId: user.id,
        addressId: addresses[0].id,
        products: selectedProducts,
        address: a,
        tradeId: trade.id,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        deliveryPrice: deliPrice);
    ResponseApi responseApi = await ordersProvider.createPorPagar(order);
    if (responseApi.success == true) {
      final initialTradePage = GetStorage().read('initial_trade_page');
      final userSave = GetStorage().read('user');
      await GetStorage().erase();
      if (initialTradePage != null) {
        await GetStorage().write('initial_trade_page', initialTradePage);
      }
      await GetStorage().write('user', userSave);
      Fluttertoast.showToast(
          msg: responseApi.message ?? '', toastLength: Toast.LENGTH_LONG);

      goToAprovedPorPagarPage(context);
    } else if (responseApi.data == 402) {
      Get.snackbar(
        'Error',
        '${responseApi.message}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        '${responseApi.message}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void createOrder(BuildContext context) async {
    Address a = Address.fromJson(GetStorage().read('address') ?? {});
    int index = address.indexWhere((ad) => ad.id == a.id);

    var deliPrice;
    deliveryPrices.forEach((key, value) {
      if (key == a.neighborhood) {
        deliPrice = value;
      }
    });

    List<Product> selectedProducts = [];
    var storedProducts = GetStorage().read('shopping_bag_${trade.id}');
    if (storedProducts is List) {
      try {
        selectedProducts = storedProducts.map((item) {
          if (item is Product) {
            return item;
          } else if (item is Map<String, dynamic>) {
            return Product.fromJson(item);
          } else {
            throw Exception(
                "Elemento inesperado en la lista: $item (${item.runtimeType})");
          }
        }).toList();
      } catch (e) {
        print("Error al procesar los productos almacenados: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista para 'shopping_bag_${trade.id}', pero se recibió: $storedProducts");
    }

    if (selectedProducts.isEmpty) {
      Fluttertoast.showToast(
          msg: "No hay productos en el carrito.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    List<Address> addresses = [];
    var storedAddress = GetStorage().read('address');

    if (storedAddress is List) {
      try {
        addresses = Address.fromJsonList(storedAddress);
      } catch (e) {
        print("Error al procesar las direcciones almacenadas: $e");
      }
    } else if (storedAddress is Map<String, dynamic>) {
      try {
        addresses = [Address.fromJson(storedAddress)];
      } catch (e) {
        print("Error al procesar la dirección almacenada: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista o un objeto para 'address', pero se recibió: $storedAddress");
    }

    if (addresses.isEmpty) {
      print("Error: No hay direcciones disponibles.");
      Fluttertoast.showToast(
          msg: "No hay direcciones disponibles.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    Order order = Order(
        clientId: user.id,
        addressId: addresses[0].id,
        products: selectedProducts,
        address: a,
        tradeId: trade.id,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        deliveryPrice: deliPrice);

    ResponseApi responseApi = await ordersProvider.create(order);
    if (responseApi.success == true) {
      final initialTradePage = GetStorage().read('initial_trade_page');
      final userSave = GetStorage().read('user');
      await GetStorage().erase();
      if (initialTradePage != null) {
        await GetStorage().write('initial_trade_page', initialTradePage);
      }
      await GetStorage().write('user', userSave);
      Fluttertoast.showToast(
          msg: responseApi.message ?? '', toastLength: Toast.LENGTH_LONG);
    } else {
      print("Error al crear el pedido: ${responseApi.message}");
      Fluttertoast.showToast(
          msg: responseApi.message ?? '', toastLength: Toast.LENGTH_LONG);
    }
  }

  void goToAprovedPage(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (BuildContext context) => AprobadoPage()),
    );
  }

  void goToAprovedPorPagarPage(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (BuildContext context) => AprobadoPorPage()),
    );
  }

  void goToRejectedPage(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (BuildContext context) => RechazadoPage()),
    );
  }

  void goToPendingPage(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (BuildContext context) => PendientePage()),
    );
  }

  void sendPaymentPorPagar(BuildContext context) async {
    List<Product> selectedProducts = [];
    var storedProducts = GetStorage().read('shopping_bag_${trade.id}');
    if (storedProducts == null) {
      Fluttertoast.showToast(
          msg: "El carrito está vacío para este comercio.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    if (storedProducts is List) {
      try {
        selectedProducts = storedProducts.map((item) {
          if (item is Product) {
            return item;
          } else if (item is Map<String, dynamic>) {
            return Product.fromJson(item);
          } else {
            throw Exception(
                "Elemento inesperado en la lista: $item (${item.runtimeType})");
          }
        }).toList();
      } catch (e) {
        print("Error al procesar los productos almacenados: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista para 'shopping_bag_${trade.id}', pero se recibió: $storedProducts");
      Fluttertoast.showToast(
          msg: "Error al acceder al carrito.", toastLength: Toast.LENGTH_LONG);
      return;
    }

    if (selectedProducts.isEmpty) {
      print("Error: No hay productos en el bag para este comercio.");
      Fluttertoast.showToast(
          msg: "No hay productos en el carrito.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    final bag = selectedProducts.map((product) {
      return {
        "id": product.id,
        "title": product.name,
        "description": product.description,
        "quantity": product.quantity,
        "unit_price": product.price,
        "accessTokenMP": trade.mercadoPagoACTK
      };
    }).toList();
    createOrderPorPagar(context);
  }

  sendPayment(BuildContext context) async {
    List<Product> selectedProducts = [];
    var storedProducts = GetStorage().read('shopping_bag_${trade.id}');
    if (storedProducts == null) {
      Fluttertoast.showToast(
          msg: "El carrito está vacío para este comercio.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }
    Address a = Address.fromJson(GetStorage().read('address') ?? {});

    double deliPrice = 0;
    if (deliveryPrices.containsKey(a.neighborhood)) {
      deliPrice = deliveryPrices[a.neighborhood]!;
    }

    if (storedProducts is List) {
      try {
        selectedProducts = storedProducts.map((item) {
          if (item is Product) {
            return item;
          } else if (item is Map<String, dynamic>) {
            return Product.fromJson(item);
          } else {
            throw Exception(
                "Elemento inesperado en la lista: $item (${item.runtimeType})");
          }
        }).toList();
      } catch (e) {
        print("Error al procesar los productos almacenados: $e");
      }
    } else {
      print(
          "Error: Se esperaba una lista para 'shopping_bag_${trade.id}', pero se recibió: $storedProducts");
      Fluttertoast.showToast(
          msg: "Error al acceder al carrito.", toastLength: Toast.LENGTH_LONG);
      return;
    }

    if (selectedProducts.isEmpty) {
      print("Error: No hay productos en el bag para este comercio.");
      Fluttertoast.showToast(
          msg: "No hay productos en el carrito.",
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    final bag = selectedProducts.map((product) {
      double optionsTotal = 0;

      if (product.options != null && product.options!.isNotEmpty) {
        for (var option in product.options!) {
          for (var item in option.items) {
            if (item.selected) {
              optionsTotal += item.price;
            }
          }
        }
      }

      double finalPrice = (product.price ?? 0) + optionsTotal;

      return {
        "id": product.id,
        "title": product.name,
        "description": product.description,
        "quantity": product.quantity,
        "unit_price": finalPrice,
        "accessTokenMP": trade.mercadoPagoACTK
      };
    }).toList();

    bag.add({
      "id": "delivery",
      "title": "Delivery",
      "description": "Costo de envio",
      "quantity": 1,
      "unit_price": deliPrice,
      "accessTokenMP": trade.mercadoPagoACTK
    });
    Response response = await mercadopagoProvider.create(bag);
    if (response.statusCode == 200) {
      final res = response.body['init_point'];
      _launchURL(context, res);
    } else {
      print('Error: ${response.body}');
      Fluttertoast.showToast(
          msg: "Error MercadoPago", toastLength: Toast.LENGTH_LONG);
    }
  }

  void fetchDeliveryPrices() async {
    try {
      Map<String, double> prices = await addressProvider.fetchDeliveryPrices();
      deliveryPrices.assignAll(prices);
    } catch (e) {
      print("Error obteniendo precios: $e");
    }
  }

  void _launchURL(BuildContext context, dynamic url) async {
    final theme = Theme.of(context);
    try {
      await launchUrl(
        Uri.parse('$url'),
        customTabsOptions: CustomTabsOptions(
          colorSchemes: CustomTabsColorSchemes.defaults(
            toolbarColor: theme.colorScheme.surface,
          ),
          shareState: CustomTabsShareState.on,
          urlBarHidingEnabled: true,
          showTitle: true,
          closeButton: CustomTabsCloseButton(
            icon: CustomTabsCloseButtonIcons.back,
          ),
        ),
        safariVCOptions: SafariViewControllerOptions(
          preferredBarTintColor: theme.colorScheme.surface,
          preferredControlTintColor: theme.colorScheme.onSurface,
          barCollapsingEnabled: true,
          dismissButtonStyle: SafariViewControllerDismissButtonStyle.close,
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void handleRadioValueChange(int? value) {
    radioValue.value = value!;
    updateTotal();
    GetStorage().write('address', address[value].toJson());
    update();
  }

  void goToAddressCreate() {
    Get.toNamed('/client/address/create');
  }

  deleteAddres(id) async {
    GetStorage().remove('address');
    return await addressProvider.deleteAddress(id);
  }
}
