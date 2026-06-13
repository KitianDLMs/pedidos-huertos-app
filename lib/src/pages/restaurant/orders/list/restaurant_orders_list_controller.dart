import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/providers/orders_provider.dart';
import 'package:pedidoshuertos/src/providers/trade_provider.dart';

class RestaurantOrdersListController extends GetxController {
  OrdersProvider ordersProvider = OrdersProvider();

  List<String> status =
      <String>['PAGADO', 'PORPAGAR', 'DESPACHADO', 'ENCAMINO', 'ENTREGADO'].obs;

  @override
  void onInit() {
    super.onInit();
    var user = GetStorage().read('user');
    if (user['tradeId'] != null) {      
      String tradeId = user['tradeId'];
    }
  }

  Future<List<Order>> getOrders(String status) async {
    List<Order> orders = await ordersProvider.findByStatus(status);
    var user = GetStorage().read('user');
    String tradeId = user['tradeId'];
    return orders.where((order) => order.tradeId == tradeId).toList();
  }

  void goToOrderDetail(Order order) {
    Get.toNamed('/restaurant/orders/detail',
        arguments: {'order': order.toJson()});
  }

  // void deleteOrders(storage) {
  //   final TradeProvider tradeProvider = TradeProvider();
  //   tradeProvider.deleteOrders(storage);
  // }

  void confirmDeleteOrders(
      BuildContext context, String deliveryId, String deliveryManName, dynamic storage, String tradeId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text("Confirmar eliminación", style: TextStyle(color: Colors.black)),
          content: Text(
              "¿Estás seguro de que quieres eliminar todas las órdenes de $storage?", style: TextStyle(color: Colors.black),),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text("Cancelar", style: TextStyle(color: Colors.black)),
            ),
            TextButton(
              onPressed: () {
                deleteOrders(deliveryId, tradeId);
                Navigator.of(dialogContext).pop();
              },
              child: Text("Eliminar", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void deleteOrders(String deliId, String tradeId) {
    final TradeProvider tradeProvider = TradeProvider();
    tradeProvider.deleteOrders(deliId, tradeId);
  }
}
