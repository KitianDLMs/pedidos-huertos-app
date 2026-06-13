import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/providers/categories_provider.dart';

class RestaurantCategoriesCreateController extends GetxController {
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController tradeIdController = TextEditingController();
  TextEditingController customizationTypeController = TextEditingController();  
  RxString customizationType = "none".obs;
  var isCustomizable = false.obs;

  RxList<Option> options = <Option>[].obs;
  CategoriesProvider categoriesProvider = CategoriesProvider();
  User user = User.fromJson(GetStorage().read('user') ?? {});

  void addOption() {
    options.add(Option(
      name: 'Tamaño',
      type: 'radio',
      values: ['Pequeño', 'Grande'],
      required: true,
    ));
  }

  void createCategory() async {
    String name = nameController.text;
    String description = descriptionController.text;
    String customizationType = customizationTypeController.text;

    if (name.isNotEmpty && description.isNotEmpty) {
      Category category =
          Category(name: name, description: description, tradeId: user.tradeId);

      ResponseApi responseApi = await categoriesProvider.create(category);
      Get.snackbar('Proceso terminado', responseApi.message ?? '');

      if (responseApi.success == true) {
        clearForm();
      }
    } else {
      Get.snackbar('Formulario no valido',
          'Ingresa todos los campos para crear la categoria');
    }
  }

  void clearForm() {
    nameController.text = '';
    descriptionController.text = '';
  }
}
