import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/profile/info/client_profile_info_page.dart';
import 'package:pedidoshuertos/src/pages/client/home/client_home_controller.dart';
import 'package:pedidoshuertos/src/pages/delivery/orders/list/delivery_orders_list_page.dart';
import 'package:pedidoshuertos/src/providers/noti_service.dart';
import 'package:pedidoshuertos/src/utils/custom_animated_bottom_bar.dart';

class DeliveryHomePage extends StatefulWidget {
  @override
  State<DeliveryHomePage> createState() => _DeliveryHomePageState();
}

class _DeliveryHomePageState extends State<DeliveryHomePage> {
  ClientHomeController con = Get.put(ClientHomeController());

  User userSession = User.fromJson(GetStorage().read('user') ?? {});

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SafeArea(child: _bottomBar()),
      body: Obx(() => IndexedStack(
            index: con.indexTab.value,
            children: [DeliveryOrdersListPage(), ClientProfileInfoPage()],
          )),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _bottomBar() {
    return Obx(() => CustomAnimatedBottomBar(
          containerHeight: 70,
          backgroundColor: Colors.amber,
          showElevation: true,
          itemCornerRadius: 24,
          curve: Curves.easeIn,
          selectedIndex: con.indexTab.value,
          onItemSelected: (index) => con.changeTab(index),
          items: [
            BottomNavyBarItem(
                icon: Icon(Icons.apps),
                title: Text('Pedidos'),
                activeColor: Colors.white,
                inactiveColor: Colors.black),
            BottomNavyBarItem(
                icon: Icon(Icons.person),
                title: Text('Perfil'),
                activeColor: Colors.white,
                inactiveColor: Colors.black),
          ],
        ));
  }
}
