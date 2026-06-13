import 'dart:convert';

Product productFromJson(String str) => Product.fromJson(json.decode(str));
String productToJson(Product data) => json.encode(data.toJson());

class Product {
  bool? onSale;
  bool? onPromotion;
  bool? onClearance;
  String? id;
  String? name;
  String? tradeId;
  String? description;
  String? image1;
  String? image2;
  String? image3;
  String? idCategory;
  double? price;
  int? quantity;
  int? stock;
  List<Option>? options;
  String? _cartKey;

  Product({
    this.onSale,
    this.onPromotion,
    this.onClearance,
    this.id,
    this.name,
    this.tradeId,
    this.description,
    this.image1,
    this.image2,
    this.image3,
    this.idCategory,
    this.price,
    this.quantity,
    this.stock,
    this.options,
  });

  String get cartKey {
    if (_cartKey != null) return _cartKey!;

    final base = id ?? '';
    if (options == null || options!.isEmpty) return base;

    final parts = options!.map((o) {
      final itemNames = o.items.map((i) => i.name).toList()..sort();
      return '${o.name}:${itemNames.join("|")}';
    }).toList()
      ..sort();

    return '$base-${parts.join(",")}';
  }

  /// Getter calculado para identificar productos en el carrito
  set cartKey(String value) {
    _cartKey = value;
  }

  String buildCartKey() {
    final optionsKey = options != null && options!.isNotEmpty
        ? options!.map((o) => o.items.map((i) => i.name).join(',')).join(';')
        : '';
    return '$id-$optionsKey';
  }

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        onSale: json["onSale"],
        onPromotion: json["onPromotion"],
        onClearance: json["onClearance"],
        id: json["id"] ?? json["_id"],
        name: json["name"],
        tradeId: json["tradeId"],
        description: json["description"],
        image1: json["image1"],
        image2: json["image2"],
        image3: json["image3"],
        idCategory: json["id_category"],
        price: json["price"] != null && json["price"] is num
            ? (json["price"] as num).toDouble()
            : 0,
        quantity: json["quantity"],
        stock: json["stock"] ?? 0,
        options: json["options"] != null
            ? List<Option>.from(json["options"].map((x) => Option.fromJson(x)))
            : [],
      );

  static List<Product> fromJsonList(List<dynamic> jsonList) =>
      jsonList.map((item) => Product.fromJson(item)).toList();

  Map<String, dynamic> toJson() => {
        "onSale": onSale,
        "onPromotion": onPromotion,
        "onClearance": onClearance,
        "id": id,
        "name": name,
        "tradeId": tradeId,
        "description": description,
        "image1": image1,
        "image2": image2,
        "image3": image3,
        "id_category": idCategory,
        "price": price != null && price! % 1 == 0 ? price!.toInt() : price,
        "quantity": quantity,
        "stock": stock,
        'options': options?.map((o) => o.toJson()).toList()
      };

  Product copyWith({
    bool? onSale,
    bool? onPromotion,
    bool? onClearance,
    String? id,
    String? name,
    String? tradeId,
    String? description,
    String? image1,
    String? image2,
    String? image3,
    String? idCategory,
    double? price,
    int? quantity,
    int? stock,
    List<Option>? options,
  }) {
    return Product(
      onSale: onSale ?? this.onSale,
      onPromotion: onPromotion ?? this.onPromotion,
      onClearance: onClearance ?? this.onClearance,
      id: id ?? this.id,
      name: name ?? this.name,
      tradeId: tradeId ?? this.tradeId,
      description: description ?? this.description,
      image1: image1 ?? this.image1,
      image2: image2 ?? this.image2,
      image3: image3 ?? this.image3,
      idCategory: idCategory ?? this.idCategory,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      stock: stock ?? this.stock,
      options: options ?? this.options,
    );
  }

  static List<Product> fromJsonListSafe(List<dynamic> jsonList) {
    return jsonList
        .where((item) => item != null && item is Map<String, dynamic>)
        .map((item) {
          try {
            return Product.fromJson(item as Map<String, dynamic>);
          } catch (e) {
            print("Error al deserializar producto: $e");
            return null;
          }
        })
        .where((product) => product != null)
        .cast<Product>()
        .toList();
  }
}

class Option {
  String name;
  bool required;
  bool multiple;
  int maxSelections;
  List<OptionItem> items;

  Option({
    required this.name,
    this.required = false,
    this.multiple = true,
    this.maxSelections = 0,
    this.items = const [],
  });

  factory Option.fromJson(Map<String, dynamic> json) => Option(
        name: json["name"],
        required: json["required"] ?? false,
        multiple: json["multiple"] ?? true,
        maxSelections: json["maxSelections"] ?? 0,
        items: (json['items'] as List<dynamic>)
            .map((i) => OptionItem.fromJson(i))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "required": required,
        "multiple": multiple,
        "maxSelections": maxSelections,        
        "items": items.map((i) => i.toJson()).toList(),
      };
}

class OptionItem {
  String name;
  double price;
  bool selected;

  OptionItem({required this.name, required this.price, this.selected = false});

  factory OptionItem.fromJson(Map<String, dynamic> json) => OptionItem(
        name: json["name"],
        price: (json["price"] as num).toDouble(),
        selected: json["selected"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "price": price,
        "selected": selected,
      };
}

class ProductOption {
  String? name;
  List<String>? values;

  ProductOption({this.name, this.values});

  factory ProductOption.fromJson(Map<String, dynamic> json) => ProductOption(
        name: json["name"],
        values: json["values"] != null ? List<String>.from(json["values"]) : [],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "values": values,
      };
}
