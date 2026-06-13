import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/pages/register/register_controller.dart';
import 'package:pedidoshuertos/src/widgets/labels.dart';
import 'package:pedidoshuertos/src/widgets/logo.dart';
import 'package:url_launcher/url_launcher.dart';

class RegisterPage extends StatelessWidget {
  final Uri _termsAndConditionsUrl = Uri.parse(Environment.TERMS);

  Future<void> _launchTermsAndConditions() async {
    if (!await launchUrl(_termsAndConditionsUrl)) {
      throw 'No se pudo abrir el enlace $_termsAndConditionsUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF2F2F2),
      appBar: AppBar(
        backgroundColor: Color(0xffF2F2F2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () {
            Get.offAllNamed('/login');
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Logo(
                  titulo: 'Registro',
                ),
                _Form(),
                Labels(
                  ruta: 'login',
                  titulo: '¿Ya tienes una cuenta?',
                  subTitulo: '¡Ingresa ahora!',
                ),
                GestureDetector(
                  onTap: _launchTermsAndConditions,
                  child: const Text(
                    'Términos y condiciones de uso',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  @override
  __FormState createState() => __FormState();
}

class __FormState extends State<_Form> {
  final RegisterController con = Get.put(RegisterController());
  final nameCtrl = TextEditingController();
  final lastnameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 40),
      padding: EdgeInsets.symmetric(horizontal: 50),
      child: Column(
        children: <Widget>[
          _buildTextField(
            obscureText: false,
            onSuffixPressed: null,
            suffixIcon: null,
            controller: con.nameController,
            icon: Icons.perm_identity,
            hintText: ' Nombre',
            isPassword: false,
            keyboardType: TextInputType.text,
          ),
          SizedBox(
            height: 10,
          ),
          _buildTextField(
            keyboardType: TextInputType.text,
            obscureText: false,
            onSuffixPressed: null,
            suffixIcon: null,
            controller: con.lastnameController,
            icon: Icons.person_outline,
            hintText: ' Apellido',
            isPassword: false,
          ),
          SizedBox(
            height: 10,
          ),
          TextField(
            maxLength: 60,
            controller: con.emailController,
            style: TextStyle(color: Colors.black),
            obscureText: false,
            cursorColor: Colors.black,
            keyboardType: TextInputType.emailAddress,           
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.email_outlined, color: Colors.black),
              hintText: 'Correo',
              hintStyle: TextStyle(color: Colors.black54),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blue, width: 2.0),
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
              ),
              counterStyle: const TextStyle(color: Colors.black)
            ),
          ),      
          SizedBox(
            height: 10,
          ),
          TextField(
            controller: con.phoneController,
            style: TextStyle(color: Colors.black),
            obscureText: false,
            cursorColor: Colors.black,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.phone, color: Colors.black),
              hintText: 'Teléfono',
              hintStyle: TextStyle(color: Colors.black54),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blue, width: 2.0),
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
              ),
              counterStyle: const TextStyle(color: Colors.black)
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Obx(() => _buildTextField(
                keyboardType: TextInputType.text,
                controller: con.passwordController,
                icon: Icons.lock_outline,
                hintText: ' Contraseña',
                isPassword: true,
                obscureText: con.isPasswordHidden.value,
                onSuffixPressed: () => con.togglePasswordVisibility(),
                suffixIcon: con.isPasswordHidden.value
                    ? Icons.visibility_off
                    : Icons.visibility,
              )),
          SizedBox(
            height: 10,
          ),
          Obx(() => _buildTextField(
                keyboardType: TextInputType.text,
                controller: con.confirmPasswordController,
                icon: Icons.lock_outline,
                hintText: ' Confirmar Contraseña',
                isPassword: true,
                obscureText: con.isConfirmPasswordHidden.value,
                onSuffixPressed: () => con.toggleConfirmPasswordVisibility(),
                suffixIcon: con.isConfirmPasswordHidden.value
                    ? Icons.visibility_off
                    : Icons.visibility,
              )),
          SizedBox(
            height: 10,
          ),
          MaterialButton(
            splashColor: Colors.transparent,
            minWidth: double.infinity,
            height: 40,
            color: Colors.blue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/img/repartidor.png',
                  height: 20,
                ),
                const SizedBox(width: 10),
                const Text(
                  "  Registrar",
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
              ],
            ),
            onPressed: () {
              con.register();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hintText,
    required bool isPassword,
    required bool obscureText,
    required TextInputType keyboardType,
    void Function()? onSuffixPressed,
    IconData? suffixIcon,
  }) {
    return TextField(
      maxLength: 20,
      controller: controller,
      style: TextStyle(color: Colors.black),
      obscureText: obscureText,
      cursorColor: Colors.black,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black),
        suffixIcon: onSuffixPressed != null
            ? IconButton(
                icon: Icon(suffixIcon),
                onPressed: onSuffixPressed,
              )
            : null,
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.black54),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue, width: 2.0),
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
        ),
        counterStyle: const TextStyle(color: Colors.black)
      ),
    );
  }
}
