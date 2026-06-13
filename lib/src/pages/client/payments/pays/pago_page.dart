import 'package:flutter/material.dart';
import 'package:pedidoshuertos/src/providers/noti_service.dart';
import 'package:provider/provider.dart';

import '../../../../providers/socket_service.dart';

class PagoPage extends StatefulWidget {
  final String url;
  const PagoPage({Key? key, required this.url}) : super(key: key);

  @override
  State<PagoPage> createState() => _PagoPageState();
}

class _PagoPageState extends State<PagoPage> {

  @override
  void initState() {
    super.initState();    
    
  }

  void _pagoRealizado(dynamic data) {
    NotiService().showNotification(
        id: 200,
        title: 'Pago realizado!',
        body: 'Tu pago se realizo correctamente');
    
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ChangeNotifierProvider(create: (_) => SocketService()),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Pago Page"),
        ),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Página de pago",
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {                    
                  },
                  child: const Text("Consultar estado de pago"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
