import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/client/products/detail/client_products_detail_controller.dart';

class ClientProductsDetailPage extends StatelessWidget {
  Product? product;
  final double bottomBarHeight = 110;
  late ClientProductsDetailController con;
  var counter = 0.obs;
  var price = 0.0.obs;

  ClientProductsDetailPage({@required this.product}) {
    con = Get.put(ClientProductsDetailController());
  }

  @override
  Widget build(BuildContext context) {
    con.checkIfProductsWasAdded(product!, price, counter);
    return Scaffold(
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Row(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove, color: Colors.black),
                      onPressed: (product != null && (product!.stock ?? 0) > 0)
                          ? () => con.removeItem(product!, price, counter)
                          : null,
                    ),
                    SizedBox(width: 20),
                    Obx(() => Text(
                          '${counter.value}',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        )),
                    SizedBox(width: 20),
                    IconButton(
                      icon: Icon(Icons.add, color: Colors.black),
                      onPressed: (product != null && (product!.stock ?? 0) > 0)
                          ? () => con.addItem(product!, price, counter)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            Spacer(),
            Obx(() => ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (product != null && (product!.stock ?? 0) > 0)
                            ? Colors.amber
                            : Colors.grey,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.shopping_bag, color: Colors.black),
                  label: Text(
                    'Agregar \$${price.value.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onPressed: (product != null && (product!.stock ?? 0) > 0)
                      ? () {
                          bool valid = true;
                          if (product!.options != null &&
                              product!.options!.isNotEmpty) {
                            for (var option in product!.options!) {
                              final selectedCount =
                                  con.getSelectedCount(option.name);                              
                              if (option.required == true &&
                                  selectedCount == 0) {
                                valid = false;
                                Get.snackbar(
                                  "Opción requerida",
                                  "Debes seleccionar al menos 1 opción en '${option.name}'.",
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                  colorText: Colors.white,
                                );
                                break;
                              }
                              if (option.maxSelections > 0 && option.multiple) {
                                if (selectedCount > option.maxSelections) {
                                  valid = false;
                                  Get.snackbar(
                                    "Límite superado",
                                    "Solo puedes elegir hasta ${option.maxSelections} opciones en '${option.name}'.",
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor:
                                        Colors.red.withOpacity(0.8),
                                    colorText: Colors.white,
                                  );
                                  break;
                                }
                              }
                            }
                          }
                          if (valid) {
                            con.addToBag(product!, counter);
                            counter.value = 0;
                          }
                        }
                      : null,
                )),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _imageSlideshow(context),
          _textNameProduct(),
          _textDescriptionProduct(),
          _textPriceProduct(),
          if (product?.options != null && product!.options!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: _buildOptions(product!.options!),
            ),
          _textStockProduct(),
          Container(
            margin:
                const EdgeInsets.only(top: 15, left: 15, right: 30, bottom: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (product?.onClearance ?? false)
                  _buildTag('LIQUIDACIÓN', Colors.red, FontAwesomeIcons.fire),
                if (product?.onPromotion ?? false)
                  _buildTag('PROMOCIÓN', Colors.blue, FontAwesomeIcons.gift),
                if (product?.onSale ?? false)
                  _buildTag(
                      'OFERTA', Colors.green, FontAwesomeIcons.searchengin),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _textNameProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: EdgeInsets.only(top: 30, left: 30, right: 30),
      child: Text(
        product?.name ?? '',
        style: TextStyle(
            fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black),
      ),
    );
  }

  Widget _textDescriptionProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: EdgeInsets.only(top: 30, left: 30, right: 30),
      child: Text(
        product?.description ?? '',
        style: TextStyle(fontSize: 16, color: Colors.black),
      ),
    );
  }

  Widget _buttonsAddToBag() {
    bool isProductAvailable = product != null && (product!.stock ?? 0) > 0;

    return Column(
      children: [
        Divider(height: 1, color: Colors.grey[400]),
        Container(
          margin: EdgeInsets.only(left: 20, right: 20, top: 25),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: isProductAvailable
                    ? () => con.removeItem(product!, price, counter)
                    : null,
                child: Text(
                  '-',
                  style: TextStyle(color: Colors.black, fontSize: 22),
                ),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    minimumSize: Size(20, 37),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      bottomLeft: Radius.circular(25),
                    ))),
              ),
              Obx(() => ElevatedButton(
                    onPressed: null,
                    child: Text(
                      '${counter.value}',
                      style: TextStyle(color: Colors.black, fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: Size(40, 37),
                    ),
                  )),
              ElevatedButton(
                onPressed: isProductAvailable
                    ? () => con.addItem(product!, price, counter)
                    : null,
                child: Text(
                  '+',
                  style: TextStyle(color: Colors.black, fontSize: 22),
                ),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    minimumSize: Size(37, 37),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                      topRight: Radius.circular(25),
                      bottomRight: Radius.circular(25),
                    ))),
              ),
              Spacer(),
              MaterialButton(
                splashColor: Colors.transparent,
                height: 35,
                color: isProductAvailable ? Colors.amber : Colors.grey,
                child: Text(
                  'Agregar \$${price.value.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: isProductAvailable
                    ? () {
                        con.addToBag(product!, counter);
                        counter.value = 0;
                      }
                    : null,
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildOptions(List<Option> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((option) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Text(
              option.name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            if (option.maxSelections > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
                child: Text(
                  "Máximo ${option.maxSelections} selecciones",
                  style: TextStyle(fontSize: 13, color: Colors.black),
                ),
              ),
            ...option.items.map((item) {
              if (option.multiple) {
                return Obx(() {
                  final isSelected = con.isItemSelected(option.name, item);
                  return CheckboxListTile(
                    title: Text(
                      "${item.name} (+\$${item.price.toInt()})",
                      style: TextStyle(color: Colors.black),
                    ),
                    value: isSelected,
                    activeColor: const Color.fromRGBO(255, 193, 7, 1),
                    onChanged: (value) {
                      if (value == true) {
                        final currentCount = con.getSelectedCount(option.name);
                        if (currentCount >= option.maxSelections) {
                          Get.snackbar(
                            "Límite alcanzado",
                            "Solo puedes elegir hasta ${option.maxSelections} opciones en '${option.name}'.",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red.withOpacity(0.8),
                            colorText: Colors.white,
                          );
                          return;
                        }
                      }
                      con.toggleItem(product!, counter, option.name, item, value ?? false, price);
                    },
                  );
                });
              } else {
                return Obx(() {
                  final selected = con.getSelectedItem(option.name);
                  return RadioListTile<OptionItem>(
                    title: Text(
                      "${item.name} (+\$${item.price.toInt()})",
                      style: TextStyle(color: Colors.black),
                    ),
                    value: item,
                    groupValue: selected,
                    activeColor: Colors.amber,
                    onChanged: (value) {
                      if (value != null) {
                        con.selectSingleItem(product!, counter, option.name, value, price);
                      }
                    },
                  );
                });
              }
            }).toList(),
          ],
        );
      }).toList(),
    );
  }

  Widget _textPriceProduct() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: EdgeInsets.only(top: 15, left: 30, right: 30),
      child: Text(
        '\$${(product?.price ?? 0) % 1 == 0 ? (product?.price ?? 0).toInt() : product?.price}',
        style: TextStyle(
            fontSize: 15, color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _textStockProduct() {
    final int stock = product?.stock ?? 0;

    Icon icon;
    String message;
    Color color;

    if (stock <= 0) {
      icon =
          const Icon(FontAwesomeIcons.circleXmark, color: Colors.red, size: 16);
      message = 'Agotado';
      color = Colors.red;
    } else if (stock < 10) {
      icon = const Icon(FontAwesomeIcons.triangleExclamation,
          color: Colors.amber, size: 16);
      message = '¡Pocas unidades!';
      color = Colors.amber;
    } else {
      icon = const Icon(FontAwesomeIcons.circleCheck,
          color: Colors.green, size: 16);
      message = 'Disponible';
      color = Colors.green;
    }

    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 15, left: 30, right: 30),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 6),
          Text(
            message,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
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
              fadeInDuration: Duration(milliseconds: 50),
              placeholder: AssetImage('assets/img/no-image.png'),
              image: product!.image1 != null
                  ? NetworkImage(product!.image1!)
                  : AssetImage('assets/img/no-image.png') as ImageProvider,
            ),
          ],
        ),
        if (product!.stock! <= 0)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: -0.2,
                      child: Container(
                        width: 250,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'SIN STOCK',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTag(String label, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
