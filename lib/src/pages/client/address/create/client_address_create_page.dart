import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'client_address_create_controller.dart';

class ClientAddressCreatePage extends StatelessWidget {
  final ClientAddressCreateController con =
      Get.put(ClientAddressCreateController());
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _backgroundCover(context),
          _boxForm(context),
          _textNewAddress(context),
          _iconBack(),
        ],
      ),
    );
  }

  Widget _iconBack() {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(left: 15),
        child: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 30,
          ),
        ),
      ),
    );
  }

  Widget _backgroundCover(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.35,
    );
  }

  Widget _boxForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        margin: EdgeInsets.only(
          top: MediaQuery.of(context).size.height * 0.3,
          left: 50,
          right: 50,
        ),
        decoration: const BoxDecoration(
            color: Colors.white,        
            borderRadius: BorderRadius.all(Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _textYourInfo(),
              _addressTypeDropdown(),
              Obx(() {
                if (con.selectedAddressType.value == 'empresa') {
                  return Column(
                    children: [
                      _neighborhoodDropdown(),
                      _companyDropdown(),
                    ],
                  );
                } else if (con.selectedAddressType.value == 'personal') {
                  return Column(
                    children: [
                      _neighborhoodDropdown(),
                      _streetDropdown(),
                      _numberDropdown(),
                    ],
                  );
                } else {
                  return const SizedBox.shrink();
                }
              }),
              const SizedBox(height: 80),
              _buttonCreate(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addressTypeDropdown() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: Theme(
        data: Theme.of(Get.context!).copyWith(
          inputDecorationTheme: const InputDecorationTheme(
            errorStyle: TextStyle(color: Colors.red),
          ),
        ),
        child: DropdownButtonFormField<String>(
          style: const TextStyle(color: Colors.black),
          decoration: const InputDecoration(
            labelText: 'Tipo de dirección',
            labelStyle: TextStyle(color: Colors.black),
            prefixIcon: Icon(Icons.business, color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
          value: con.selectedAddressType.value.isEmpty
              ? null
              : con.selectedAddressType.value,
          items: const [
            DropdownMenuItem(value: 'personal', child: Text('Personal', style: TextStyle(color: Colors.black))),
            DropdownMenuItem(value: 'empresa', child: Text('Empresa', style: TextStyle(color: Colors.black))),
          ],
          onChanged: (value) {
            con.selectedAddressType.value = value ?? '';
            if (value == 'empresa') {
              if (con.selectedNeighborhood.value.isNotEmpty) {
                con.loadCompaniesByNeighborhood(con.selectedNeighborhood.value);
              }
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor, selecciona el tipo de dirección.';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _companyDropdown() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
        child: DropdownButtonFormField<String>(
          style: TextStyle(color: Colors.black),
          decoration: const InputDecoration(
            labelText: 'Empresa',
            labelStyle: TextStyle(color: Colors.black),
            prefixIcon: Icon(Icons.apartment, color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
          value: con.selectedCompany.value.isEmpty
              ? null
              : con.selectedCompany.value,
          items: con.companies.map<DropdownMenuItem<String>>((company) {
            return DropdownMenuItem<String>(
              value: company,
              child: Text(company),
            );
          }).toList(),
          onChanged: (value) {
            con.selectedCompany.value = value ?? '';
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor, selecciona una empresa.';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _numberDropdown() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
        child: Theme(
          data: Theme.of(Get.context!).copyWith(
            canvasColor: Colors.white,
            brightness: Brightness.light,
            inputDecorationTheme: const InputDecorationTheme(
              errorStyle:
                  TextStyle(color: Colors.red),
            ),
          ),
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Número',
              prefixIcon: Icon(Icons.numbers, color: Colors.black),
              labelStyle: TextStyle(color: Colors.black),
              hintStyle: TextStyle(color: Colors.black),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
            ),
            dropdownColor: Colors.white,
            style: const TextStyle(color: Colors.black),
            value: con.selectedNumero.value.isEmpty
                ? null
                : con.selectedNumero.value,
            items: con.numeros.map<DropdownMenuItem<String>>((numero) {
              return DropdownMenuItem<String>(
                value: '$numero',
                child: Text(
                  '$numero',
                  style: const TextStyle(color: Colors.black),
                ),
              );
            }).toList(),
            onChanged: con.onNumberSelected,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor, selecciona un número.';
              }
              return null;
            },
          ),
        ),
      ),
    );
  }

  Widget _neighborhoodDropdown() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
        child: Theme(
          data: Theme.of(Get.context!).copyWith(
            inputDecorationTheme: const InputDecorationTheme(
              errorStyle: TextStyle(color: Colors.red),
            ),
          ),
          child: DropdownButtonFormField<String>(                        
            decoration: const InputDecoration(            
              labelText: 'Localidad',
              prefixIcon: Icon(Icons.location_city, color: Colors.black),
              labelStyle: TextStyle(color: Colors.black),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
            ),
            style: const TextStyle(color: Colors.black),
            value: con.selectedNeighborhood.value.isEmpty
                ? null
                : con.selectedNeighborhood.value,
            items:
                con.neighborhoods.map<DropdownMenuItem<String>>((neighborhood) {
              return DropdownMenuItem<String>(                
                value: neighborhood['name'],
                child: Text(neighborhood['name'] ?? '', style: TextStyle(color: Colors.black),),
              );
            }).toList(),
            onChanged: (value) {
              con.onNeighborhoodSelected(value);

              if (con.selectedAddressType.value == 'empresa' && value != null) {                
                con.loadCompaniesByNeighborhood(value);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor, selecciona un barrio.';
              }
              return null;
            },
          ),
        ),
      ),
    );
  }

  Widget _streetDropdown() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
        child: Theme(
          data: Theme.of(Get.context!).copyWith(
            inputDecorationTheme: const InputDecorationTheme(
              errorStyle: TextStyle(color: Colors.red),
            ),
          ),
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Calle',
              prefixIcon: Icon(Icons.location_on, color: Colors.black),
              labelStyle: TextStyle(color: Colors.black),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black),
              ),
            ),
            style: const TextStyle(color: Colors.black),
            value: con.selectedStreet.value.isEmpty
                ? null
                : con.selectedStreet.value,
            items: con.streets.map<DropdownMenuItem<String>>((street) {
              return DropdownMenuItem<String>(
                value: street,
                child: Text(street),
              );
            }).toList(),
            onChanged: con.onStreetSelected,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor, selecciona una calle.';
              }
              return null;
            },
          ),
        ),
      ),
    );
  }

  Widget _buttonCreate(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: MaterialButton(
        splashColor: Colors.transparent,
        minWidth: double.infinity,
        height: 40,
        color: Colors.amber,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: const Text(
          'CREAR DIRECCIÓN',
          style: TextStyle(
            color: Colors.black,
          ),
        ),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            con.createAddress();
          }
        },
      ),
    );
  }

  Widget _textNewAddress(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 15),
        alignment: Alignment.topCenter,
        child: const Column(
          children: [
            Icon(Icons.location_on, size: 100),
            Text(
              'NUEVA DIRECCIÓN',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textYourInfo() {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(top: 40, bottom: 30),
      child: const Text(
        'INGRESA ESTA INFORMACIÓN',
        style: TextStyle(
          color: Colors.black,
        ),
      ),
    );
  }
}
