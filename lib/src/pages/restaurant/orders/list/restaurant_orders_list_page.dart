import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/list/restaurant_orders_list_controller.dart';
import 'package:pedidoshuertos/src/utils/relative_time_util.dart';

class RestaurantOrdersListPage extends StatelessWidget {
  RestaurantOrdersListController con =
      Get.put(RestaurantOrdersListController());

  @override
  Widget build(BuildContext context) {
    var storage = GetStorage().read('user');
    return Obx(() => DefaultTabController(
          length: con.status.length,
          child: Scaffold(
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(50),
                child: AppBar(
                  bottom: TabBar(
                    isScrollable: true,
                    indicatorColor: Colors.amber,
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey[600],
                    tabs: List<Widget>.generate(con.status.length, (index) {
                      return Tab(
                        child: Text(con.status[index]),
                      );
                    }),
                  ),
                ),
              ),
              body: TabBarView(
                children: con.status.map((String status) {
                  return FutureBuilder<List<Order>>(
                    future: con.getOrders(status),
                    builder: (context, AsyncSnapshot<List<Order>> snapshot) {
                      if (snapshot.hasData) {
                        if (snapshot.data != null &&
                            snapshot.data!.isNotEmpty) {
                          return Column(
                            children: [
                              if (status == 'ENTREGADO')
                                _cardCalculate(context, snapshot.data!,
                                    storage['tradeId']),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: snapshot.data?.length ?? 0,
                                  itemBuilder: (_, index) {
                                    return _cardOrder(snapshot.data![index]);
                                  },
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Center(
                              child: NoDataWidget(text: 'No hay pedidos'));
                        }
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else {
                        return Center(child: CircularProgressIndicator());
                      }
                    },
                  );
                }).toList(),
              )),
        ));
  }

  double getOrderTotal(Order order) {
    double total = 0.0;
    if (order.products != null) {
      for (var product in order.products!) {
        total += (product.quantity ?? 0) * (product.price ?? 0.0);
      }
    }
    return total;
  }

  Widget _cardCalculate(
      BuildContext context, List<Order> orders, String currentTradeId) {
    List<Order> filteredOrders =
        orders.where((order) => order.tradeId == currentTradeId).toList();

    Map<String, List<Order>> groupedOrders = {};
    Map<String, String> deliveryNames = {};

    for (var order in filteredOrders) {
      if (order.delivery?.id != null) {
        String deliveryId = order.delivery!.id!;
        deliveryNames[deliveryId] =
            order.delivery!.name ?? 'Repartidor Desconocido';
        groupedOrders.putIfAbsent(deliveryId, () => []).add(order);
      } else {
        print('Delivery es nulo para el pedido: ${order.id}');
      }
    }

    return Column(
      children: groupedOrders.entries.map((entry) {
        String deliveryId = entry.key;
        List<Order> orders = entry.value;
        String deliveryName =
            deliveryNames[deliveryId] ?? 'Repartidor Desconocido';

        double totalRecaudado =
            orders.fold(0, (sum, order) => sum + getOrderTotal(order));
        double totalDelivery =
            orders.fold(0, (sum, order) => sum + (order.deliveryPrice ?? 0.0));
        double totalGeneral = totalRecaudado + totalDelivery;

        int orderCount = orders.length; // Contador de pedidos

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6.0,
                spreadRadius: 2.0,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total para $deliveryName',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      con.confirmDeleteOrders(context, deliveryId,
                          currentTradeId, deliveryName, currentTradeId);
                    },
                  ),
                ],
              ),
              const Divider(),
              _buildTotalRow('Total Tienda:', totalRecaudado),
              _buildTotalRow('Total Delivery:', totalDelivery),
              _buildTotalRow('Total General:', totalGeneral, isBold: true),
              // Aquí agregamos el contador de órdenes
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Cantidad de Pedidos:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '$orderCount',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTotalRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
          Text(
            '\$${value.toInt()}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardOrder(Order order) {
    return GestureDetector(
      onTap: () => con.goToOrderDetail(order),
      child: Container(
        height: 150,
        margin: const EdgeInsets.only(left: 20, right: 20, top: 10),
        child: Card(
          elevation: 3.0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Stack(
            children: [
              Container(
                height: 30,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 5),
                  child: Text(
                    'Pedido #${order.id}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.amber),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 15, left: 20, right: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 5),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Pedido: ${RelativeTimeUtil.getRelativeTime(order.timestamp ?? 0)}',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 5),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Cliente: ${order.user?.name ?? ''} ${order.user?.lastname ?? ''}',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 5),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Destino: ${order.address?.neighborhood ?? ''} ${order.address?.address ?? ''} #${order.address?.number ?? ''}',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 5),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Delivery: \$${order.deliveryPrice != null && order.deliveryPrice! % 1 == 0 ? order.deliveryPrice!.toInt() : order.deliveryPrice?.toStringAsFixed(2) ?? ''}',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                        order.porPagar == true ? Text('POR PAGAR', style: TextStyle(color: Colors.red, fontSize: 15, fontWeight: FontWeight.bold),) : Text('PAGADO', style: TextStyle(color: Colors.green, fontSize: 15, fontWeight: FontWeight.bold))
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
