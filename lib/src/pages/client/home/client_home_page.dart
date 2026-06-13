import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/orders/list/client_orders_list_page.dart';
import 'package:pedidoshuertos/src/pages/client/profile/info/client_profile_info_page.dart';
import 'package:pedidoshuertos/src/pages/client/home/client_home_controller.dart';
import 'package:pedidoshuertos/src/pages/client/products/list/client_products_list_page.dart';
import 'package:pedidoshuertos/src/pages/client/trade/home/client_home_trade_page.dart';
import 'package:pedidoshuertos/src/providers/socket_service.dart';
import 'package:pedidoshuertos/src/utils/custom_animated_bottom_bar.dart';
import 'package:flutter_font_icons/flutter_font_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientHomePage extends StatefulWidget {
  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  ClientHomeController con = Get.put(ClientHomeController());
  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  var trade = GetStorage().read('trade');
  var token = GetStorage().read('token');

  @override
  void initState() {
    super.initState();
    final socketService = Provider.of<SocketService>(context, listen: false);
    socketService.connect();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => SocketService())],
      child: Scaffold(
          bottomNavigationBar: SafeArea(child: _bottomBar()),
          body: Obx(() => IndexedStack(
                index: con.indexTab.value,
                children: [
                  ClientHomeTradePage(),
                  ClientProductsListPage(),
                  ClientOrdersListPage(),
                  ClientProfileInfoPage(),
                ],
              )),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: _socialMediaIcons()),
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
                icon: Icon(Icons.store),
                title: Text('Tienda'),
                activeColor: Colors.white,
                inactiveColor: Colors.black),
            BottomNavyBarItem(
                icon: Icon(Icons.apps),
                title: Text('Productos'),
                activeColor: Colors.white,
                inactiveColor: Colors.black),
            BottomNavyBarItem(
                icon: Icon(Icons.list),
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

  Widget _socialMediaIcons() {
    var fbMic = Uri.parse('${trade.tradeFacebook ?? ''}');
    var igMic = Uri.parse('${trade.tradeInstagram ?? ''}');
    var wsMic = Uri.parse('${trade.tradeWsp ?? ''}');
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _animatedImageButton(
              imagePath: trade.image, onPressed: () => con.goToTrade()),
          _animatedIconButton(
            icon: FontAwesome.facebook,
            color: Colors.blue,
            onPressed: () => _launchUrl(fbMic),
          ),
          _animatedIconButton(
            icon: FontAwesome.instagram,
            color: Colors.purple,
            onPressed: () => _launchUrl(igMic),
          ),
          _animatedIconButton(
            icon: FontAwesome.whatsapp,
            color: Colors.green,
            onPressed: () => _launchUrl(wsMic),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(Uri url) async {
    await launchUrl(url);
  }

  Widget _animatedImageButton({
    required String imagePath,
    required VoidCallback onPressed,
  }) {
    double _scale = 1.0;

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTapDown: (_) {
            setState(() => _scale = 0.9);
          },
          onTapUp: (_) {
            setState(() => _scale = 1.0);
            onPressed();
          },
          onTapCancel: () {
            setState(() => _scale = 1.0);
          },
          child: AnimatedScale(
            scale: _scale,
            duration: Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imagePath.isNotEmpty
                  ? FadeInImage.assetNetwork(
                      placeholder: 'assets/img/placeholder.png',
                      image: imagePath,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      imageErrorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.error,
                          size: 40,
                          color: Colors.red,
                        );
                      },
                      placeholderErrorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                    )
                  : Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _animatedIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    double _scale = 1.0;

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTapDown: (_) {
            setState(() => _scale = 0.9);
          },
          onTapUp: (_) {
            setState(() => _scale = 1.0);
            onPressed();
          },
          onTapCancel: () {
            setState(() => _scale = 1.0);
          },
          child: AnimatedScale(
            scale: _scale,
            duration: Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
        );
      },
    );
  }
}
