import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/pages/delivery/orders/detail/delivery_orders_detail_controller.dart';
import 'package:pedidoshuertos/src/pages/delivery/orders/list/delivery_orders_list_controller.dart';
import 'package:pedidoshuertos/src/utils/relative_time_util.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';

class DeliveryOrdersDetailPage extends StatefulWidget {
  @override
  State<DeliveryOrdersDetailPage> createState() =>
      _DeliveryOrdersDetailPageState();
}

class _DeliveryOrdersDetailPageState extends State<DeliveryOrdersDetailPage> {
  DeliveryOrdersDetailController con =
      Get.put(DeliveryOrdersDetailController());
  DeliveryOrdersListController con2 = Get.put(DeliveryOrdersListController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          bottomNavigationBar: Container(
            color: const Color.fromRGBO(245, 245, 245, 1),
            height: MediaQuery.of(context).size.height * 0.45,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  con.order.status == 'PORPAGAR' || con.order.porPagar == true
                      ? const Text(
                          'POR PAGAR',
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        )
                      : const Text('PAGADO',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                  _dataDate(),
                  _dataClient(),
                  _dataAddress(),
                  _dataTrade(),
                  _totalToPay(context),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.black),
            title: Text(
              'Pedido #${con.order.clientId}',
              style: TextStyle(color: Colors.black),
            ),
          ),
          body: con.order.products!.isNotEmpty
              ? ListView(
                  children: con.order.products!.map((Product product) {
                    return _cardProduct(product);
                  }).toList(),
                )
              : Center(
                  child: NoDataWidget(
                      text: 'No hay ningún producto agregado aún')),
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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Número copiado: $phone')),
              );
            }
          },
          child: Text(
            '${con.order.user?.name ?? ''} ${con.order.user?.lastname ?? ''} - ${con.order.user?.phone ?? ''}',
            style: TextStyle(
                color: Colors.blue, decoration: TextDecoration.underline),
          ),
        ),
        trailing: Icon(Icons.person),
      ),
    );
  }

  Widget _dataAddress() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListTile(
        title:
            Text('Direccion de entrega', style: TextStyle(color: Colors.black)),
        subtitle: Text(
          '${con.order.address?.neighborhood ?? ''} ${con.order.address?.address ?? ''} #${con.order.address!.number ?? ''}',
          style: TextStyle(color: Colors.black),
        ),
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

  Widget _dataTrade() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListTile(
        title: Text('Retirar en', style: TextStyle(color: Colors.black)),
        subtitle: Text(
          con.order.trade!.name!,
          style: TextStyle(color: Colors.black),
        ),
        trailing: Icon(Icons.task_rounded),
      ),
    );
  }

  Widget _cardProduct(Product product) {
    double totalProduct = _calculateTotalProduct(product);


    return Container(
      margin: EdgeInsets.symmetric(horizontal: 30, vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _imageProduct(product),
                  SizedBox(width: 5),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _shortenName(product.name, 20),
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Cantidad: ${product.quantity}',
                        style: TextStyle(color: Colors.black, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${product.price?.toStringAsFixed(0) ?? '0'}',
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                  Text(
                    'Total: \$${totalProduct.toStringAsFixed(0)}',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          if (product.options != null && product.options!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 55, top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: product.options!.map((opt) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opt.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.black,
                        ),
                      ),
                      ...opt.items.map((item) => Padding(
                            padding: const EdgeInsets.only(left: 10, top: 2),
                            child: Text(
                              "- ${item.name} ${item.price > 0 ? '(+ \$${item.price})' : ''}",
                              style:
                                  TextStyle(color: Colors.black, fontSize: 12),
                            ),
                          )),
                      SizedBox(height: 5),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  double _calculateTotalProduct(Product product) {
    double basePrice = (product.price ?? 0);
    double optionsTotal = 0;

    if (product.options != null) {
      for (var opt in product.options!) {
        for (var item in opt.items) {
          optionsTotal += item.price;
        }
      }
    }

    return (basePrice + optionsTotal) * (product.quantity ?? 1);
  }

  String _shortenName(String? name, int maxLength) {
    if (name == null) return '';
    return name.length > maxLength
        ? '${name.substring(0, maxLength)}...'
        : name;
  }

  Widget _imageProduct(Product product) {
    return Container(
      height: 50,
      width: 50,
      // padding: EdgeInsets.all(2),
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
    double totalProduct = con.total.value;
    double totalDelivery = con.order.deliveryPrice ?? 0;
    double totalConDelivery = totalProduct + totalDelivery;

    return Card(
      margin: EdgeInsets.all(15),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTotalRow('Subtotal', totalProduct),
            _buildTotalRow('Costo de Envío', totalDelivery),
            Divider(thickness: 1, color: Colors.grey[400]),
            _buildTotalRow('Total', totalConDelivery, isTotal: true),
            SizedBox(height: 4),
            if (con.order.status.obs == 'DESPACHADO' ||
                con.order.status.obs == 'PORPAGAR')
              Center(child: _buttonUpdateOrder(context))
            else if (con.order.status.obs == 'ENCAMINO')
              Center(child: _buttonGoToOrderMap()),
          ],
        ),
      ),
    );
  }

  _buildTotalRow(String label, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.black),
        ),
        Text(
          '\$${value.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.green[700] : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buttonUpdateOrder(context) {
    return Container(
        margin: EdgeInsets.only(top: 20),
        child: ElevatedButton(
          onPressed: () {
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
            'INICIAR ENTREGA',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ));
  }

  Widget _buttonGoToOrderMap() {
    return Container(
        margin: EdgeInsets.only(top: 20),
        child: ElevatedButton(
          onPressed: () {
            if (con.order.porPagar == false) {
              con.updateToDelivered(context);
            } else {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text('ASEGURATE DE RECIBIR EL PAGO',
                        style: TextStyle(color: Colors.black)),
                    content: Text(
                        '¿Estás seguro de que deseas entregar el pedido?',
                        style: TextStyle(color: Colors.black)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'Cancelar',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          con.updateToDelivered(context);
                        },
                        child: Text('Aceptar',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  );
                },
              );
            }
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
            'ENTREGAR',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ));
  }

  Widget _buttonAccept(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(left: 30, right: 30),
      child: ElevatedButton(
        onPressed:
            con.isClose == true ? () => con.updateToDelivered(context) : null,
        child: Text(
          'ENTREGAR PEDIDO',
          style: TextStyle(color: Colors.black),
        ),
        style: ElevatedButton.styleFrom(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            padding: EdgeInsets.all(15)),
      ),
    );
  }
}
