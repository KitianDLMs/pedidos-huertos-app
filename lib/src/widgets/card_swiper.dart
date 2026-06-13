import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/trade..dart';

import 'package:pedidoshuertos/src/pages/client/trade/trade_home_controller.dart';

class CardSwiper extends StatelessWidget {
  final List<Trade> trades;

  const CardSwiper({super.key, required this.trades});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final TradeHomeController con = Get.find();

    return Container(      
      width: double.infinity,
      height: size.height * 0.6,
      decoration: BoxDecoration(
        color: Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Swiper(
        itemCount: trades.length,
        layout: SwiperLayout.STACK,
        itemWidth: size.width * 0.8,
        itemHeight: size.height * 0.6,
        itemBuilder: (_, int index) {
          final trade = trades[index];

          return GestureDetector(
            onTap: () {
              if (trade.isOpen ?? false) {
                GetStorage().write('trade', trade);
                con.goToClientPage();              
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: trade.image != null
                  ? FadeInImage(
                      placeholder: AssetImage('assets/img/no-image.jpg'),
                      image: NetworkImage(trade.image!),                      
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
