import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/pages/restaurant/trade/home/reataurant_home_trade_controller.dart';

class RestaurantHomeTradePage extends StatelessWidget {
  RestaurantHomeTradeController con = Get.put(RestaurantHomeTradeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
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
                          con.isOpen.value ? 'Abierto' : 'Cerrado',
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                        Switch(
                          value: con.isOpen.value,
                          activeColor: Colors.green,
                          inactiveThumbColor: Colors.red,
                          onChanged: (bool value) {
                            con.isOpen.value = value;
                            con.updateHours();
                          },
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
                    Text(
                      'Abre:',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    TextField(
                      controller: con.openingHoursController,
                      style: TextStyle(color: Colors.black),
                      readOnly: true,
                      onTap: () async {
                        TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                timePickerTheme: TimePickerThemeData(
                                  backgroundColor: Colors.white,
                                  dialTextColor:
                                      Colors.black,
                                  hourMinuteTextColor:
                                      Colors.black,
                                  entryModeIconColor:
                                      Colors.black,
                                ),
                                textButtonTheme: TextButtonThemeData(
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        Colors.black,
                                  ),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (picked != null) {
                          final formatted =
                              picked.hour.toString().padLeft(2, '0') +
                                  ':' +
                                  picked.minute.toString().padLeft(2, '0');
                          con.openingHoursController.text = formatted;
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'HH:mm',
                        hintStyle: TextStyle(color: Colors.black54),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Cierra:',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    TextField(
                      controller: con.closingHoursController,
                      style: TextStyle(color: Colors.black),
                      readOnly: true,
                      onTap: () async {
                        TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                timePickerTheme: TimePickerThemeData(
                                  backgroundColor: Colors.white,
                                  dialTextColor:
                                      Colors.black,
                                  hourMinuteTextColor:
                                      Colors.black,
                                  entryModeIconColor:
                                      Colors.black,
                                ),
                                textButtonTheme: TextButtonThemeData(
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        Colors.black,
                                  ),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (picked != null) {
                          final formatted =
                              picked.hour.toString().padLeft(2, '0') +
                                  ':' +
                                  picked.minute.toString().padLeft(2, '0');
                          con.closingHoursController.text = formatted;
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'HH:mm',
                        hintStyle: TextStyle(color: Colors.black54),
                      ),
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    Center(
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber),
                          onPressed: con.updateHours,
                          child: Text(
                            'Actualizar',
                            style: TextStyle(color: Colors.black),
                          )),
                    )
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
