import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/detail/restaurant_products_detail_controller.dart';

class RestaurantProductsDetailPage extends StatefulWidget {
  final Product? product;

  const RestaurantProductsDetailPage({Key? key, this.product})
      : super(key: key);

  @override
  State<RestaurantProductsDetailPage> createState() =>
      _RestaurantProductsDetailPageState();
}

class _RestaurantProductsDetailPageState
    extends State<RestaurantProductsDetailPage> {
  late RestaurantProductsDetailController con;
  final counter = 0.obs;
  final price = 0.0.obs;
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController priceController;
  final stock = 0.obs;

  @override
  void initState() {
    super.initState();
    con = Get.put(RestaurantProductsDetailController());
    nameController = TextEditingController(text: widget.product?.name ?? '');
    descriptionController =
        TextEditingController(text: widget.product?.description ?? '');
    priceController =
        TextEditingController(text: widget.product?.price.toString() ?? '0');
    stock.value = widget.product?.stock ?? 0;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    con.checkIfProductsWasAdded(widget.product!, price, counter);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _imageSlideshow(context),
            _textNameProduct(),
            _textDescriptionProduct(),
            _textPriceProduct(),
            _textStockProduct(),
            _optionsList(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('En Oferta',
                          style: TextStyle(color: Colors.black, fontSize: 16)),
                      Switch(
                        value: widget.product?.onSale ?? false,
                        activeColor: Colors.amber,
                        onChanged: (value) {
                          setState(() {
                            widget.product?.onSale = value;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('En Promoción',
                          style: TextStyle(color: Colors.black, fontSize: 16)),
                      Switch(
                        value: widget.product?.onPromotion ?? false,
                        activeColor: Colors.amber,
                        onChanged: (value) {
                          setState(() {
                            widget.product?.onPromotion = value;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('En Liquidación',
                          style: TextStyle(color: Colors.black, fontSize: 16)),
                      Switch(
                        value: widget.product?.onClearance ?? false,
                        activeColor: Colors.amber,
                        onChanged: (value) {
                          setState(() {
                            widget.product?.onClearance = value;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buttonsAddToBag(context)
          ],
        ),
      ),
    );
  }

  Widget _textNameProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 30, left: 30, right: 30),
      child: TextField(
        cursorColor: Colors.black,
        controller: nameController,
        style: const TextStyle(color: Colors.black),
        decoration: const InputDecoration(
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.black),
          labelText: "Nombre del Producto",
          labelStyle: TextStyle(color: Colors.black),
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _textStockProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 15, left: 30, right: 30),
      child: Obx(() => TextField(
            cursorColor: Colors.black,
            controller: TextEditingController(text: stock.value.toString()),
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              fillColor: Colors.white,
              hintStyle: TextStyle(color: Colors.black),
              labelText: "Stock Disponible",
              labelStyle: TextStyle(color: Colors.black),
              border: OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 2.5),
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (value) {
              stock.value = int.tryParse(value) ?? 0;
            },
          )),
    );
  }

  Widget _textDescriptionProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 30, left: 30, right: 30),
      child: TextField(
        cursorColor: Colors.black,
        controller: descriptionController,
        style: const TextStyle(color: Colors.black),
        maxLines: 3,
        decoration: const InputDecoration(
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.black),
          labelText: "Descripción",
          labelStyle: TextStyle(color: Colors.black),
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
      ),
    );
  }

  Widget _textPriceProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 15, left: 30, right: 30),
      child: TextField(
        cursorColor: Colors.black,
        controller: priceController,
        style: const TextStyle(color: Colors.black),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
        ],
        decoration: const InputDecoration(
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.black),
          labelText: "Precio",
          labelStyle: TextStyle(color: Colors.black),
          border: OutlineInputBorder(),
          prefixText: "\$",
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
        ),
        onChanged: (value) {
          price.value = (int.tryParse(value) ?? 0).toDouble();
        },
      ),
    );
  }

  Widget _buttonsAddToBag(BuildContext context) {
    return Column(
      children: [
        Divider(height: 1, color: Colors.grey[400]),
        Container(
          margin: const EdgeInsets.only(left: 20, right: 20, top: 25),
          child: Row(
            children: [
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  widget.product?.name = nameController.text;
                  widget.product?.description = descriptionController.text;
                  widget.product?.price =
                      double.tryParse(priceController.text) ?? 0.0;
                  widget.product?.stock = stock.value;

                  if (validateProduct(widget.product!, context)) {
                    con.updateProduct(
                      context,
                      widget.product!,
                      widget.product!.name!,
                      widget.product!.description!,
                      widget.product!.price ?? 0.0,
                      widget.product!.stock ?? 0,
                      con.imageFile,
                      widget.product?.onClearance ?? false,
                      widget.product?.onPromotion ?? false,
                      widget.product?.onSale ?? false,
                    );
                    counter.value = 0;
                  }
                },
                child: Text(
                  'Actualizar Producto',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: Platform.isAndroid ? 13 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _optionsList() {
    final hasOptions =
        widget.product?.options != null && widget.product!.options!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasOptions)
          Container(
            margin: EdgeInsets.all(20),
            child: Text(
              "Este producto no tiene opciones configuradas",
              style: TextStyle(color: Colors.black),
            ),
          ),
        if (hasOptions)
          ListView.separated(
            separatorBuilder:  (_, __) => SizedBox(height: 15),
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: widget.product!.options!.length,
            itemBuilder: (context, index) {
              final option = widget.product!.options![index];
              return Card(
                color: Colors.amber[50],
                margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: Text("Requerido", style: TextStyle(color: Colors.black),),
                        value: option.required,
                        activeColor: Colors.amber,
                        onChanged: (val) {
                          setState(() {
                            option.required = val;
                          });
                        },
                      ),
                      SwitchListTile(
                        title: Text("Permitir múltiples selecciones", style: TextStyle(color: Colors.black)),
                        value: option.multiple,
                        activeColor: Colors.amber,
                        onChanged: (val) {
                          setState(() {
                            option.multiple = val;
                          });
                        },
                      ),
                      TextField(
                        maxLength: 3,
                        style: TextStyle(color: Colors.black),
                        decoration: InputDecoration(
                          labelText: "Máx. selecciones (0 = sin límite)",
                        ),
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(
                          text: option.maxSelections.toString(),
                        ),
                        onChanged: (val) {
                          option.maxSelections = int.tryParse(val) ?? 0;
                        },
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              cursorColor: Colors.black,
                              style: TextStyle(color: Colors.black),
                              controller:
                                  TextEditingController(text: option.name),
                              decoration: InputDecoration(
                                labelText: "Nombre de la opción",
                                labelStyle: TextStyle(color: Colors.black),
                              ),
                              onChanged: (value) => option.name = value,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_forever, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                widget.product!.options!.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: option.items.length,
                        itemBuilder: (context, itemIndex) {
                          final item = option.items[itemIndex];
                          return Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  style: TextStyle(color: Colors.black),
                                  controller:
                                      TextEditingController(text: item.name),
                                  decoration:
                                      InputDecoration(labelText: "Item"),
                                  onChanged: (value) => item.name = value,
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  style: TextStyle(color: Colors.black),
                                  controller: TextEditingController(
                                      text: item.price.toString()),
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                      labelText: "Precio extra"),
                                  onChanged: (value) =>
                                      item.price = double.tryParse(value) ?? 0,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    option.items.removeAt(itemIndex);
                                  });
                                },
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: Icon(Icons.add, color: Colors.amber),
                          onPressed: () {
                            setState(() {
                              option.items.add(OptionItem(name: "", price: 0));
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: OutlinedButton.icon(
            icon: Icon(Icons.add, color: Colors.amber),
            label: Text(
              "Agregar opción",
              style: TextStyle(color: Colors.black),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.amber),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                widget.product?.options ??= [];
                widget.product!.options!.add(
                  Option(
                    name: "",
                    items: [],
                  ),
                );
              });
            },
          ),
        ),
      ],
    );
  }

  bool validateProduct(Product product, BuildContext context) {
    if (product.name == null || product.name!.trim().isEmpty) {
      _showError(context, "El producto debe tener un nombre.");
      return false;
    }
    if (product.description == null || product.description!.trim().isEmpty) {
      _showError(context, "El producto debe tener una descripción.");
      return false;
    }
    if (product.price == null || product.price! <= 0) {
      _showError(context, "El producto debe tener un precio válido.");
      return false;
    }
    if (product.stock == null || product.stock! < 0) {
      _showError(context, "El stock no puede ser negativo.");
      return false;
    }
    if (product.options != null) {
      for (final option in product.options!) {
        if (option.name.trim().isEmpty) {
          _showError(context, "Una opción tiene nombre vacío.");
          return false;
        }
        for (final item in option.items) {
          if (item.name.trim().isEmpty) {
            _showError(
                context, "Un ítem de la opción '${option.name}' está vacío.");
            return false;
          }
        }
      }
    }

    return true;
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Widget _imageSlideshow(BuildContext context) {
    return Stack(
      children: [
        ImageSlideshow(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.4,
          initialPage: 0,
          indicatorColor: Colors.amber,
          indicatorBackgroundColor: Colors.grey,
          children: [
            FadeInImage(
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 50),
              placeholder: const AssetImage('assets/img/no-image.png'),
              image: widget.product!.image1 != null
                  ? NetworkImage(widget.product!.image1!)
                  : const AssetImage('assets/img/no-image.png')
                      as ImageProvider,
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.amber,
            child: Icon(Icons.edit, color: Colors.black),
            onPressed: () async {
              await con.pickImage(context, widget.product!);
              setState(() {});
            },
          ),
        ),
      ],
    );
  }
}
