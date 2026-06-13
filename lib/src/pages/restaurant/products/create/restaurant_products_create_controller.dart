import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:sn_progress_dialog/progress_dialog.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/product.dart' as product;
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/providers/categories_provider.dart';
import 'package:pedidoshuertos/src/providers/products_provider.dart';

class RestaurantProductsCreateController extends GetxController {
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController stockController = TextEditingController();

  CategoriesProvider categoriesProvider = CategoriesProvider();
  ProductsProvider productsProvider = ProductsProvider();
  User user = User.fromJson(GetStorage().read('user') ?? {});

  ImagePicker picker = ImagePicker();
  File? imageFile1;

  var idCategory = ''.obs;
  List<Category> categories = <Category>[].obs;

  var options = <product.Option>[].obs;

  void addOptionP(String name, List<OptionItem> items, {bool isRequired = false, bool isMultiple = true, int maxSelections = 0}) {
  options.add(product.Option(
    name: name,
    items: items,
    required: isRequired,
    multiple: isMultiple,
    maxSelections: maxSelections,
  ));
}


  void removeOption(product.Option option) {
    options.remove(option);
  }

  void getCategories(String id) async {
    var result = await categoriesProvider.getAllByTrade(id);
    categories.clear();
    categories.addAll(result);
  }

  void createProduct(BuildContext context) async {
    String name = nameController.text;
    String description = descriptionController.text;
    String price = priceController.text;
    String stock = stockController.text;
    ProgressDialog progressDialog = ProgressDialog(context: context);

    if (isValidForm(name, description, price)) {
      Product product = Product(
        name: name,
        tradeId: user.tradeId,
        description: description,
        price: double.parse(price),
        stock: int.parse(stock),
        idCategory: idCategory.value,
        options: options.toList(),
      );
      progressDialog.show(max: 100, msg: 'Espere un momento...');

      List<File> images = [];
      images.add(imageFile1!);

      String res = await productsProvider.create(product, images);
      progressDialog.close();

      final decoded = json.decode(res);
      ResponseApi responseApi = ResponseApi.fromJson(decoded);

      Get.snackbar('Proceso terminado', responseApi.message ?? '');
      if (responseApi.success == true) {
        clearForm();
      }
    }
  }

  bool isValidForm(String name, String description, String price) {
    if (name.isEmpty) {
      Get.snackbar('Formulario no válido', 'Ingresa el nombre del producto');
      return false;
    }
    if (description.isEmpty) {
      Get.snackbar(
          'Formulario no válido', 'Ingresa la descripción del producto');
      return false;
    }
    if (price.isEmpty) {
      Get.snackbar('Formulario no válido', 'Ingresa el precio del producto');
      return false;
    }
    if (idCategory.value == '') {
      Get.snackbar('Formulario no válido', 'Debes seleccionar la categoría');
      return false;
    }
    if (imageFile1 == null) {
      Get.snackbar(
          'Formulario no válido', 'Selecciona la imagen 1 del producto');
      return false;
    }
    return true;
  }

  Future selectImage(ImageSource imageSource, int numberFile) async {
    XFile? image = await picker.pickImage(source: imageSource);
    if (image != null) {
      if (numberFile == 1) {
        imageFile1 = File(image.path);
      }
      update();
    }
  }

  void showAlertDialog(BuildContext context, int numberFile) {
    Widget galleryButton = ElevatedButton(
        onPressed: () {
          Get.back();
          selectImage(ImageSource.gallery, numberFile);
        },
        child: Text('GALERIA', style: TextStyle(color: Colors.black)));

    Widget cameraButton = ElevatedButton(
        onPressed: () {
          Get.back();
          selectImage(ImageSource.camera, numberFile);
        },
        child: Text('CAMARA', style: TextStyle(color: Colors.black)));

    AlertDialog alertDialog = AlertDialog(
      title:
          Text('Selecciona una opción', style: TextStyle(color: Colors.black)),
      actions: [galleryButton, cameraButton],
    );

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return alertDialog;
        });
  }

  void addOption(BuildContext context) {
    TextEditingController optionNameController = TextEditingController();
    TextEditingController itemNameController = TextEditingController();
    TextEditingController itemPriceController = TextEditingController();

    List<OptionItem> tempItems = [];

    Get.dialog(
      AlertDialog(
        title: Text("Nueva opción"),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    style: TextStyle(color: Colors.black),
                    controller: optionNameController,
                    decoration: InputDecoration(
                        labelText: "Nombre de la opción (ej: Tamaño)", hintStyle: TextStyle(color: Colors.black), labelStyle: TextStyle(color: Colors.black)),
                  ),
                  SizedBox(height: 10),
                  Column(
                    children: tempItems
                        .map((item) => ListTile(
                              title: Text(item.name, style: TextStyle(color: Colors.black),),
                              subtitle: Text("\$${item.price}", style: TextStyle(color: Colors.black),),
                            ))
                        .toList(),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Get.defaultDialog(
                        title: "Agregar item",                        
                        content: Column(
                          children: [
                            TextField(
                              style: TextStyle(color: Colors.black),
                              controller: itemNameController,
                              decoration: InputDecoration(
                                  labelText: "Nombre (ej: Grande)"),
                            ),
                            TextField(
                              style: TextStyle(color: Colors.black),
                              controller: itemPriceController,
                              decoration: InputDecoration(
                                  labelText: "Precio adicional"),
                              keyboardType: TextInputType.number,
                            ),
                            ElevatedButton(
                              child: Text("Guardar"),
                              onPressed: () {
                                tempItems.add(
                                  OptionItem(
                                    name: itemNameController.text,
                                    price: double.tryParse(
                                            itemPriceController.text) ??
                                        0,
                                  ),
                                );
                                itemNameController.clear();
                                itemPriceController.clear();
                                setState(() {});
                                Get.back();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text("Agregar item", style: TextStyle(color: Colors.black),),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Get.back(),
          ),
          TextButton(            
            child: Text("Guardar"),
            onPressed: () {
              options.add(
                product.Option(
                  name: optionNameController.text,
                  items: tempItems,
                ),
              );
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void clearForm() {
    nameController.text = '';
    descriptionController.text = '';
    priceController.text = '';
    stockController.text = '';
    imageFile1 = null;
    idCategory.value = '';
    options.clear();
    update();
  }
}
