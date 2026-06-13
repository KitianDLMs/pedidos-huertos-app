import 'package:get/get.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/providers/orders_provider.dart';
import 'package:pedidoshuertos/src/providers/users_provider.dart';

class ClientOrdersDetailController extends GetxController {
  Order order = Order.fromJson(Get.arguments['order']);

  var total = 0.0.obs;
  var idDelivery = ''.obs;
  var showOptions = <String, bool>{}.obs;

  UsersProvider usersProvider = UsersProvider();
  OrdersProvider ordersProvider = OrdersProvider();
  List<User> users = <User>[].obs;

  ClientOrdersDetailController() {
    getTotal();
  }

  void toggleOptions(String productId) {
    showOptions[productId] = !(showOptions[productId] ?? false);
  }

  void goToOrderMap() {
    Get.toNamed('/client/orders/map', arguments: {'order': order.toJson()});
  }

  void getTotal() {
    total.value = 0.0;
    order.products?.forEach((product) {
      double basePrice = product.price ?? 0.0;
      double optionsTotal = 0.0;
      if (product.options != null) {
        for (var opt in product.options!) {
          for (var item in opt.items) {
            optionsTotal += item.price;
          }
        }
      }
      total.value += (basePrice + optionsTotal) * (product.quantity ?? 1);
    });
  }
}
