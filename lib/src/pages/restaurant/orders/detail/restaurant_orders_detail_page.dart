import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/detail/restaurant_orders_detail_controller.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/print/restaurant_print_orders_list_page.dart';
import 'package:pedidoshuertos/src/utils/relative_time_util.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';

class RestaurantOrdersDetailPage extends StatelessWidget {
  RestaurantOrdersDetailController con =
      Get.put(RestaurantOrdersDetailController());
  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  @override
  Widget build(BuildContext context) {

    return Obx(() => Scaffold(
          bottomNavigationBar: Container(
            color: Color.fromRGBO(245, 245, 245, 1),
            height: con.order.status == 'PAGADO'
                ? MediaQuery.of(context).size.height * 0.50
                : MediaQuery.of(context).size.height * 0.45,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _dataDate(),
                  _dataClient(),
                  _dataAddress(),
                  _dataDelivery(),
                  _totalToPay(context),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.black),
            title: Text(
              'Pedido #${con.order.id}',
              style: TextStyle(color: Colors.black),
            ),
            actions: [
              Platform.isAndroid
                  ? Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RestaurantPrintOrdersListPage(
                                order: con.order,
                              ),
                            ),
                          );
                        },
                        child: const Icon(Icons.print),
                      ),
                    )
                  : Container()
            ],
          ),
          body: con.order.products!.isNotEmpty
              ? ListView(
                  children: con.order.products!.map((Product product) {
                    return _cardProduct(product);
                  }).toList(),
                )
              : Center(
                  child: NoDataWidget(
                      text: 'No hay ningún producto agregado aún.')),
        ));
  }

  Widget _dataClient() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListTile(
        title:
            Text('Cliente y Teléfono', style: TextStyle(color: Colors.black)),
        subtitle: GestureDetector(
          onTap: () {
            final phone = con.order.user?.phone ?? '';
            if (phone.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: phone));
              ScaffoldMessenger.of(Get.context!).showSnackBar(
                SnackBar(content: Text('Número copiado: $phone')),
              );
            }
          },
          child: Text(
            '${con.order.user?.name ?? ''} ${con.order.user?.lastname ?? ''} - ${con.order.user?.phone ?? ''}',
            style: TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        trailing: Icon(Icons.person),
      ),
    );
  }

  Widget _dataDelivery() {
    return con.order.status != 'PAGADO'
        ? Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            child: ListTile(
              title: Text('Repartidor y Teléfono',
                  style: TextStyle(color: Colors.black)),
              subtitle: GestureDetector(
                onTap: () {
                  final phone = con.order.delivery?.phone ?? '###';
                  if (phone != '###') {
                    Clipboard.setData(ClipboardData(text: phone));
                    ScaffoldMessenger.of(Get.context!).showSnackBar(
                      SnackBar(content: Text('Número copiado: $phone')),
                    );
                  }
                },
                child: Text(
                  '${con.order.delivery?.name ?? 'No Asignado'} ${con.order.delivery?.lastname ?? ''} - ${con.order.delivery?.phone ?? '###'}',
                  style: TextStyle(
                      color: Colors.blue, decoration: TextDecoration.underline),
                ),
              ),
              trailing: Icon(Icons.delivery_dining),
            ),
          )
        : Container();
  }

  Widget _dataAddress() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListTile(
        title:
            Text('Dirección de entrega', style: TextStyle(color: Colors.black)),
        subtitle: Text(
            '${con.order.address?.neighborhood ?? ''} ${con.order.address?.address ?? ''} #${con.order.address?.number ?? ''}',
            style: TextStyle(color: Colors.black)),
        trailing: Icon(Icons.location_on),
      ),
    );
  }

  Widget _dataDate() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListTile(
        title: Text('Fecha del pedido', style: TextStyle(color: Colors.black)),
        subtitle: Text(
            RelativeTimeUtil.getRelativeTime(con.order.timestamp ?? 0),
            style: TextStyle(color: Colors.black)),
        trailing: Icon(Icons.timer),
      ),
    );
  }

  Widget _cardProduct(Product product) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _imageProduct(product),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name ?? '',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.black)),
                    SizedBox(height: 5),
                    Text('Cantidad: ${product.quantity}',
                        style: TextStyle(color: Colors.black)),
                    Text('Precio: \$${product.price}',
                        style: TextStyle(color: Colors.black)),
                  ],
                ),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: con.order.status == 'PORPAGAR'
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      con.order.status == 'PORPAGAR' ||
                              (con.order.porPagar == true)
                          ? 'POR PAGAR'
                          : 'PAGADO',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: con.order.status == 'PORPAGAR'
                            ? Colors.red
                            : Colors.green,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          if (product.options != null && product.options!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: product.options!.map((opt) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opt.name,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    ...opt.items.map((item) => Padding(
                          padding: const EdgeInsets.only(left: 15, top: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.name,
                                style: TextStyle(color: Colors.black),
                              ),
                              Text(
                                  item.price > 0
                                      ? '+ \$${item.price}'
                                      : 'Incluido',
                                  style: TextStyle(color: Colors.black)),
                            ],
                          ),
                        )),
                  ],
                );
              }).toList(),
            )
          else
            Text(
              'Sin opciones',
              style: TextStyle(color: Colors.black),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 5, right: 5),
              child: Text(
                'Total: \$${_calculateProductTotal(product).toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _calculateProductTotal(Product product) {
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
    return unitPrice * (product.quantity ?? 1);
  }

  Widget _imageProduct(Product product) {
    return Container(
      height: 50,
      width: 50,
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

  Widget _totalToPay(BuildContext context) {
    double shippingCost = con.order.deliveryPrice ?? 0.0;

    return Column(
      children: [
        Divider(height: 1, color: Colors.grey[300]),
        con.order.status == 'PAGADO' || con.order.status == 'PORPAGAR'
            ? Container(
                width: double.infinity,
                alignment: Alignment.centerLeft,
                margin: EdgeInsets.only(left: 30, top: 10),
                child: Text(
                  'ASIGNAR REPARTIDOR',
                  style: TextStyle(color: Colors.red),
                ),
              )
            : Container(),
        con.order.status == 'PAGADO' || con.order.status == 'PORPAGAR'
            ? _dropDownDeliveryMen(con.users)
            : Container(),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPriceRow('Subtotal:', con.total.value, Colors.black),
              _buildPriceRow('Costo de envío:', shippingCost, Colors.black),
              Divider(height: 1, color: Colors.grey[300]),
              _buildPriceRow(
                'TOTAL:',
                con.total.value + shippingCost,
                Colors.black,
                isBold: true,
                fontSize: 17,
              ),
            ],
          ),
        ),
        con.order.status == 'PAGADO' || con.order.status == 'PORPAGAR'
            ? Container(
                margin: EdgeInsets.only(bottom: 30),
                child: ElevatedButton(
                  onPressed: con.order.delivery != null
                      ? null
                      : () {
                          con.updateOrder(context);
                        },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.all(15),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'DESPACHAR PEDIDO',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ))
            : Container()
      ],
    );
  }

  _buildPriceRow(String label, double price, Color color,
      {bool isBold = false, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: fontSize, color: color),
        ),
        Text(
          '\$${price % 1 == 0 ? price.toInt() : price.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: fontSize,
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _dropDownDeliveryMen(List<User> users) {
    List<User> onlineUsers =
        users.where((user) => user.isOnline == true).toList();

    List<User> tradeUsers = onlineUsers
        .where((user) => user.delivery == true)
        // .where((user) => user.deliveryTradeId == userSession.tradeId)
        .toList();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 35),
      margin: EdgeInsets.only(top: 15),
      child: con.order.delivery?.name != null && con.order.delivery?.name != ''
          ? Container(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text(
                  'Asignado, esperando inicio del recorrido',
                  style: TextStyle(fontSize: 16, color: Colors.green),
                ),
              ),
            )
          : DropdownButton(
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
                'Seleccionar repartidor',
                style: TextStyle(fontSize: 15),
              ),
              items: _dropDownItems(tradeUsers),
              value: con.idDelivery.value == '' ? null : con.idDelivery.value,
              onChanged: (option) {
                con.idDelivery.value = option.toString();
              },
            ),
    );
  }

  List<DropdownMenuItem<String>> _dropDownItems(List<User> users) {
    List<DropdownMenuItem<String>> list = [];
    users.forEach((user) {
      list.add(DropdownMenuItem(
        child: Row(
          children: [
            Container(
              height: 35,
              width: 35,
              child: FadeInImage(
                image: user.image != null
                    ? NetworkImage(user.image!)
                    : AssetImage('assets/img/no-image.png') as ImageProvider,
                fit: BoxFit.cover,
                fadeInDuration: Duration(milliseconds: 50),
                placeholder: AssetImage('assets/img/no-image.png'),
              ),
            ),
            SizedBox(width: 15),
            Text(user.name ?? ''),
          ],
        ),
        value: user.id,
      ));
    });

    return list;
  }
}
