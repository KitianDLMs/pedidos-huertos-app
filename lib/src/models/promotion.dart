class Promotion {
  final String id;
  final String url;
  final int v;

  Promotion({
    required this.id,
    required this.url,
    required this.v,
  });
  static List<Promotion> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((item) => Promotion.fromJson(item)).toList();
  }
  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['_id'] as String,
      url: json['url'] as String,
      v: json['__v'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'url': url,
      '__v': v,
    };
  }
}