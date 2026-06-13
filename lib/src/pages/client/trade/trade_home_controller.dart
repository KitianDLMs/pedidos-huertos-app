import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/trade..dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/home/client_home_page.dart';
import 'package:pedidoshuertos/src/providers/trade_provider.dart';
import 'package:pedidoshuertos/src/providers/users_provider.dart';
import 'package:pedidoshuertos/src/utils/strings.dart';

class TradeHomeController extends GetxController {
  var trades = <Trade>[].obs;
  var promotions = [].obs;
  var isLoading = false.obs;

  var initialPage = 0.obs;
  late PageController pageController;

  TradeProvider tradeProvider = TradeProvider();
  UsersProvider usersProvider = UsersProvider();
  User user = User.fromJson(GetStorage().read('user') ?? {});

  TradeHomeController() {
    fetchTrades();
    fetchPromotions();
    int? storedPage = GetStorage().read('initial_trade_page');
    int randomPage = (trades.isNotEmpty) ? Random().nextInt(trades.length) : 0;
    initialPage.value = storedPage ?? randomPage;
    pageController = PageController(
      viewportFraction: 0.8,
      initialPage: initialPage.value,
    );
  }

  void fetchTrades() async {
    isLoading.value = true;
    try {
      var result = await tradeProvider.getAll();
      for (var trade in result) {        
        var ratings = trade.ratings;
        if (ratings != null && ratings.isNotEmpty) {
          double promedio = ratings
                  .map((r) => r['score'] as int)
                  .reduce((a, b) => a + b) /
              ratings.length;          
        } else {          
        }
      }
      result.sort((a, b) => b.averageRating().compareTo(a.averageRating()));
      trades.value = result;
    } catch (e) {
      print('Error al obtener los trades: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void fetchPromotions() async {
    isLoading.value = true;
    try {
      var result = await tradeProvider.getPromotions();
      promotions.value = result;
    } catch (e) {
      print('Error al obtener los trades: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void goToClientPage() {
    Get.off(() => ClientHomePage());
  }

  void goToLoginPage() {
    Get.offNamedUntil('/home-tutorial', (route) => false);
  }

  void signOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return user.id != null
            ? AlertDialog(
                title: Text(AppStrings.signOut,
                    style: TextStyle(color: Colors.black)),
                content: Text(AppStrings.signOutMessage,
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
                    onPressed: () {
                      usersProvider.updatToOffline(user.id!);
                      GetStorage().erase();
                      goToLoginPage();
                    },
                    child: Text('Cerrar sesión',
                        style: TextStyle(color: Colors.red)),
                  ),
                ],
              )
            : AlertDialog(
                title: Text('Salir de Pedidos Huertos',
                    style: TextStyle(color: Colors.black)),
                content: Text('¿Estás seguro de que deseas salir?',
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
                    onPressed: () {
                      goToLoginPage();
                    },
                    child: Text('Salir', style: TextStyle(color: Colors.red)),
                  ),
                ],
              );
      },
    );
  }
}
