import 'package:pedidoshuertos/src/models/user.dart';

class Rating {
  User user; // 👈 se usará tu User ya definido
  int score;
  String comment;
  String? id;

  Rating({
    required this.user,
    required this.score,
    required this.comment,
    this.id,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      user: json['user'] != null
          ? User.fromJson(json['user'])
          : User(id: '', name: ''), // fallback si viene null
      score: json['score'] ?? 0,
      comment: json['comment'] ?? '',
      id: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "user": user.toJson(),
      "score": score,
      "comment": comment,
      "_id": id,
    };
  }

  static List<Rating> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((item) => Rating.fromJson(item)).toList();
  }
}
