import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/create/restaurant_products_create_controller.dart';

class RestaurantProductsCreatePage extends StatefulWidget {
  @override
  State<RestaurantProductsCreatePage> createState() =>
      _RestaurantProductsCreatePageState();
}

class _RestaurantProductsCreatePageState
    extends State<RestaurantProductsCreatePage> {
  RestaurantProductsCreateController con =
      Get.put(RestaurantProductsCreateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        elevation: 0,
      ),
      body: Obx(() => Stack(
            children: [
              _boxForm(context),
              _textNewCategory(context),
            ],
          )),
    );
  }

  @override
  void initState() {
    setState(() {
      var user = GetStorage().read('user');
      con.getCategories(user['tradeId']);
    });
    super.initState();
  }

  Widget _boxForm(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      margin: EdgeInsets.only(
          top: MediaQuery.of(context).size.height * 0.18, left: 50, right: 50),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20), color: Colors.white),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _textYourInfo(),
            _textFieldName(),
            _textFieldPrice(),
            _textFieldStock(),
            _textFieldDescription(),
            _dropDownCategories(con.categories),
            _textOptions(context),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GetBuilder<RestaurantProductsCreateController>(
                  builder: (value) => _cardImage(context, con.imageFile1, 1),
                ),
              ],
            ),
            _buttonCreate(context),
            _buttonReload(context)
          ],
        ),
      ),
    );
  }

  Widget _textOptions(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Opciones",
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          SizedBox(height: 10),          
          Obx(() => Column(
                children: con.options.map((opt) {
                  return Card(
                    child: ListTile(
                      title:
                          Text(opt.name, style: TextStyle(color: Colors.black)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: opt.items
                            .map((item) => Text(
                                  "${item.name} (+${item.price})",
                                  style: TextStyle(color: Colors.black87),
                                ))
                            .toList(),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => con.removeOption(opt),
                      ),
                    ),
                  );
                }).toList(),
              )),
          SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => _showAddOptionDialog(context),
            icon: Icon(Icons.add, color: Colors.black),
            label:
                Text("Agregar opción", style: TextStyle(color: Colors.black)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
          )
        ],
      ),
    );
  }

  void _showAddOptionDialog(BuildContext context) {
    TextEditingController optionNameController = TextEditingController();
    TextEditingController itemNameController = TextEditingController();
    TextEditingController itemPriceController = TextEditingController();
    List<OptionItem> tempItems = [];
    bool isRequired = false;
    bool isMultiple = true;
    TextEditingController maxSelectionsController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text(
                "Nueva opción",
                style: TextStyle(color: Colors.black),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      maxLength: 20,
                      style: TextStyle(color: Colors.black),
                      controller: optionNameController,
                      decoration: InputDecoration(
                          hintText: "Nombre de la opción",
                          labelStyle: TextStyle(color: Colors.black),
                          hintStyle: TextStyle(color: Colors.black)),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("¿Requerido?",
                            style: TextStyle(color: Colors.black)),
                        Switch(
                          value: isRequired,
                          activeColor: Colors.amber,
                          onChanged: (val) {
                            setState(() {
                              isRequired = val;
                            });
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("¿Permitir múltiples?",
                            style: TextStyle(color: Colors.black)),
                        Switch(
                          value: isMultiple,
                          activeColor: Colors.amber,
                          onChanged: (val) {
                            setState(() {
                              isMultiple = val;
                            });
                          },
                        ),
                      ],
                    ),
                    TextField(
                      maxLength: 1,
                      style: TextStyle(color: Colors.black),
                      controller: maxSelectionsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "Cantidad máxima (0 = sin límite)",
                        labelStyle: TextStyle(color: Colors.black),
                        hintStyle: TextStyle(color: Colors.black),
                      ),
                    ),
                    Text("Items:", style: TextStyle(color: Colors.black)),
                    Column(
                      children: tempItems
                          .map((item) => ListTile(
                                title: Text(
                                  item.name,
                                  style: TextStyle(color: Colors.black),
                                ),
                                subtitle: Text("Precio extra: ${item.price}",
                                    style: TextStyle(color: Colors.black)),
                              ))
                          .toList(),
                    ),
                    TextField(
                      maxLength: 20,
                      style: TextStyle(color: Colors.black),
                      controller: itemNameController,
                      decoration: InputDecoration(
                          hintText: "Nombre del item",
                          labelStyle: TextStyle(color: Colors.black),
                          hintStyle: TextStyle(color: Colors.black)),
                    ),
                    TextField(
                      maxLength: 5,
                      style: TextStyle(color: Colors.black),
                      controller: itemPriceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          hintText: "Precio extra",
                          labelStyle: TextStyle(color: Colors.black),
                          hintStyle: TextStyle(color: Colors.black)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: () {
                        String name = itemNameController.text.trim();
                        String priceText = itemPriceController.text.trim();
                        double? price = double.tryParse(priceText);

                        if (name.isEmpty) {
                          Get.snackbar("Error",
                              "El nombre del item no puede estar vacío",
                              backgroundColor: Colors.red,
                              colorText: Colors.white);
                          return;
                        }
                        if (price == null || price <= 0) {
                          Get.snackbar(
                              "Error", "El precio debe ser un número mayor a 0",
                              backgroundColor: Colors.red,
                              colorText: Colors.white);
                          return;
                        }
                        if (itemNameController.text.isNotEmpty) {
                          setState(() {
                            tempItems.add(OptionItem(
                              name: itemNameController.text,
                              price:
                                  double.tryParse(itemPriceController.text) ??
                                      0,
                            ));
                            itemNameController.clear();
                            itemPriceController.clear();
                          });
                        }
                      },
                      child: Text(
                        "Agregar item",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text("Cancelar"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () {
                    String optionName = optionNameController.text.trim();
                    int? maxSel = int.tryParse(maxSelectionsController.text);
                    if (optionName.isEmpty) {
                      Get.snackbar("Error",
                          "El nombre de la opción no puede estar vacío",
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    if (maxSel == null || maxSel < 0) {
                      Get.snackbar("Error",
                          "La cantidad máxima debe ser un número válido",
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    if (tempItems.isEmpty) {
                      Get.snackbar(
                          "Error", "Debes agregar al menos un item a la opción",
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    for (var item in tempItems) {
                      if (item.name.trim().isEmpty) {
                        Get.snackbar(
                            "Error", "Todos los items deben tener nombre",
                            backgroundColor: Colors.red,
                            colorText: Colors.white);
                        return;
                      }
                      if (item.price < 0) {
                        Get.snackbar(
                            "Error", "El precio de '${item.name}' no es válido",
                            backgroundColor: Colors.red,
                            colorText: Colors.white);
                        return;
                      }
                    }
                    con.addOptionP(
                      optionName,
                      tempItems,
                      isRequired: isRequired,
                      isMultiple: isMultiple,
                      maxSelections: maxSel,
                    );
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    "Guardar",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            );
          },
        );
      },
    );
  }

  Widget _dropDownCategories(List<Category> categories) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 50),
      margin: EdgeInsets.only(top: 15),
      child: DropdownButton(
        underline: Container(
          alignment: Alignment.centerRight,
          child: Icon(
            Icons.arrow_drop_down_circle,
            color: Colors.amber,
          ),
        ),
        elevation: 3,
        isExpanded: true,
        hint: Text(
          'Seleccionar categoria',
          style: TextStyle(fontSize: 15, color: Colors.black),
        ),
        items: _dropDownItems(categories),
        value: con.idCategory.value == '' ? null : con.idCategory.value,
        onChanged: (option) {
          con.idCategory.value = option.toString();
        },
      ),
    );
  }

  List<DropdownMenuItem<String>> _dropDownItems(List<Category> categories) {
    List<DropdownMenuItem<String>> list = [];
    categories.forEach((category) {
      list.add(DropdownMenuItem(
        child: Text(
          category.name ?? '',
          style: TextStyle(color: Colors.black),
        ),
        value: category.id,
      ));
    });

    return list;
  }

  Widget _cardImage(BuildContext context, File? imageFile, int numberFile) {
    return GestureDetector(
        onTap: () => con.showAlertDialog(context, numberFile),
        child: Card(
          elevation: 3,
          child: Container(
              padding: EdgeInsets.all(10),
              height: 70,
              width: MediaQuery.of(context).size.width * 0.18,
              child: imageFile != null
                  ? Image.file(
                      imageFile,
                      fit: BoxFit.cover,
                    )
                  : Image(
                      image: AssetImage('assets/img/cover_image.png'),
                    )),
        ));
  }

  Widget _textFieldName() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        controller: con.nameController,
        maxLength: 30,
        keyboardType: TextInputType.text,
        cursorColor: Colors.black, // Cursor negro
        style: TextStyle(color: Colors.black), // Texto negro
        decoration: InputDecoration(
          hintText: 'Nombre',
          hintStyle: TextStyle(color: Colors.black), // Placeholder negro
          prefixIcon: Icon(Icons.category, color: Colors.black), // Ícono negro
          filled: true,
          fillColor: Colors.white, // Fondo blanco para mejor contraste
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _textFieldPrice() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: TextField(
        controller: con.priceController,
        maxLength: 6,
        keyboardType: TextInputType.number,
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          hintText: 'Precio',
          hintStyle: TextStyle(color: Colors.black),
          prefixIcon: Icon(Icons.attach_money, color: Colors.black),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _textFieldStock() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: TextField(
        controller: con.stockController,
        maxLength: 6,
        keyboardType: TextInputType.number,
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          hintText: 'Stock',
          hintStyle: TextStyle(color: Colors.black),
          prefixIcon: Icon(Icons.store, color: Colors.black),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _textFieldDescription() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: TextField(
        controller: con.descriptionController,
        maxLength: 140,
        keyboardType: TextInputType.text,
        maxLines: 3,
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintText: 'Descripción',
          hintStyle: TextStyle(color: Colors.black),
          prefixIcon: Container(
            margin: EdgeInsets.only(bottom: 40),
            child: Icon(Icons.description, color: Colors.black),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.0),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _buttonCreate(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(left: 30, right: 30, top: 18),
      child: ElevatedButton(
          onPressed: () {
            con.createProduct(context);
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              padding: EdgeInsets.symmetric(vertical: 15)),
          child: Text(
            'CREAR PRODUCTO',
            style: TextStyle(color: Colors.black),
          )),
    );
  }

  Widget _buttonAddCategory(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 8, left: 50, right: 50),
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () {
          Get.toNamed('/restaurant/categories/create');
        },
        icon: Icon(Icons.add, color: Colors.amber),
        label: Text(
          'Agregar nueva categoría',
          style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
        ),
        style: TextButton.styleFrom(
          foregroundColor: Colors.amber,
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        ),
      ),
    );
  }

  Widget _buttonReload(BuildContext context) {
    var trade = GetStorage().read('trade');
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(left: 30, right: 30, top: 18, bottom: 20),
      child: ElevatedButton(
          onPressed: () {
            if (trade != null && trade['id'] != null) {
              con.getCategories(trade['id']);
            } else {
              Get.snackbar(
                "Error",
                "No se encontró información del comercio para recargar categorías.",
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              padding: EdgeInsets.symmetric(vertical: 15)),
          child: Text(
            'Recargar',
            style: TextStyle(color: Colors.black),
          )),
    );
  }

  Widget _textNewCategory(BuildContext context) {
    return SafeArea(
      child: Container(
        alignment: Alignment.topCenter,
        child: const Text(
          'NUEVO PRODUCTO',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 23),
        ),
      ),
    );
  }

  Widget _textYourInfo() {
    return Container(
      margin: EdgeInsets.only(top: 40, bottom: 30),
      child: Text(
        'INGRESA ESTA INFORMACION',
        style: TextStyle(
          color: Colors.black,
        ),
      ),
    );
  }
}
