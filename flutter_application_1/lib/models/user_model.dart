class UserModel {
  final String id;
  final String username;
  final String fullName;

  UserModel({required this.id, required this.username, required this.fullName});

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'fullName': fullName,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      fullName: json['fullName'] as String,
    );
  }
}
