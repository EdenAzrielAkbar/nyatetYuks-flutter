class CategoryModel {
  final String id;
  final String name;
  final String type;
  final String userId;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.userId,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'type': type, 'userId': userId};
  }
}
