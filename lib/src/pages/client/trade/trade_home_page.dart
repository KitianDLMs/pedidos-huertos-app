import 'dart:io';
import 'dart:math';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_font_icons/flutter_font_icons.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:marquee/marquee.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/trade/trade_home_controller.dart';
import 'package:pedidoshuertos/src/utils/strings.dart';
import 'package:url_launcher/url_launcher.dart';

class TradeHomePage extends StatefulWidget {
  @override
  State<TradeHomePage> createState() => _TradeHomePageState();
}

class _TradeHomePageState extends State<TradeHomePage> {
  final TradeHomeController con = Get.put(TradeHomeController());

  @override
  Widget build(BuildContext context) {
    final userSession = User.fromJson(GetStorage().read('user') ?? {});

    return Scaffold(
      backgroundColor: Color(0xffF2F2F2),
      appBar: AppBar(
        backgroundColor: Color(0xffF2F2F2),
        title: Text(
          AppStrings.trades,
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () {
            con.signOut(context);
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: GestureDetector(
              onTap: () {
                if (userSession.id != null) {
                  Get.snackbar(
                      "Ya puedes realizar compras", '${userSession.email}',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                      duration: Duration(seconds: 2));
                } else {
                  Get.snackbar('¡Inicia sesión!',
                      'Es necesario que inicies sesión para poder realizar compras',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.redAccent,
                      colorText: Colors.white,
                      duration: Duration(seconds: 2));
                }
              },
              child: Icon(
                userSession.name != null && userSession.name!.isNotEmpty
                    ? Icons.person
                    : Icons.disabled_by_default,
                color: userSession.name != null && userSession.name!.isNotEmpty
                    ? Colors.green
                    : Colors.redAccent,
                size: 25,
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (con.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              color: Colors.black,
            ),
          );
        }
        if (con.trades.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.wifi_off,
                  color: Colors.grey[500],
                  size: 60,
                ),
                SizedBox(height: 16),
                Text(
                  AppStrings.withOutConneccion,
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: Text(
                            userSession.name != null &&
                                    userSession.name!.isNotEmpty
                                ? '${AppStrings.welcomeText}, ${userSession.name}'
                                : AppStrings.youNeedToLogin,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: SizedBox(
                    height: 160,
                    child: con.promotions.isEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/img/loading.gif',
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          )
                        : CarouselSlider(
                            options: CarouselOptions(
                                height: 160,
                                autoPlay: true,
                                enlargeCenterPage: true,
                                viewportFraction: 0.9,
                                aspectRatio: 16 / 9,
                                autoPlayInterval: Duration(seconds: 3),
                                initialPage:
                                    Random().nextInt(con.promotions.length)),
                            items: con.promotions.map<Widget>((promotion) {
                              return promotion.url == ''
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.asset(
                                        'assets/img/loading.gif',
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.network(
                                        promotion.url ?? '',
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    );
                            }).toList(),
                          ),
                  ),
                ),
                SizedBox(
                  height: Platform.isIOS
                      ? (MediaQuery.of(context).size.height <= 900
                          ? MediaQuery.of(context).size.height * 0.48
                          : MediaQuery.of(context).size.height * 0.46)
                      : min(MediaQuery.of(context).size.height * 0.55, 440),
                  child: PageView.builder(
                    itemCount: null,
                    physics: BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    controller: con.pageController,
                    itemBuilder: (context, index) {
                      final realIndex = index % con.trades.length;
                      final trade = con.trades[realIndex];
                      return GestureDetector(
                        onTap: () {
                          GetStorage().write('isOpen', trade.isOpen);
                          GetStorage().write('trade', trade);
                          GetStorage().write('initial_trade_page', index);
                          con.goToClientPage();
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white,
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(20)),
                                    child: trade.image != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Image.network(
                                              trade.image!,
                                              height: 300,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Image.asset(
                                              'assets/img/loading.gif',
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                            ),
                                          )),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    trade.name ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: Platform.isAndroid ? 30 : 30,
                                      color: Colors.black,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 10, right: 8),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 50, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: trade.isOpen!
                                                ? Colors.green
                                                : Colors.red,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            trade.isOpen!
                                                ? AppStrings.abierto
                                                : AppStrings.cerrado,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 5, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: trade.isOpen!
                                                ? Colors.red
                                                : Colors.green,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                trade.isOpen!
                                                    ? FontAwesome.lock
                                                    : FontAwesome.unlock,
                                                size: 20,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                trade.isOpen!
                                                    ? (trade.closingHours ??
                                                        '--:--')
                                                    : (trade.openingHours ??
                                                        '--:--'),
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [                                      
                                      ...List.generate(5, (index) {
                                        double avg = trade
                                            .averageRating();
                                        if (avg >= index + 1) {
                                          return Icon(Icons.star,
                                              color: Colors.amber, size: 20);
                                        } else if (avg > index &&
                                            avg < index + 1) {
                                          return Icon(Icons.star_half,
                                              color: Colors.amber, size: 20);
                                        } else {
                                          return Icon(Icons.star_border,
                                              color: Colors.amber, size: 20);
                                        }
                                      }),
                                      SizedBox(width: 8),
                                      Text(
                                        trade
                                            .averageRating()
                                            .toStringAsFixed(1),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: Platform.isIOS ? 100 : 50,
              left: 50,
              right: 50,
              child: GestureDetector(
                onTap: () {
                  if (userSession.name != null) {
                    con.signOut(context);
                  } else {
                    Get.offNamedUntil('/home-tutorial', (route) => false);
                  }
                },
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/img/repartidor.png',
                        height: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        userSession.name != null
                            ? AppStrings.salir
                            : AppStrings.login,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: Platform.isIOS ? 50 : 0,
              left: 0,
              right: 0,
              child: Container(
                height: 20,
                color: Colors.amber,
                child: Marquee(
                  text: AppStrings.deliveryMarquee,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  scrollAxis: Axis.horizontal,
                  blankSpace: 60.0,
                  velocity: 40.0,
                  pauseAfterRound: Duration(seconds: 0),
                  startPadding: 10.0,
                  accelerationDuration: Duration(seconds: 1),
                  accelerationCurve: Curves.linear,
                  decelerationDuration: Duration(milliseconds: 500),
                  decelerationCurve: Curves.easeOut,
                ),
              ),
            ),
            Positioned(
              bottom: Platform.isIOS ? 16 : 22,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  AppStrings.echnelapp,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSocialButton({required IconData icon, required String url}) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          Fluttertoast.showToast(msg: 'No se pudo abrir el enlace');
        }
      },
      child: CircleAvatar(
        radius: 22,
        backgroundColor: Colors.black,
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
