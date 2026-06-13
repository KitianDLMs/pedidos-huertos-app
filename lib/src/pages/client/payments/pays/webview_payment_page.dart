import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class WebViewPaymentScreen extends StatefulWidget {
  final String paymentUrl;

  WebViewPaymentScreen({required this.paymentUrl});

  @override
  _WebViewPaymentScreenState createState() => _WebViewPaymentScreenState();
}

class _WebViewPaymentScreenState extends State<WebViewPaymentScreen> {
  late InAppWebViewController _webViewController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Procesando Pago")),
      body: InAppWebView(
        // initialUrlRequest: URLRequest(url: Uri.parse(widget.paymentUrl)),
        initialUrlRequest: URLRequest(url: WebUri(widget.paymentUrl)),
        onWebViewCreated: (controller) {
          _webViewController = controller;
        },
        onLoadStop: (controller, url) {
          if (url.toString().contains("payment-success")) {
            Navigator.pop(context); // Cierra la WebView
            _showPaymentStatus(context, "✅ Pago aprobado");
          } else if (url.toString().contains("payment-failure")) {
            Navigator.pop(context);
            _showPaymentStatus(context, "❌ Pago fallido");
          } else if (url.toString().contains("payment-pending")) {
            Navigator.pop(context);
            _showPaymentStatus(context, "⏳ Pago pendiente");
          }
        },
      ),
    );
  }

  void _showPaymentStatus(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
