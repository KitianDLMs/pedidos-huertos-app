import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/product.dart';

class ClientOrdersCreateController extends GetxController {
  RxList<Product> selectedProducts = <Product>[].obs;
  RxDouble total = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadSelectedProducts();
  }

  void loadSelectedProducts() {
    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      List<dynamic> savedProducts =
          GetStorage().read('shopping_bag_${trade.id}') ?? [];

      selectedProducts.value =
          savedProducts.map((e) => Product.fromJson(e)).toList();

      calculateTotal();
    }
  }

  void saveBag() {
    var trade = GetStorage().read('trade');
    if (trade != null && trade.id != null) {
      GetStorage().write(
        'shopping_bag_${trade.id}',
        selectedProducts.map((e) => e.toJson()).toList(),
      );
    }
    calculateTotal();
  }

  void calculateTotal() {
    double sum = 0;
    for (var product in selectedProducts) {
      double basePrice = product.price ?? 0;

      double optionsTotal = 0;
      if (product.options != null) {
        for (var opt in product.options!) {
          for (var item in opt.items) {
            optionsTotal += item.price;
          }
        }
      }

      double unitPrice = basePrice + optionsTotal;
      sum += unitPrice * (product.quantity ?? 1);
    }

    total.value = sum;
  }

  void addItem(Product product) {
    int index =
        selectedProducts.indexWhere((p) => p.cartKey == product.cartKey);

    if (index != -1) {
      selectedProducts[index].quantity =
          (selectedProducts[index].quantity ?? 0) + 1;
      selectedProducts.refresh();
      saveBag();
    }
  }

  void removeItem(Product product) {
    int index =
        selectedProducts.indexWhere((p) => p.cartKey == product.cartKey);

    if (index != -1) {
      if ((selectedProducts[index].quantity ?? 1) > 1) {
        selectedProducts[index].quantity =
            (selectedProducts[index].quantity ?? 1) - 1;
      } else {
        selectedProducts.removeAt(index);
      }
      selectedProducts.refresh();
      saveBag();
    }
  }

  void deleteItem(Product product) {
    selectedProducts.removeWhere((p) => p.cartKey == product.cartKey);
    selectedProducts.refresh();
    saveBag();
  }

  void removeOptionFromProduct(
      Product product, String optionName, OptionItem item) {
    int index =
        selectedProducts.indexWhere((p) => p.cartKey == product.cartKey);
    if (index == -1) return;

    var p = selectedProducts[index];

    var opt = p.options?.firstWhere(
      (o) => o.name == optionName,
      orElse: () => Option(
        name: '',
        required: false,
        multiple: false,
        maxSelections: 0,
        items: [],
      ),
    );

    if (opt == null || opt.name == '') return;

    opt.items.removeWhere((i) => i.name == item.name && i.price == item.price);

    if (opt.items.isEmpty) {
      p.options?.removeWhere((o) => o.name == optionName);
    }

    selectedProducts[index] = p;
    selectedProducts.refresh();
    saveBag();
  }

  void goToAddressList() {
    Get.toNamed('/client/address/list');
  }
}
