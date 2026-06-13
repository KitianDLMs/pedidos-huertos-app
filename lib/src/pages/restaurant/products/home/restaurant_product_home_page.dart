import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class RestaurantProductHomePage extends StatelessWidget {
  const RestaurantProductHomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F2F2),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: Colors.amber.withOpacity(0.2),
            child: Icon(Icons.store_mall_directory,
                size: 48, color: Colors.amber[800]),
          ),
          const SizedBox(height: 18),
          Text(
            'Gestión de Tienda',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.amber[800],
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Administra tus categorías y productos de forma sencilla',
            style: TextStyle(
              fontSize: 15,
              color: Colors.black,
              fontWeight: FontWeight.bold
            ),
          ),
          const SizedBox(height: 32),
          _carouselButton(
            icon: Icons.category,
            text: 'Crear Categoría',
            color: Colors.amber,
            onTap: () => Get.toNamed('/restaurant/category/create'),
          ),          
          const SizedBox(height: 20),
          _carouselButton(
            icon: Icons.add_box,
            text: 'Crear Producto',
            color: Colors.blue,
            onTap: () => Get.toNamed('/restaurant/products/create'),
          ),
          const SizedBox(height: 20),
          _carouselButton(
            icon: Icons.list_alt,
            text: 'Ver Productos',
            color: Colors.green,
            onTap: () => Get.toNamed('/restaurant/products/list'),
          ),
        ],
      ),
    );
  }

  Widget _carouselButton({
    required IconData icon,
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: color.withOpacity(0.15),
        child: Container(
          constraints: BoxConstraints(minHeight: 100),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
