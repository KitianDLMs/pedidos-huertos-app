import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:pedidoshuertos/src/providers/socket_service.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/providers/localnotification/local_notification.dart';
import 'package:pedidoshuertos/src/providers/push_notifications_provider.dart';
import 'package:pedidoshuertos/src/providers/noti_service.dart';
import 'package:pedidoshuertos/src/pages/client/address/create/client_address_create_page.dart';
import 'package:pedidoshuertos/src/pages/client/address/list/client_address_list_page.dart';
import 'package:pedidoshuertos/src/pages/client/home-tutorial/client_home_tutorial_page.dart';
import 'package:pedidoshuertos/src/pages/client/home/client_home_page.dart';
import 'package:pedidoshuertos/src/pages/client/orders/create/client_orders_create_page.dart';
import 'package:pedidoshuertos/src/pages/client/orders/detail/client_orders_detail_page.dart';
import 'package:pedidoshuertos/src/pages/client/products/list/client_products_list_page.dart';
import 'package:pedidoshuertos/src/pages/client/profile/update/client_profile_update_page.dart';
import 'package:pedidoshuertos/src/pages/client/trade/trade_home_page.dart';
import 'package:pedidoshuertos/src/pages/delivery/home/delivery_home_page.dart';
import 'package:pedidoshuertos/src/pages/delivery/orders/detail/delivery_orders_detail_page.dart';
import 'package:pedidoshuertos/src/pages/delivery/orders/list/delivery_orders_list_page.dart';
import 'package:pedidoshuertos/src/pages/home/home_page.dart';
import 'package:pedidoshuertos/src/pages/login/login_page.dart';
import 'package:pedidoshuertos/src/pages/register/register_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/categories/create/restaurant_categories_create_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/home/restaurant_home_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/detail/restaurant_orders_detail_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/orders/list/restaurant_orders_list_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/create/restaurant_products_create_page.dart';
import 'package:pedidoshuertos/src/pages/restaurant/products/list/restaurant_products_list_page.dart';
import 'package:pedidoshuertos/src/pages/roles/roles_page.dart';
import 'package:pedidoshuertos/src/utils/strings.dart';

User userSession = User.fromJson(GetStorage().read('user') ?? {});

void main() async {
  await GetStorage.init();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();  
  await PushNotificationsProvider.initializeApp();
  await LocalNotification.initializeLocalNotifications();
  NotiService().initNotification();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MultiProvider(
      child: PedidosHuertosApp(),
      providers: [        
        ChangeNotifierProvider(create: (_) => PushNotificationsProvider()),
        ChangeNotifierProvider(create: (_) => SocketService())
      ],
    ),
  );
}

class PedidosHuertosApp extends StatefulWidget {
  const PedidosHuertosApp() : super();

  @override
  State<PedidosHuertosApp> createState() => _MyAppState();
}

class _MyAppState extends State<PedidosHuertosApp> {
  @override
  void initState() {
    super.initState(); 
    PushNotificationsProvider.messageStream.listen((message) {      
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      initialRoute: userSession.id != null
          ? userSession.roles!.length > 1
              ? '/roles'
              : '/trades'
          : '/home-tutorial',
      getPages: [
        GetPage(name: '/', page: () => LoginPage()),
        GetPage(name: '/home-tutorial', page: () => ClientHomeTutorialPage()),
        GetPage(name: '/trades', page: () => TradeHomePage()),
        GetPage(name: '/register', page: () => RegisterPage()),
        GetPage(name: '/home', page: () => HomePage()),
        GetPage(name: '/roles', page: () => RolesPage()),
        GetPage(
            name: '/client/address/list', page: () => ClientAddressListPage()),
        GetPage(
            name: '/client/address/create',
            page: () => ClientAddressCreatePage()),
        GetPage(
            name: '/client/address/list', page: () => ClientAddressListPage()),
        GetPage(name: '/client/home', page: () => ClientHomePage()),
        GetPage(
            name: '/client/orders/create',
            page: () => ClientOrdersCreatePage()),
        GetPage(
            name: '/client/orders/detail',
            page: () => ClientOrdersDetailPage()),
        GetPage(
            name: '/client/products/list',
            page: () => ClientProductsListPage()),
        GetPage(
            name: '/client/profile/info', page: () => ClientProductsListPage()),
        GetPage(
            name: '/client/profile/update',
            page: () => ClientProfileUpdatePage()),
        GetPage(
            name: '/delivery/orders/list',
            page: () => DeliveryOrdersListPage()),
        GetPage(name: '/delivery/home', page: () => DeliveryHomePage()),
        GetPage(
            name: '/delivery/orders/detail',
            page: () => DeliveryOrdersDetailPage()),
        GetPage(
            name: '/restaurant/orders/detail',
            page: () => RestaurantOrdersDetailPage()),
        GetPage(
            name: '/restaurant/orders/list',
            page: () => RestaurantOrdersListPage()),
        GetPage(name: '/restaurant/home', page: () => RestaurantHomePage()),
        GetPage(
            name: '/restaurant/products/list',
            page: () => RestaurantProductsListPage()),
        GetPage(
            name: '/restaurant/products/create',
            page: () => RestaurantProductsCreatePage()),
        GetPage(
            name: '/restaurant/category/create',
            page: () => RestaurantCategoriesCreatePage()),
      ],
      theme: ThemeData(
        primaryColor: const Color(0xffF2F2F2),
        colorScheme: const ColorScheme(
            primary: Color(0xffF2F2F2),
            secondary: Colors.black,
            brightness: Brightness.light,
            onPrimary: Colors.grey,
            surface: Colors.white,
            onSurface: Colors.grey,
            error: Colors.grey,
            onError: Colors.grey,
            onSecondary: Colors.grey),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Colors.black,
          selectionColor: Colors.black26,
          selectionHandleColor: Colors.black,
        ),
      ),
      navigatorKey: Get.key,
    );
  }
}
