import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneNumberField extends StatefulWidget {
  @override
  _PhoneNumberFieldState createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  final TextEditingController _controller = TextEditingController(text: "+569");

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      style: TextStyle(color: Colors.black),
      obscureText: false,
      cursorColor: Colors.black,
      keyboardType: TextInputType.number, // Solo teclado numérico
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly, // Solo números
        LengthLimitingTextInputFormatter(11), // Máximo "+569XXXXXXXX" (11 caracteres)
        _PhoneNumberFormatter(), // Formato personalizado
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
      ),
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!newValue.text.startsWith("+569")) {
      return oldValue;
    }
    if (newValue.text.length > 11) {
      return oldValue;
    }
    return newValue;
  }
}
