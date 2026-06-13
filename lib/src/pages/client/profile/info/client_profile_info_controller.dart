import 'dart:io';

import 'package:pedidoshuertos/src/providers/google_signin_service.dart';
import 'package:pedidoshuertos/src/providers/users_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/user.dart';

class ClientProfileInfoController extends GetxController {
  var user = User.fromJson(GetStorage().read('user') ?? {}).obs;

  UsersProvider usersProvider = UsersProvider();

  @override
  void onInit() {
    super.onInit();
    GetStorage().listenKey('user', (value) {
      if (value != null) {
        user.value = User.fromJson(value);
      } else {
        user.value = User();
      }
    });
  }

  void loadUser() {
    user.value = User.fromJson(GetStorage().read('user') ?? {});
  }

  void signOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return user.value.id != null
            ? AlertDialog(
                title: Text('Cerrar sesión',
                    style: TextStyle(color: Colors.black)),
                content: Text('¿Estás seguro de que deseas cerrar sesión?',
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
                      final google = GetStorage().read('google');
                      await usersProvider.updatToOffline(user.value.id!);
                      final initialTradePage = GetStorage().read('initial_trade_page');
                      await GetStorage().erase();
                      if (initialTradePage != null) {
                        await GetStorage().write('initial_trade_page', initialTradePage);
                      }
                      google != null || google != ""
                          ? GetStorage().remove('google')
                          : null;
                      google != null || google != ""
                          ? GoogleSignInService.signOut()
                          : null;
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
                    onPressed: () =>
                        Navigator.of(context).pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      GetStorage().remove('initial_trade_page');      
                      goToLoginPage();
                    },
                    child: Text('Salir', style: TextStyle(color: Colors.red)),
                  ),
                ],
              );
      },
    );
  }

  void goToLoginPage() {
    Get.offNamedUntil('/home-tutorial', (route) => false);
  }

  void goToProfileUpdate() {
    Get.toNamed('/client/profile/update');
  }

  void delete(BuildContext context) async {
    showAlertDialog(context);    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('¡Usuario Eliminado!'),
      duration: Duration(seconds: 6),
    ));
    return;
  }

  void goToRoles() {
    Get.offNamedUntil('/roles', (route) => false);
  }

  void goToTrade() {
    Get.offNamedUntil('/trades', (route) => false);
  }

  Future<bool?> showAlertDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirmar eliminación',
            style: TextStyle(color: Colors.black),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar tu cuenta?',
            style: TextStyle(color: Colors.black),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.black),
              ),
            ),
            TextButton(
              onPressed: () async {
                GetStorage().erase();
                var respo = await usersProvider.deleteUser(user.value.id);                
                Get.snackbar('Éxito', 'cuenta eliminada correctamente', backgroundColor: Colors.green.withOpacity(0.8),
                colorText: Colors.white,);
                Get.offAllNamed('/home-tutorial');
              },
              child: Text(
                'Eliminar',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
