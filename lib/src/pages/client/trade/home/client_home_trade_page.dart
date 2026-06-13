import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/rating.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/trade/home/client_home_trade_controller.dart';
import 'package:pedidoshuertos/src/utils/strings.dart';

class ClientHomeTradePage extends StatelessWidget {
  ClientHomeTradeController con = Get.put(ClientHomeTradeController());

  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  var tradestorage = GetStorage().read('trade');
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final lastRatings = con.ratings.reversed.take(5).toList();
      final averageScore = con.ratings.isNotEmpty
          ? con.ratings
                  .map((r) => (r as Rating).score)
                  .reduce((a, b) => a + b) /
              con.ratings.length
          : 0.0;
      Color getRatingColor(double score) {
        if (score >= 5) return Colors.green;
        if (score >= 4) return Colors.teal;
        if (score >= 3) return Colors.lightGreen;
        if (score >= 2) return Colors.yellow;
        return Colors.red;
      }

      if (con.isLoading.value) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.black,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            ),
          ),
        );
      }

      if (con.trade.value == null) {
        return Scaffold(
          body: Center(child: Text('No se pudo cargar el trade')),
        );
      }

      String imageUrl = con.trade.value!.image ?? '';
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.white,
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              imageUrl.isNotEmpty
                  ? Image.network(imageUrl,
                      fit: BoxFit.cover, width: double.infinity)
                  : Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: Center(
                          child:
                              Icon(Icons.image, size: 50, color: Colors.white)),
                    ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          con.isOpen.value
                              ? AppStrings.abierto
                              : AppStrings.cerrado,
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                        Switch(
                          value: con.isOpen.value,
                          activeColor:
                              con.isOpen.value ? Colors.green : Colors.red,
                          inactiveThumbColor:
                              con.isOpen.value ? Colors.green : Colors.red,
                          onChanged: null,
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${con.trade.value!.name}',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    ),
                    SizedBox(height: 8),
                    Text(
                      con.trade.value!.description,
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    SizedBox(height: 8),
                    Text(
                      con.trade.value!.address!,
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.abre,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black),
                              ),
                              Text(
                                con.trade.value!.openingHours ??
                                    AppStrings.unavailable,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black),
                              ),
                              SizedBox(height: 8),
                              Text(
                                AppStrings.cierra,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black),
                              ),
                              Text(
                                con.trade.value!.closingHours ??
                                    AppStrings.unavailable,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16),
                        Container(
                          height: 100,
                          width: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                getRatingColor(averageScore).withOpacity(0.2),
                            border: Border.all(
                                color: getRatingColor(averageScore), width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: getRatingColor(averageScore)
                                    .withOpacity(0.2),
                                blurRadius: 6,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle,
                                  color: getRatingColor(averageScore),
                                  size: 24),
                              SizedBox(height: 4),
                              Text(
                                'CALIFICACIÓN',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontSize: 8,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Calificaciones",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Obx(() {
                      if (con.ratings.isEmpty) {
                        return Center(
                          child: Text("Aún no hay calificaciones",
                              style: TextStyle(color: Colors.black)),
                        );
                      }
                      final lastRatings = con.ratings.reversed.take(5).toList();
                      final averageScore = con.ratings.isNotEmpty
                          ? con.ratings
                                  .map((r) => (r as Rating).score)
                                  .reduce((a, b) => a + b) /
                              con.ratings.length
                          : 0.0;
                      Color getRatingColor(double score) {
                        if (score >= 5) return Colors.green;
                        if (score >= 4) return Colors.teal;
                        if (score >= 3) return Colors.lightGreen;
                        if (score >= 2) return Colors.yellow;
                        return Colors.red;
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Promedio de calificación: ${averageScore.toStringAsFixed(1)} ⭐",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black),
                          ),
                          SizedBox(height: 8),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: lastRatings.length,
                            itemBuilder: (context, index) {
                              final rating = lastRatings[index] as Rating;
                              return Card(
                                margin: EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 0),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            child: Text(
                                              (rating.user.name?.isNotEmpty ??
                                                      false)
                                                  ? rating.user.name![0]
                                                      .toUpperCase()
                                                  : "?",
                                              style: TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                rating.user.name!,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                rating.comment,
                                                style: TextStyle(
                                                    color: Colors.black),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),                                      
                                      Row(
                                        children: [
                                          Icon(Icons.star,
                                              color: Colors.amber, size: 18),
                                          SizedBox(width: 4),
                                          Text(
                                            "${rating.score}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          if (userSession.id != null &&
                                              rating.user.id == userSession.id)
                                            IconButton(
                                              icon: Icon(Icons.delete,
                                                  color: Colors.red),
                                              onPressed: () async {
                                                bool? confirm =
                                                    await showDialog(
                                                  context: context,
                                                  builder: (ctx) => AlertDialog(
                                                    title: Text(
                                                        "Eliminar calificación",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.black)),
                                                    content: Text(
                                                        "¿Estás seguro que deseas eliminar esta calificación?",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.black)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                ctx, false),
                                                        child: Text("Cancelar",
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black)),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                ctx, true),
                                                        child: Text("Eliminar",
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .red)),
                                                      ),
                                                    ],
                                                  ),
                                                );

                                                if (confirm == true) {
                                                  await con.deleteRating(
                                                      tradestorage.id,
                                                      rating.id!);
                                                  Get.snackbar(
                                                    "Éxito",
                                                    "Calificación eliminada",
                                                    backgroundColor:
                                                        Colors.green,
                                                    colorText: Colors.white,
                                                  );
                                                }
                                              },
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        ],
                      );
                    })
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
