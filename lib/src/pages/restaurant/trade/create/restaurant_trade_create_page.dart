import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/pages/restaurant/trade/create/restaurant_trade_create_controller.dart';

class RestaurantTradeCreatePage extends StatelessWidget {
  RestaurantTradeCreateController con =
      Get.put(RestaurantTradeCreateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _backgroundCover(context),
          _boxForm(context),
          _textNewTrade(context),
        ],
      ),
    );
  }

  Widget _backgroundCover(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.35,
      color: Colors.amber,
    );
  }

  Widget _boxForm(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      margin: EdgeInsets.only(
          top: MediaQuery.of(context).size.height * 0.3, left: 50, right: 50),
      decoration: BoxDecoration(color: Colors.white, boxShadow: <BoxShadow>[
        BoxShadow(
            color: Colors.black54, blurRadius: 15, offset: Offset(0, 0.75))
      ]),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _textYourInfo(),
            _textFieldName(),
            _textFieldAddress(),
            _textFieldWhatsapp(),
            _textFieldFacebook(),
            _textFieldInstagram(),
            _textFieldMPToken(),
            _textFieldDescription(),
            _textFieldImageUrl(),
            _neighborhoodDropdown(),
            _buttonCreate(context),
          ],
        ),
      ),
    );
  }

  Widget _textFieldMPToken() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.mercadoPagoACTK,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
            hintText: 'Mercado Pago', prefixIcon: Icon(Icons.payment)),
      ),
    );
  }

  Widget _textFieldInstagram() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.tradeInstagram,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
            hintText: 'Instagram', prefixIcon: Icon(Icons.social_distance)),
      ),
    );
  }

  Widget _textFieldFacebook() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.tradeFacebookController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
            hintText: 'Facebook', prefixIcon: Icon(Icons.social_distance)),
      ),
    );
  }

  Widget _textFieldWhatsapp() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.tradeWsp,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
            hintText: 'Whatsapp', prefixIcon: Icon(Icons.social_distance)),
      ),
    );
  }

  Widget _textFieldAddress() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(      
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),    
        controller: con.addressController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          hintText: 'Dirección',          
          prefixIcon: Icon(Icons.location_city)),
      ),
    );
  }

  Widget _textFieldName() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(        
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),      
        controller: con.nameController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(          
            hintText: 'Nombre', prefixIcon: Icon(Icons.business)),
      ),
    );
  }

  Widget _textFieldDescription() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.descriptionController,
        keyboardType: TextInputType.text,
        maxLines: 3,
        decoration: InputDecoration(
            hintText: 'Descripcion',
            prefixIcon: Icon(Icons.description)),
      ),
    );
  }

    Widget _textFieldImageUrl() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),  
        controller: con.imageUrlController,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          hintText: 'URL de la Imagen',
          prefixIcon: Icon(Icons.link),
        ),
      ),
    );
  }

  Widget _buttonCreate(BuildContext context) {
    return Container(      
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: ElevatedButton(        
          onPressed: () {
            con.createTrade();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
              padding: EdgeInsets.symmetric(vertical: 15)),
          child: Text(
            'CREAR COMERCIO',
            style: TextStyle(color: Colors.black),
          )),
    );
  }

  Widget _textNewTrade(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: EdgeInsets.only(top: 15),
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            Icon(Icons.business, size: 100),
            Text(
              'NUEVO COMERCIO',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
            ),
          ],
        ),
      ),
    );
  }

  Widget _neighborhoodDropdown() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        child: SizedBox(
          width: double.infinity,
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Localidad',
              prefixIcon: Icon(Icons.location_city),
            ),
            value: con.selectedNeighborhood.value.isEmpty
                ? null
                : con.selectedNeighborhood.value,
            items:
                con.neighborhoods.map<DropdownMenuItem<String>>((neighborhood) {
              return DropdownMenuItem<String>(
                value: neighborhood['name'],
                child: Text(neighborhood['name'] ?? ''),
              );
            }).toList(),
            onChanged: con.onNeighborhoodSelected,
          ),
        ),
      ),
    );
  }


  Widget _textYourInfo() {
    return Container(
      margin: EdgeInsets.only(top: 40, bottom: 30),
      child: Text(
        'INGRESA ESTA INFORMACION',
        style: TextStyle(
          color: Colors.black,
        ),
      ),
    );
  }
}
