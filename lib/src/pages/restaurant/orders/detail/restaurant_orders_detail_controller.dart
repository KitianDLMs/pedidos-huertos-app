import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/providers/orders_provider.dart';
import 'package:pedidoshuertos/src/providers/users_provider.dart';

class RestaurantOrdersDetailController extends GetxController {
  Order order = Order.fromJson(Get.arguments['order']);
  var total = 0.0.obs;
  var idDelivery = ''.obs;

  UsersProvider usersProvider = UsersProvider();
  OrdersProvider ordersProvider = OrdersProvider();
  List<User> users = <User>[].obs;
  User user = User.fromJson(GetStorage().read('user') ?? {});

  RestaurantOrdersDetailController() {
    getDeliveryMen();
    getTotal();
  }

  void updateOrder(context) async {    
    if (idDelivery.value != '') {
      order.deliveryId = idDelivery.value;
      ResponseApi responseApi = await ordersProvider.updateToDispatched(order);
      if (responseApi.success == true) {
        Get.offNamedUntil('/restaurant/home', (route) => false);
      } else {}
    } else {
      Get.snackbar('Petición denegada', 'Debes asignar el repartidor');
    }
  }

  void getDeliveryMen() async {
    var result = await usersProvider.findDeliveryMen();
    users.clear();
    users.addAll(result);
  }

  void getTotal() {
    total.value = 0.0;

    order.products?.forEach((product) {
      double basePrice = product.price ?? 0;
      double optionsTotal = 0.0;

      if (product.options != null) {
        for (var opt in product.options!) {
          for (var item in opt.items) {
            optionsTotal += item.price ?? 0;
          }
        }
      }

      double unitPrice = basePrice + optionsTotal;
      total.value += unitPrice * (product.quantity ?? 1);
    });
  }
}
