import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/client/orders/create/client_orders_create_controller.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';

class ClientOrdersCreatePage extends StatelessWidget {
  ClientOrdersCreateController con = Get.put(ClientOrdersCreateController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          bottomNavigationBar: Container(
            color: Color.fromRGBO(245, 245, 245, 1),
            height: 100,
            child: _totalToPay(context),
          ),
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.black),
            title: Text(
              'Mi Pedido',
              style: TextStyle(color: Colors.black),
            ),
          ),
          body: con.selectedProducts.isNotEmpty
              ? ListView(
                  children: con.selectedProducts.map((Product product) {
                    return _cardProduct(product);
                  }).toList(),
                )
              : Center(
                  child: NoDataWidget(
                      text: 'No hay ningún producto agregado aún')),
        ));
  }

  Widget _totalToPay(BuildContext context) {
    return Column(
      children: [
        Divider(height: 1, color: Colors.grey[300]),
        Container(
          margin: EdgeInsets.only(left: 10, top: 25),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'TOTAL: \$${con.total.value % 1 == 0 ? con.total.value.toInt() : con.total.value.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.black,
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 30),
                child: MaterialButton(
                  splashColor: Colors.transparent,
                  height: 40,
                  color: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'CONFIRMAR PEDIDO',
                    style: TextStyle(color: Colors.black, fontSize: 13),
                  ),
                  onPressed: () {
                    var trade = GetStorage().read('trade');
                    final bag = GetStorage().read('shopping_bag_${trade.id}');
                    bool allInStock = true;
                    if (bag != null && bag is List) {
                      for (var item in bag) {
                        if (item['stock'] == null ||
                            item['quantity'] == null ||
                            item['quantity'] > item['stock']) {
                          allInStock = false;
                          break;
                        }
                      }
                    }
                    if (!allInStock) {
                      Get.snackbar(
                        'Stock insuficiente',
                        'Uno o más productos no tienen suficiente stock disponible',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (bag != null && bag is List && bag.isNotEmpty) {
                      GetStorage().write('totalProducts', con.total.value);
                      con.goToAddressList();
                    } else {
                      Get.snackbar(
                        'Tu carrito está vacío',
                        'Debes agregar productos a tu carrito',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  },
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _cardProduct(Product product) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _imageProduct(product),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text(
                  product.name ?? '',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize:
                        (product.name != null && product.name!.length > 20)
                            ? 13
                            : 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: 7),
              _buttonsAddOrRemove(product)
            ],
          ),
          Spacer(),
          Column(
            children: [
              _textPrice(product),
              Row(
                children: [
                  _iconDelete(product),
                  _iconOptions(product),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  IconButton _iconOptions(Product product) {
    return IconButton(
      icon: Icon(Icons.list, color: Colors.blue),
      onPressed: () {
        var selectedOptionsOnly = product.options
            ?.map((o) {
              var selectedItems = o.items
                  .where((i) => i.price > 0 || i.name.isNotEmpty)
                  .toList();
              if (selectedItems.isEmpty) return null;
              return Option(
                name: o.name,
                required: o.required,
                multiple: o.multiple,
                maxSelections: o.maxSelections,
                items: selectedItems,
              );
            })
            .where((o) => o != null)
            .cast<Option>()
            .toList();

        var productCopy = product.copyWith(options: selectedOptionsOnly);

        Get.bottomSheet(
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Opciones seleccionadas de ${product.name}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 15),
                  if (productCopy.options != null &&
                      productCopy.options!.isNotEmpty)
                    ...productCopy.options!.map((opt) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          ...opt.items.map((item) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 3, horizontal: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(item.name,
                                        style: TextStyle(color: Colors.black)),
                                    Text(
                                      item.price > 0
                                          ? '+ \$${item.price}'
                                          : 'Incluido',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ],
                                ),
                              )),
                          Divider(),
                        ],
                      );
                    }).toList()
                  else
                    Text('Este producto no tiene opciones seleccionadas', style: TextStyle(color: Colors.black),),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _iconDelete(Product product) {
    return IconButton(
        onPressed: () => con.deleteItem(product),
        icon: Icon(
          Icons.delete,
          color: Colors.red,
        ));
  }

  Widget _textPrice(Product product) {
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
    double totalPrice = unitPrice * (product.quantity ?? 1);

    return Container(
      margin: EdgeInsets.only(top: 10),
      child: Text(
        '\$${totalPrice % 1 == 0 ? totalPrice.toInt() : totalPrice.toStringAsFixed(2)}',
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buttonsAddOrRemove(Product product) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => con.removeItem(product),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                )),
            child: Text(
              '-',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          color: Colors.grey[200],
          child: Text(
            '${product.quantity ?? 0}',
            style: TextStyle(color: Colors.black),
          ),
        ),
        GestureDetector(
          onTap: () => con.addItem(product),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                )),
            child: Text('+', style: TextStyle(color: Colors.black)),
          ),
        ),
      ],
    );
  }

  Widget _imageProduct(Product product) {
    return Container(
      height: 70,
      width: 70,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: FadeInImage(
          image: product.image1 != null
              ? NetworkImage(product.image1!)
              : AssetImage('assets/img/no-image.png') as ImageProvider,
          fit: BoxFit.cover,
          fadeInDuration: Duration(milliseconds: 50),
          placeholder: AssetImage('assets/img/no-image.png'),
        ),
      ),
    );
  }
}
