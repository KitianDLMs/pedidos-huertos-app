import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/material.dart';
import 'package:pedidoshuertos/src/models/product.dart';

Widget buildStockIndicator(Product product) {
  final int stock = product.stock ?? 0;

  if (stock <= 0) {
    return Row(
      children: const [
        Icon(FontAwesomeIcons.circleXmark, size: 16, color: Colors.red),
        SizedBox(width: 4),
        Text('Agotado', style: TextStyle(fontSize: 12, color: Colors.red)),
      ],
    );
  } else if (stock < 10) {
    return Row(
      children: const [
        Icon(FontAwesomeIcons.triangleExclamation, size: 16, color: Colors.orange),
        SizedBox(width: 4),
        Text('¡Últimos!', style: TextStyle(fontSize: 12, color: Colors.orange)),
      ],
    );
  } else {
    return Row(
      children: const [
        Icon(FontAwesomeIcons.circleCheck, size: 16, color: Colors.green),
        SizedBox(width: 4),
        Text('Disponible', style: TextStyle(fontSize: 12, color: Colors.green)),
      ],
    );
  }
}
