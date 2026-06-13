import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/user.dart';

class MercadopagoProvider extends GetConnect {
  String url = '${Environment.API_URL}api/preferences/createPreferences';

  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  final bag = GetStorage().read('shopping_bag');

  Future<Response> create(dynamic bag) async {    
    Response response = await post(url, bag, headers: {      
      'Content-Type': 'application/json',
      'Authorization': userSession.token ?? ''
    });
    return response;
  }
}
