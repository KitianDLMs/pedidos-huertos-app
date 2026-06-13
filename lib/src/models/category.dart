class Category {
  String? id;
  String? name;
  String? tradeId;
  String? description;
  bool? isCustomizable;
  String? customizationType;
  List<Option>? options;

  Category({
    this.id,
    this.name,
    this.tradeId,
    this.description,
    this.isCustomizable,
    this.customizationType,
    this.options,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["_id"],
        name: json["name"],
        tradeId: json["tradeId"],
        description: json["description"],
        isCustomizable: json["isCustomizable"],
        customizationType: json["customizationType"],
        options: json["options"] != null
            ? List<Option>.from(json["options"].map((x) => Option.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "tradeId": tradeId,
        "description": description,
        "isCustomizable": isCustomizable,
        "customizationType": customizationType,
        "options": options != null
            ? List<dynamic>.from(options!.map((x) => x.toJson()))
            : [],
      };

  static List<Category> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((item) => Category.fromJson(item)).toList();
  }
}

class Option {
  String? name;
  String? type;
  List<String>? values;
  bool? required;

  Option({
    this.name,
    this.type,
    this.values,
    this.required,
  });

  factory Option.fromJson(Map<String, dynamic> json) => Option(
        name: json["name"],
        type: json["type"],
        values: json["values"] != null
            ? List<String>.from(json["values"])
            : [],
        required: json["required"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "values": values,
        "required": required,
      };
}
