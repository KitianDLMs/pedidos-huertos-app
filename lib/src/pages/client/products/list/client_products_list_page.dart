import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/models/category.dart';
import 'package:pedidoshuertos/src/models/product.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:pedidoshuertos/src/utils/label.dart';
import 'package:pedidoshuertos/src/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pedidoshuertos/src/pages/client/products/list/client_products_list_controller.dart';

class ClientProductsListPage extends StatefulWidget {
  @override
  State<ClientProductsListPage> createState() => _ClientProductsListPageState();
}

class _ClientProductsListPageState extends State<ClientProductsListPage> {
  ClientProductsListController con = Get.put(ClientProductsListController());
  User userSession = User.fromJson(GetStorage().read('user') ?? {});
  bool lista = true;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (con.isLoading.value) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.black,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            ),
          ),
        );
      }

      return DefaultTabController(
        length: con.categories.length,
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(115),
            child: AppBar(
              flexibleSpace: Container(
                margin: EdgeInsets.only(top: 15),
                alignment: Alignment.topCenter,
                child: Wrap(
                  direction: Axis.horizontal,
                  children: [_textFieldSearch(context), _iconShoppingBag()],
                ),
              ),
              bottom: TabBar(
                isScrollable: true,
                indicatorColor: Colors.amber,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey[600],
                tabs: List<Widget>.generate(con.categories.length, (index) {
                  return Tab(
                    child: Text(con.categories[index].name ?? ''),
                  );
                }),
              ),
            ),
          ),
          body: _buildBody(),
        ),
      );
    });
  }

  Widget _buildBody() {
    if (lista) {
      return TabBarView(
        children: con.categories.map((Category category) {
          return FutureBuilder(
            future: con.getProducts(category.id ?? '1', con.productName.value),
            builder: (context, AsyncSnapshot<List<Product>> snapshot) {
              if (snapshot.hasData) {
                if (snapshot.data!.isNotEmpty) {
                  return ListView.builder(
                    itemCount: snapshot.data?.length ?? 0,
                    itemBuilder: (_, index) {
                      return _cardProduct(context, snapshot.data![index]);
                    },
                  );
                } else {
                  return NoDataWidget(text: 'No hay productos');
                }
              } else {
                return Center(
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                  ),
                );
              }
            },
          );
        }).toList(),
      );
    } else {
      return TabBarView(
        children: con.categories.map((Category category) {
          return FutureBuilder(
            future: con.getProducts(category.id ?? '1', con.productName.value),
            builder: (context, AsyncSnapshot<List<Product>> snapshot) {
              if (snapshot.hasData) {
                if (snapshot.data!.isNotEmpty) {
                  return ListView.builder(
                    itemCount: snapshot.data?.length ?? 0,
                    itemBuilder: (_, index) {                      
                    },
                  );
                } else {
                  return NoDataWidget(text: 'No hay productos');
                }
              } else {
                return Center(
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                  ),
                );
              }
            },
          );
        }).toList(),
      );
    }
  }

  Widget _iconShoppingBag() {
    return SafeArea(
      child: Container(
        margin: EdgeInsets.only(left: 10),
        child: Obx(() {
          return con.items.value > 0
              ? Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (userSession.id == null) {
                          Get.snackbar('Inicia sesión',
                              'Debes iniciar sesión para continuar');
                        }
                        con.goToOrderCreate();
                      },
                      icon: Icon(
                        Icons.shopping_bag_outlined,
                        size: 33,
                        color: Colors.black,
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 12,
                      child: Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        child: Text(
                          '${con.items.value}',
                          style: TextStyle(fontSize: 12, color: Colors.black),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                        ),
                      ),
                    ),
                  ],
                )
              : IconButton(
                  onPressed: () {          
                    con.goToOrderCreate();                    
                  },
                  icon: Icon(
                    Icons.shopping_bag_outlined,
                    size: 30,
                    color: Colors.black,
                  ),
                );
        }),
      ),
    );
  }

  Widget _textFieldSearch(BuildContext context) {
    return SafeArea(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.75,
        child: TextField(
          cursorColor: Colors.black,
          onChanged: con.onChangeText,
          style: TextStyle(color: Colors.black),
          decoration: InputDecoration(
              hintText: 'Buscar producto',
              suffixIcon: Icon(Icons.search, color: Colors.black),
              hintStyle: TextStyle(fontSize: 17, color: Colors.black),
              fillColor: Colors.white,
              filled: true,
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.black)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.black)),
              contentPadding: EdgeInsets.all(15)),
        ),
      ),
    );
  }

  Widget _cardProductGrid(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () => con.openBottomSheet(context, product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5),
          ],
        ),
        padding: EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    FadeInImage(
                      image: product.image1 != null
                          ? NetworkImage(product.image1!)
                          : AssetImage('assets/img/no-image.png')
                              as ImageProvider,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: AssetImage('assets/img/no-image.png'),
                    ),
                    if (product.stock! <= 0)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'AGOTADO',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(
              product.name ?? '',
              style: TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '\$${product.price.toString()}',
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardProduct(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () => con.openBottomSheet(context, product),
      child: Container(
        margin: EdgeInsets.only(top: 15, left: 20, right: 20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (product.onClearance == true)
                            Container(
                              width: 30,
                              height: 5,
                              margin: EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          if (product.onPromotion == true)
                            Container(
                              width: 30,
                              height: 5,
                              margin: EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          if (product.onSale == true)
                            Container(
                              width: 30,
                              height: 5,
                              margin: EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        product.name ?? '',
                        style: TextStyle(color: Colors.black),
                      ),
                      SizedBox(height: 5),
                      Text(
                        product.description ?? '',
                        maxLines: 2,
                        style: TextStyle(fontSize: 13, color: Colors.black),
                      ),
                      SizedBox(height: 15),
                      Text(
                        '\$${product.price! % 1 == 0 ? product.price?.toInt() : product.price}',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  children: [
                    Container(
                      height: 70,
                      width: 60,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: FadeInImage(
                              image: product.image1 != null
                                  ? NetworkImage(product.image1!)
                                  : AssetImage('assets/img/no-image.png')
                                      as ImageProvider,
                              fit: BoxFit.cover,
                              fadeInDuration: Duration(milliseconds: 50),
                              placeholder:
                                  AssetImage('assets/img/no-image.png'),
                            ),
                          ),
                          if (product.stock! <= 0)
                            Positioned(
                              top: 8,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'AGOTADO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 8,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    buildStockIndicator(product),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Divider(
              height: 1,
              color: Colors.grey[300],
              indent: 0,
              endIndent: 0,
            )
          ],
        ),
      ),
    );
  }
}
