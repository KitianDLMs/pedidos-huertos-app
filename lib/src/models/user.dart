import 'dart:convert';

import 'package:pedidoshuertos/src/models/Rol.dart';
import 'package:pedidoshuertos/src/models/Address.dart'; // Asegúrate de importar el modelo Address

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());

class User {
  String? id;
  String? email;
  String? name;
  String? lastname;
  String? phone;
  String? image;
  String? password;
  String? notification_token;
  String? token;
  String? tradeId;
  bool? delivery;
  bool? bought;  
  String? deliveryTradeId;
  bool? isOnline;
  List<Rol>? roles = [];
  Address? address;

  User({
    this.id,
    this.email,
    this.name,
    this.lastname,
    this.phone,
    this.image,
    this.password,
    this.notification_token,
    this.token,
    this.tradeId,
    this.delivery,
    this.bought,
    this.deliveryTradeId,
    this.isOnline,
    this.roles,
    this.address,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"] ?? json["_id"],
        email: json["email"],
        name: json["name"],
        lastname: json["lastname"],
        phone: json["phone"],
        image: json["image"],
        password: json["password"],
        notification_token: json["session_token"],
        token: json["token"],
        tradeId: json["tradeId"],
        deliveryTradeId: json["deliveryTradeId"],
        isOnline: json["isOnline"] is bool
            ? json["isOnline"]
            : json["isOnline"]?.toString().toLowerCase() == "true",
        delivery: json["delivery"] is bool
            ? json["delivery"]
            : json["delivery"]?.toString().toLowerCase() == "true",
        bought: json["bought"] is bool
            ? json["bought"]
            : json["bought"]?.toString().toLowerCase() == "true",
        roles: json["roles"] != null && json["roles"] is List
            ? List<Rol>.from(json["roles"].map((role) => Rol.fromJson(role)))
            : [],
        address:
            json["address"] != null ? Address.fromJson(json["address"]) : null,
      );

  static List<User> fromJsonList(List<dynamic> jsonList) {
    List<User> toList = [];

    jsonList.forEach((item) {
      User users = User.fromJson(item);
      toList.add(users);
    });

    return toList;
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "name": name,
        "lastname": lastname,
        "phone": phone,
        "image": image,
        "password": password,
        "session_token": notification_token,
        "token": token,
        "tradeId": tradeId,
        "deliveryTradeId": deliveryTradeId,
        "delivery": delivery,
        "bought": bought,        
        "isOnline": isOnline,
        "roles":
            roles != null ? roles!.map((role) => role.toJson()).toList() : [],
        "address": address?.toJson(),
      };
}
