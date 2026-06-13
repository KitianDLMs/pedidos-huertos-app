import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/order.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/pages/client/trade/home/client_home_trade_controller.dart';
import 'package:pedidoshuertos/src/pages/client/trade/trade_home_page.dart';
import 'package:pedidoshuertos/src/providers/trade_provider.dart';

class ClientRatingTradePage extends StatefulWidget {
  final Order order;

  ClientRatingTradePage({required this.order});

  @override
  State<ClientRatingTradePage> createState() => _ClientRatingTradePageState();
}

class _ClientRatingTradePageState extends State<ClientRatingTradePage> {
  final TradeProvider tradeProvider = TradeProvider();
  final TextEditingController commentController = TextEditingController();
  int score = 5;
  bool isLoading = false;

  var storage = GetStorage().read('trade');
  void submitRating() async {
    var storage = GetStorage().read('trade');
    var userSession = GetStorage().read('user');
    if (commentController.text.isEmpty) {
      Get.snackbar('Error', 'Debes ingresar un comentario',
          backgroundColor: Colors.red, colorText: Colors.black);
      return;
    }

    try {
      setState(() => isLoading = true);

      Map<dynamic, dynamic> data = {
        'user': userSession,
        'score': score,
        'comment': commentController.text,
        'orderId': widget.order.id
      };
      ResponseApi response = await tradeProvider.createRating(storage.id, data);
      if (response.success == true) {
        Get.snackbar('Éxito', 'Calificación enviada correctamente',
            colorText: Colors.white, backgroundColor: Colors.green);
        final controller = Get.find<ClientHomeTradeController>();
        await controller.fetchRatings();
        Get.offAllNamed('/trades');
      } else {
        Get.snackbar(
            'Error', response.message ?? 'No se pudo enviar la calificación',
            colorText: Colors.black);
      }
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'Ocurrió un error inesperado');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(
          'Nueva Calificación',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.amber,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Califica tu experiencia con ${storage.name}',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Puntaje: $score ⭐',
                          style: TextStyle(color: Colors.black),
                        ),
                        Slider(
                          activeColor: Colors.blue,
                          value: score.toDouble(),
                          min: 1,
                          max: 5,
                          divisions: 4,
                          label: score.toString(),
                          onChanged: (value) {
                            setState(() {
                              score = value.toInt();
                            });
                          },
                        ),
                        TextField(
                          controller: commentController,
                          maxLines: 3,
                          maxLength: 35,
                          style: TextStyle(color: Colors.black),
                          decoration: InputDecoration(
                            labelText: 'Comentario (máx. 35 caracteres)',
                            border: OutlineInputBorder(),
                            labelStyle: TextStyle(color: Colors.black),
                          ),
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: submitRating,
                            child: Text(
                              'Enviar Calificación',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(12),
                  color: Colors.white,
                  child: Center(
                    child: storage.image != null &&
                            storage.image.toString().isNotEmpty
                        ? Image.network(
                            storage.image,
                            height: 60,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/img/repartidor.png',
                                height: 60,
                              );
                            },
                          )
                        : Image.asset(
                            'assets/img/repartidor.png',
                            height: 60,
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
