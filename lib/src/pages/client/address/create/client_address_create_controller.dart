import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/address.dart';
import 'package:pedidoshuertos/src/models/response_api.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/pages/client/address/list/client_address_list_controller.dart';
import 'package:pedidoshuertos/src/providers/address_provider.dart';

class ClientAddressCreateController extends GetxController {
  TextEditingController addressController = TextEditingController();
  TextEditingController neighborhoodController = TextEditingController();
  TextEditingController numberController = TextEditingController();
  var neighborhoods = [].obs;
  var streets = [].obs;
  var selectedNeighborhood = ''.obs;
  var selectedStreet = ''.obs;
  var numeros = [].obs;
  var selectedNumero = ''.obs;

  var neighborhoodPrice = 0.0.obs;
  var selectedAddressType = ''.obs;
  var companies = <String>[].obs;
  var selectedCompany = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // loadCompanies();
    loadNeighborhoods();
  }

  double latRefPoint = 0;
  double lngRefPoint = 0;

  User user = User.fromJson(GetStorage().read('user') ?? {});

  AddressProvider addressProvider = AddressProvider();

  ClientAddressListController clientAddressListController = Get.find();

  void loadCompaniesByNeighborhood(String neighborhoodId) async {
    try {
      final response = await addressProvider.getNeighborhoodsFromApi();

      if (response.statusCode == 200) {
        final List data = response.body;

        final neighborhood = data.firstWhere(
          (n) => n['id'] == neighborhoodId || n['name'] == neighborhoodId,
          orElse: () => null,
        );

        if (neighborhood != null && neighborhood['companies'] != null) {
          companies.value = List<String>.from(neighborhood['companies']);
        } else {
          companies.clear();
        }
      }
    } catch (e) {
      companies.clear();
      Get.snackbar('Error', 'No se pudieron cargar las empresas');
    }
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

  void onNeighborhoodSelected(String? value) {
    selectedNeighborhood.value = value!;
    neighborhoodController.text = value;

    // Cargar calles y números
    streets.value =
        neighborhoods.firstWhere((n) => n['name'] == value)['streets'];
    numeros.value =
        neighborhoods.firstWhere((n) => n['name'] == value)['numero'];
    selectedStreet.value = '';
    selectedNumero.value = '';

    // ✅ Guardamos el precio de la localidad
    final neighborhood =
        neighborhoods.firstWhere((n) => n['name'] == value, orElse: () => null);
    if (neighborhood != null && neighborhood['price'] != null) {
      neighborhoodPrice.value = neighborhood['price'].toDouble();
    } else {
      neighborhoodPrice.value = 0.0;
    }
  }

  void onStreetSelected(String? value) {
    selectedStreet.value = value!;
  }

  void onNumberSelected(String? value) {
    selectedNumero.value = value!;
    numberController.text = value;
  }

  void createAddress() async {
    if (selectedAddressType.value == 'personal') {
      _createPersonalAddress();
    } else if (selectedAddressType.value == 'empresa') {
      _createCompanyAddress();
    }
  }

  void _createPersonalAddress() async {
    String addressName = selectedStreet.value;
    String neighborhood = neighborhoodController.text;
    String numero = numberController.text;

    if (isValidForm(addressName, neighborhood)) {
      Address address = Address(
        address: addressName,
        neighborhood: neighborhood,
        number: selectedNumero.value,
        idUser: user.id,
      );

      ResponseApi responseApi = await addressProvider.create(address);
      _handleResponse(responseApi, address);
    }
  }

  void _createCompanyAddress() async {
    if (selectedCompany.value.isEmpty) {
      Get.snackbar('Formulario no válido', 'Debes seleccionar una empresa');
      return;
    }

    Address address = Address(
      address: selectedCompany.value,
      neighborhood: neighborhoodController.text,
      number: '',
      idUser: user.id,
      isCompany: true,
      lat: 0,
      lng: 0,
    );    
    ResponseApi responseApi = await addressProvider.create(address);
    _handleResponse(responseApi, address);
  }

  void _handleResponse(ResponseApi responseApi, Address address) {
    if (responseApi.success == true) {
      Fluttertoast.showToast(
          msg: responseApi.message ?? '', toastLength: Toast.LENGTH_LONG);
      address.id = responseApi.data;
      clientAddressListController.update();
      Get.back();
    } else {
      Get.snackbar(
        'Error',
        responseApi.message ?? 'Error al crear la dirección',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // void goToAprovedAddressList(BuildContext context) {
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (BuildContext context) => ()),
  //   );
  // }

  bool isValidForm(String address, String neighborhood) {
    if (address.isEmpty) {
      Get.snackbar('Formulario no valido', 'Ingresa el nombre de la direccion');
      return false;
    }
    if (neighborhood.isEmpty) {
      Get.snackbar('Formulario no valido', 'Ingresa el nombre del barrio');
      return false;
    }

    return true;
  }
}
