class UserModel {
  final String id;
  final String username;
  final String password;
  final String fullName;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'password': password,
        'fullName': fullName,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        username: json['username'],
        password: json['password'],
        fullName: json['fullName'],
      );
}