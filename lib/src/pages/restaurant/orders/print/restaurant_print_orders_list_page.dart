import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/print/print_page.dart';

class RestaurantPrintOrdersListPage extends StatelessWidget {
  final Order order;

  RestaurantPrintOrdersListPage({Key? key, required this.order})
      : super(key: key);

  final f = NumberFormat("\$###,###", "en_US");

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> data = order.products?.map((product) {
          return {
            'title': product.name ?? 'Sin nombre',
            'price': (product.price ?? 0).toInt(), 
            'qty': (product.quantity ?? 1).toInt(),
            'porPagar': order.porPagar
          };
        }).toList() ??
        [];

    int _subtotal = data.fold(
        0,
        (sum, item) =>
            sum + ((item['price'] as int) * (item['qty'] as int)));

    int _deliveryPrice = (order.deliveryPrice ?? 0).toInt();
    int _total = _subtotal + _deliveryPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Imprimir',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.redAccent,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[index];
                final totalItem = (item['price'] as int) * (item['qty'] as int);
                
                return ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['title'].toString(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      item['porPagar'] == true ? Text('POR PAGAR', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.red),) : Text('PAGADO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.green),)
                    ],
                  ),
                  subtitle: Text(
                    '${f.format(item['price'])} X ${item['qty']}',
                    style: const TextStyle(color: Colors.black),
                  ),
                  trailing: SizedBox(
                    width: 80,
                    child: Text(
                      f.format(totalItem),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.grey[200],
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Subtotal:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    Text(
                      f.format(_subtotal),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Delivery:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    Text(
                      f.format(_deliveryPrice),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    Text(
                      f.format(_total),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.print),
                  label: const Text('Imprimir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    // Navigator.push(
                    //     context, MaterialPageRoute(builder: (_) => PrintPage(data)));
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
