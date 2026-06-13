import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/pages/client/profile/update/client_profile_update_controller.dart';

class ClientProfileUpdatePage extends StatelessWidget {
  final ClientProfileUpdateController con =
      Get.put(ClientProfileUpdateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffF2F2F2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      backgroundColor: const Color(0xffF2F2F2),
      body: Stack(
        children: [
          _boxForm(context),
          _imageUser(context),
        ],
      ),
    );
  }

  Widget _boxForm(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.60,
      margin: EdgeInsets.only(
        top: MediaQuery.of(context).size.height * 0.2,
        left: 50,
        right: 50,
      ),
      decoration: BoxDecoration(
        color: Color(0xffF2F2F2),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _textYourInfo(),
            _textFieldName(),
            _textFieldLastName(),
            _textFieldPhone(),
            _buttonUpdate(context),
          ],
        ),
      ),
    );
  }

  Widget _textFieldName() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: TextField(
        maxLength: 25,
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),
        controller: con.nameController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          hintText: 'Nombre',
          prefixIcon: const Icon(Icons.person),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _textFieldLastName() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: TextField(
        maxLength: 30,
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.black),
        controller: con.lastnameController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          hintText: 'Apellido',
          prefixIcon: const Icon(Icons.person_outline),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _textFieldPhone() {    
    if (!con.phoneController.text.startsWith('+569')) {
      con.phoneController.text = '+569';
      con.phoneController.selection = TextSelection.fromPosition(
        TextPosition(offset: con.phoneController.text.length),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: TextField(
        cursorColor: Colors.black,
        style: const TextStyle(color: Colors.black),
        controller: con.phoneController,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            const prefix = '+569';

            if (!newValue.text.startsWith(prefix)) {
              return oldValue;
            }

            final onlyNumbers = newValue.text.substring(prefix.length);
            if (!RegExp(r'^\d*$').hasMatch(onlyNumbers)) {
              return oldValue;
            }

            if (newValue.text.length > 12) {
              return oldValue;
            }

            return newValue;
          }),
        ],
        decoration: InputDecoration(
          hintText: 'Teléfono',
          prefixIcon: const Icon(Icons.phone),
          counterText: '',
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buttonUpdate(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: MaterialButton(
        splashColor: Colors.transparent,
        minWidth: double.infinity,
        height: 40,
        color: Colors.amber,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 10),
            const Text(
              "  ACTUALIZAR",
              style: TextStyle(color: Colors.black, fontSize: 17),
            ),
          ],
        ),
        onPressed: () {
          final phone = con.phoneController.text;

          if (phone.length < 12) {
            Get.snackbar(
              'Número incompleto',
              'Debes ingresar un número completo con 8 dígitos después del +569',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.redAccent,
              colorText: Colors.white,
            );
            return;
          }
          con.updateInfo(context);
        },
      ),
    );
  }

  Widget _imageUser(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        alignment: Alignment.topCenter,
        child: GetBuilder<ClientProfileUpdateController>(
          builder: (value) => CircleAvatar(
            backgroundImage: con.imageFile != null
                ? FileImage(con.imageFile!)
                : con.user.image != null
                    ? NetworkImage(con.user.image!)
                    : const AssetImage('assets/img/user_profile.png')
                        as ImageProvider,
            radius: 60,
            backgroundColor: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _textYourInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 40, bottom: 30),
      child: const Text(
        'INGRESA ESTA INFORMACIÓN',
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  final String prefix = '+569';

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Si el nuevo valor no comienza con el prefijo, restablecerlo
    if (!newValue.text.startsWith(prefix)) {
      return oldValue;
    }

    // Limitar a 12 caracteres (4 del prefijo + 8 del número)
    if (newValue.text.length > prefix.length + 8) {
      return oldValue;
    }

    return newValue;
  }
}
