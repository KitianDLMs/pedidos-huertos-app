import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/models/address.dart';
import 'package:pedidoshuertos/src/pages/client/address/list/client_address_list_controller.dart';
import 'package:pedidoshuertos/src/providers/noti_service.dart';
import 'package:pedidoshuertos/src/providers/socket_service.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';

class ClientAddressListPage extends StatefulWidget {
  @override
  State<ClientAddressListPage> createState() => _ClientAddressListPageState();
}

class _ClientAddressListPageState extends State<ClientAddressListPage> {
  ClientAddressListController con = Get.put(ClientAddressListController());
  String? selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    final socketService = Provider.of<SocketService>(context, listen: false);
    socketService.connect();
    socketService.socket.once('pago-realizado', _pagoRealizado);
    socketService.socket.on('pago-autorizado', _pagoAutorizado);
    socketService.socket.on('pago-in-process', _pagoInProcess);
    socketService.socket.on('pago-pending', _pagoPending);
    socketService.socket.on('pago-reembolsado', _pagoReembolsado);
    socketService.socket.on('pago-devuelto', _pagoDevuelto);
    socketService.socket.on('pago-rechazado', _pagoRechazado);
    socketService.socket.on('error-desconocido', _errorDesconocido);
  }

  @override
  void dispose() {
    GetStorage().remove('totalProducts');
    final ad = GetStorage().read('address');
    if (ad == null) {
    } else {
      GetStorage().remove('address');
    }
    super.dispose();
  }

  void _errorDesconocido(dynamic data) {
    NotiService().showNotification(
        id: 200,
        title: 'Error deconocido',
        body: 'Hubo un error desconocido en tu pago');
  }

  void _pagoRechazado(dynamic data) {
    NotiService().showNotification(
        id: 200, title: 'Pago Rechazado', body: 'Tu pago se rechazo');
  }

  void _pagoDevuelto(dynamic data) {
    NotiService().showNotification(
        id: 200, title: 'Pago Devuelto', body: 'Tu pago se devollvio');
  }

  void _pagoReembolsado(dynamic data) {
    NotiService().showNotification(
        id: 200, title: 'Pago Reembolsado', body: 'Tu pago se reembolso');
  }

  void _pagoPending(dynamic data) {
    NotiService().showNotification(
        id: 200,
        title: 'Pago Pendiente',
        body: 'Tu pago se autorizo correctamente');
  }

  void _pagoInProcess(dynamic data) {
    NotiService().showNotification(
        id: 200, title: 'Pago en proceso', body: 'Tu esta en proceso');
  }

  void _pagoAutorizado(dynamic data) {
    NotiService().showNotification(
        id: 200,
        title: 'Pago Autorizado',
        body: 'Tu pago se autorizo correctamente');
  }

  void _pagoRealizado(dynamic data) {
    NotiService().showNotification(
        id: 200,
        title: 'Pago realizado',
        body: 'Tu pedido está en preparación ✅');
    con.createOrder(Get.context!);
    con.goToAprovedPage(Get.context!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: _iconList(),
        ),
      ),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            GetStorage().remove('totalProducts');
            final ad = GetStorage().read('address');
            if (ad == null) {
              Get.back();
            } else {
              GetStorage().remove('address');
              Get.back();
            }
          },
        ),
        iconTheme: IconThemeData(color: Colors.black),
        title: Text(
          'Mis Direcciones',
          style: TextStyle(color: Colors.black),
        ),
        actions: [_iconAddressCreate()],
      ),
      body: GetBuilder<ClientAddressListController>(
          builder: (value) => Stack(
                children: [
                  _textSelectAddress(),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: _totalWithDelivery(),
                  ),
                  _listAddress(context)
                ],
              )),
    );
  }

  Widget _iconList() {
    return Container(
      margin: EdgeInsets.only(bottom: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _iconWithText(Icons.payment, 'MERCADO PAGO', () {
            var add = GetStorage().read('address');
            if (con.trade.isOpen == false) {
              Get.snackbar(
                'Comercio cerrado',
                'El comercio está cerrado. Intenta cuando esté abierto.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (con.user.id == null) {
              Get.snackbar(
                'Debes iniciar sesión',
                'Para realizar compras debes iniciar sesión.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (add == null) {
              Get.snackbar(
                'Debes seleccionar una dirección',
                'Por favor, selecciona una dirección.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (con.user.phone == null || con.user.phone!.length < 12) {
              Get.snackbar(
                'Número de teléfono requerido',
                'Por favor, añade tu número de teléfono en tu perfil.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            try {
              con.sendPayment(Get.context!);
            } catch (e) {
              print('Error en la solicitud: $e');
            }
          }),
          SizedBox(height: 20),
          _iconWithText(Icons.attach_money, 'POR PAGAR', () {
            var add = GetStorage().read('address');
            if (con.trade.isOpen == false) {
              Get.snackbar(
                'Comercio cerrado',
                'El comercio está cerrado. Intenta cuando esté abierto.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (con.user.id == null) {
              Get.snackbar(
                'Debes iniciar sesión',
                'Para realizar compras debes iniciar sesión.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (add == null) {
              Get.snackbar(
                'Debes seleccionar una dirección',
                'Por favor, selecciona una dirección.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }
            if (con.user.phone == null) {              
              Get.snackbar(
                'Número de teléfono requerido',
                'Por favor, añade tu número de teléfono en tu perfil.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            try {
              con.sendPaymentPorPagar(Get.context!);
            } catch (e) {
              print('Error en la solicitud: $e');
            }
          }),
          SizedBox(height: 20),
          _iconWithText(Icons.arrow_back_outlined, 'ATRAS', () {
            GetStorage().remove('totalProducts');
            final ad = GetStorage().read('address');
            if (ad == null) {
              Get.back();
            } else {
              GetStorage().remove('address');
              Get.back();
            }
          }),
        ],
      ),
    );
  }

  Widget _iconWithText(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30), color: Colors.blue[500]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Colors.black),
            SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listAddress(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 50),
      child: Obx(() {
        if (con.deliveryPrices.isEmpty) {
          return Center(
            child: CircularProgressIndicator(),
          );
        } else {
          return FutureBuilder(
            future: con.getAddress(),
            builder: (context, AsyncSnapshot<List<Address>> snapshot) {              
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (con.user.id == null || con.user.id == "") {}
              if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                final addresses = snapshot.data!;
                return ListView.builder(
                  itemCount: addresses.length,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  itemBuilder: (_, index) {
                    final address = addresses[index];
                    return _radioSelectorAddress(address, index);
                  },
                );
              } else {
                return con.user.id != null
                    ? Center(child: NoDataWidget(text: 'No hay direcciones'))
                    : _notLoggedInView();
              }
            },
          );
        }
      }),
    );
  }

  _radioSelectorAddress(Address address, int index) {
    double deliveryPrice = con.deliveryPrices[address.neighborhood] ?? 0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Radio<int>(
                toggleable: true,
                value: index,
                groupValue: con.radioValue.value,
                onChanged: con.handleRadioValueChange,
                activeColor: Colors.blue,
                fillColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.blue;
                    }
                    return Colors.black;
                  },
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${address.address ?? ''}${(address.number != null && address.number!.isNotEmpty && address.isCompany != true) ? ' #${address.number}' : ''}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '${address.neighborhood ?? ''} +\$${deliveryPrice.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  bool? confirmDelete = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text(
                          'Confirmar eliminación',
                          style: TextStyle(color: Colors.black),
                        ),
                        content: Text(
                          '¿Estás seguro de que deseas eliminar esta dirección?',
                          style: TextStyle(color: Colors.black),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(false);
                            },
                            child: Text('Cancelar',
                                style: TextStyle(color: Colors.black)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(true);
                            },
                            child: Text('Eliminar',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmDelete == true) {
                    var response = await con.deleteAddres(address.id);
                    if (response.statusCode == 200 ||
                        response.statusCode == 201) {
                      setState(() {});
                    } else {
                      Get.snackbar(
                        'Error',
                        'Hubo un error al eliminar la dirección.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _notLoggedInView() {
    return Padding(
      padding: const EdgeInsets.only(left: 40.0, right: 40.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.warning, color: Colors.red, size: 40),
            const SizedBox(height: 20),
            const Text(
              'No has iniciado sesión',
              style: TextStyle(fontSize: 18, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            MaterialButton(
              splashColor: Colors.transparent,
              minWidth: double.infinity,
              height: 40,
              color: Colors.blue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 10),
                  const Text(
                    "  Iniciar sesión",
                    style: TextStyle(color: Colors.white, fontSize: 17),
                  ),
                ],
              ),
              onPressed: () {
                Get.offNamedUntil('/home-tutorial', (route) => false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalWithDelivery() {
    double totalProducts = GetStorage().read('totalProducts') ?? 0;
    double delivery = 0;

    int? radioIndex = con.radioValue.value;
    if (con.addresses.isNotEmpty &&
        radioIndex != null &&
        radioIndex >= 0 &&
        radioIndex < con.addresses.length) {
      final selectedAddress = con.addresses[radioIndex];
      delivery = con.deliveryPrices[selectedAddress.neighborhood] ?? 0;
    }

    double totalFinal = totalProducts + delivery;
    GetStorage().write('totalFinal', totalFinal);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total a pagar (con envío):',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          Text(
              '\$${totalFinal % 1 == 0 ? totalFinal.toInt() : totalFinal.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              )),
        ],
      ),
    );
  }

  Widget _textSelectAddress() {
    return Container(
      margin: EdgeInsets.only(top: 30, left: 30),
      child: Text(
        'Elije donde recibir tu pedido',
        style: TextStyle(
            color: Colors.black, fontSize: 19, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _iconAddressCreate() {
    return IconButton(
        onPressed: () {
          if (con.user.id == null) {
            Get.snackbar(
              'Debes iniciar sesión',
              'Para agregar una dirección debes iniciar sesión.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            return;
          }
          con.goToAddressCreate();
        },
        icon: Icon(
          Icons.add,
          color: Colors.black,
        ));
  }
}
