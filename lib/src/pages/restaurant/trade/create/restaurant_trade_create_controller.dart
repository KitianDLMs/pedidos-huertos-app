import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/trade..dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/restaurant/home/restaurant_home_page.dart';
import 'package:pedidoshuertos/src/providers/address_provider.dart';
import 'package:pedidoshuertos/src/providers/trade_provider.dart';

class RestaurantTradeCreateController extends GetxController {
  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  AddressProvider addressProvider = AddressProvider();
  var selectedNeighborhood = ''.obs;
  var neighborhoods = [].obs;
  var numeros = [].obs;
  var streets = [].obs;
  var selectedStreet = ''.obs;
  var selectedNumero = ''.obs;

  TextEditingController neighborhoodController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController imageUrlController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController tradeFacebookController = TextEditingController();
  TextEditingController tradeInstagram = TextEditingController();
  TextEditingController tradeWsp = TextEditingController();
  TextEditingController mercadoPagoACTK = TextEditingController();

  TradeProvider tradeProvider = TradeProvider();

  @override
  void onInit() {
    super.onInit();
    loadNeighborhoods();
  }

  Future<void> loadNeighborhoods() async {
    try {
      Response response = await addressProvider.getNeighborhoodsFromApi();
      if (response.statusCode == 200) {
        var data = response.body;
        if (data is List) {
          neighborhoods.value = data;
        }
      } else {
        Get.snackbar('Error', 'No se pudieron cargar los barrios desde la API');
      }
    } catch (e) {
      Get.snackbar('Error', 'Error al obtener los barrios: $e');
    }
  }

  void createTrade() async {
    String name = nameController.text;
    String description = descriptionController.text;
    String url = imageUrlController.text;
    String address = addressController.text;
    String facebook = tradeFacebookController.text;
    String whatsapp = tradeWsp.text;
    String instagram = tradeInstagram.text;
    String token = mercadoPagoACTK.text;
    var neighborhoodEco = selectedNeighborhood;

    if (name.isNotEmpty && description.isNotEmpty) {
      Trade trade = Trade(
          name: name,
          description: description,
          userId: userSession.id,
          image: url,
          address: address,
          tradeFacebook: facebook,
          tradeInstagram: instagram,
          tradeWsp: whatsapp,
          neighborhood: neighborhoodEco.string,
          mercadoPagoACTK: token);

      var result = await tradeProvider.create(trade);
      int statusCode = result['statusCode'];
      ResponseApi responseApi = result['responseApi'];
      print(responseApi.data);
      
      if ((statusCode == 200 || statusCode == 201) ||
          responseApi.success == true) {          
        Get.snackbar('Proceso terminado', 'Comercio creado correctamente');
        clearForm();        
      }
    } else {
      Get.snackbar('Formulario no valido',
          'Ingresa todos los campos para crear el comercio');
    }
  }

  void onNeighborhoodSelected(String? value) {
    selectedNeighborhood.value = value!;
    neighborhoodController.text = value;
    streets.value = neighborhoods
        .firstWhere((neighborhood) => neighborhood['name'] == value)['streets'];
    numeros.value = neighborhoods
        .firstWhere((neighborhood) => neighborhood['name'] == value)['numero'];
    selectedStreet.value = '';
    selectedNumero.value = '';
  }

  void clearForm() {
    nameController.text = '';
    descriptionController.text = '';
  }
}
